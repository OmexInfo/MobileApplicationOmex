import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:rxdart/rxdart.dart';

import '../data/providers/dio_client.dart';
import '../utils/network.dart';
import '../utils/preference_utils.dart';
import '../utils/url.dart';

// ============================================================================
// SYNC CACHE - In-memory cache to reduce file I/O
// ============================================================================
class SyncCache {
  static final SyncCache _instance = SyncCache._internal();
  factory SyncCache() => _instance;
  SyncCache._internal();

  final Map<String, _CacheEntry> _cache = {};

  _CacheEntry? get(String key) {
    final entry = _cache[key];
    if (entry != null && !entry.isExpired) {
      return entry;
    }
    _cache.remove(key);
    return null;
  }

  void set(String key, dynamic data, {Duration ttl = const Duration(minutes: 5)}) {
    _cache[key] = _CacheEntry(data, DateTime.now().add(ttl));
  }

  void invalidate(String key) => _cache.remove(key);
  void invalidateAll() => _cache.clear();
}

class _CacheEntry {
  final dynamic data;
  final DateTime expiresAt;

  _CacheEntry(this.data, this.expiresAt);

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}

// ============================================================================
// OPTIMIZED JSON DATA CONTROLLER
// ============================================================================
class JsonDataController extends GetxController {

  // Existing observables
  var categoryList = <Map<String, dynamic>>[].obs;
  var doctorList = <Map<String, dynamic>>[].obs;
  var productList = <Map<String, dynamic>>[].obs;
  var userProfile = <String, dynamic>{}.obs;
  var notificationList = <Map<String, dynamic>>[].obs;
  var appLabels = <String, dynamic>{}.obs;
  var pendingDoctorInserts = <Map<String, dynamic>>[].obs;
  var pendingProductInserts = <Map<String, dynamic>>[].obs;
  var isLoading = false.obs;
  var availableJsonFolders = <String>[].obs;
  var selectedFolder = ''.obs;
  var pendingDoctorUpdates = <Map<String, dynamic>>[].obs;
  var pendingProductUpdates = <Map<String, dynamic>>[].obs;

  // NEW: Stream for reactive sync stats updates
  final _syncStatsSubject = BehaviorSubject<Map<String, dynamic>>();

  Stream<Map<String, dynamic>> get syncStatsStream =>
      _syncStatsSubject.stream.debounceTime(const Duration(milliseconds: 500));

  @override
  void onClose() {
    _syncStatsSubject.close();
    super.onClose();
  }

  // ============================================================================
  // OPTIMIZED: Quick sync stats using metadata file
  // ============================================================================

  Future<Map<String, dynamic>> getQuickSyncStats() async {
    // Check cache first
    final cached = SyncCache().get('sync_stats');
    if (cached != null) {
      return cached.data;
    }

    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = selectedFolder.value.isNotEmpty
          ? '${directory.path}/${selectedFolder.value}'
          : '${directory.path}/offline_data';

      final metadataFile = File('$folderPath/sync_metadata.json');

      if (await metadataFile.exists()) {
        final jsonString = await metadataFile.readAsString();
        final stats = jsonDecode(jsonString);

        // Cache for 30 seconds
        SyncCache().set('sync_stats', stats, ttl: const Duration(seconds: 30));
        return stats;
      }
    } catch (e) {
      log("Error reading metadata: $e");
    }

    // Fallback: compute full stats in background
    return await _computeFullStats();
  }

  Future<void> _updateMetadata() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = selectedFolder.value.isNotEmpty
          ? '${directory.path}/${selectedFolder.value}'
          : '${directory.path}/offline_data';

      final folder = Directory(folderPath);
      if (!await folder.exists()) {
        await folder.create(recursive: true);
      }

      final metadataFile = File('$folderPath/sync_metadata.json');

      final pendingDoctorInsertsCount =
          pendingDoctorInserts.where((d) => d['status'] == 'pending').length;
      final pendingDoctorUpdatesCount =
          pendingDoctorUpdates.where((d) => d['status'] == 'pending').length;
      final pendingProductInsertsCount =
          pendingProductInserts.where((p) => p['status'] == 'pending').length;
      final pendingProductUpdatesCount =
          pendingProductUpdates.where((p) => p['status'] == 'pending').length;

      final syncedDoctorInsertsCount =
          pendingDoctorInserts.where((d) => d['status'] == 'synced').length;
      final syncedDoctorUpdatesCount =
          pendingDoctorUpdates.where((d) => d['status'] == 'synced').length;
      final syncedProductInsertsCount =
          pendingProductInserts.where((p) => p['status'] == 'synced').length;
      final syncedProductUpdatesCount =
          pendingProductUpdates.where((p) => p['status'] == 'synced').length;

      final metadata = {
        'last_updated': DateTime.now().toIso8601String(),
        'doctors': {
          'pending': pendingDoctorInsertsCount + pendingDoctorUpdatesCount,
          'synced': syncedDoctorInsertsCount + syncedDoctorUpdatesCount,
        },
        'products': {
          'pending': pendingProductInsertsCount + pendingProductUpdatesCount,
          'synced': syncedProductInsertsCount + syncedProductUpdatesCount,
        },
        'overall': {
          'pending': pendingDoctorInsertsCount +
              pendingDoctorUpdatesCount +
              pendingProductInsertsCount +
              pendingProductUpdatesCount,
          'synced': syncedDoctorInsertsCount +
              syncedDoctorUpdatesCount +
              syncedProductInsertsCount +
              syncedProductUpdatesCount,
        },
      };

      await metadataFile.writeAsString(jsonEncode(metadata));

      // Invalidate cache and update stream
      SyncCache().invalidate('sync_stats');
      _syncStatsSubject.add(metadata);
    } catch (e) {
      log("Error updating metadata: $e");
    }
  }

  Future<Map<String, dynamic>> _computeFullStats() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = selectedFolder.value.isNotEmpty
          ? '${directory.path}/${selectedFolder.value}'
          : '${directory.path}/offline_data';

      // Use compute for heavy parsing
      final stats = await compute(_parseStatsInBackground, folderPath);

      // Update metadata file for next time
      await _updateMetadata();

      return stats;
    } catch (e) {
      log("Error computing full stats: $e");
      return {
        'doctors': {'pending': 0, 'synced': 0},
        'products': {'pending': 0, 'synced': 0},
        'overall': {'pending': 0, 'synced': 0},
      };
    }
  }

  static Future<Map<String, dynamic>> _parseStatsInBackground(String folderPath) async {
    final files = [
      File('$folderPath/insert_doctor.json'),
      File('$folderPath/insert_product_listing.json'),
      File('$folderPath/update_doctor.json'),
      File('$folderPath/update_product_listing.json'),
    ];

    final keys = [
      'pending_inserts',
      'pending_inserts',
      'pending_updates',
      'pending_updates'
    ];

    // Read all files in parallel
    final results = await Future.wait(
        List.generate(files.length, (i) => _readAndCountPending(files[i], keys[i])));

    final doctorInserts = results[0];
    final productInserts = results[1];
    final doctorUpdates = results[2];
    final productUpdates = results[3];

    final doctorPending = (doctorInserts['pending'] ?? 0) + (doctorUpdates['pending'] ?? 0);
    final doctorSynced = (doctorInserts['synced'] ?? 0) + (doctorUpdates['synced'] ?? 0);
    final productPending = (productInserts['pending'] ?? 0) + (productUpdates['pending'] ?? 0);
    final productSynced = (productInserts['synced'] ?? 0) + (productUpdates['synced'] ?? 0);

    return {
      'doctors': {
        'pending': doctorPending,
        'synced': doctorSynced,
      },
      'products': {
        'pending': productPending,
        'synced': productSynced,
      },
      'overall': {
        'pending': doctorPending + productPending,
        'synced': doctorSynced + productSynced,
      },
    };
  }

  static Future<Map<String, int>> _readAndCountPending(File file, String key) async {
    if (!await file.exists()) {
      return {'pending': 0, 'synced': 0};
    }

    try {
      final jsonString = await file.readAsString();
      final jsonData = jsonDecode(jsonString);

      if (jsonData[key] == null) {
        return {'pending': 0, 'synced': 0};
      }

      final items = List<Map<String, dynamic>>.from(jsonData[key]);
      final pending = items.where((item) => item['status'] == 'pending').length;
      final synced = items.where((item) => item['status'] == 'synced').length;

      return {'pending': pending, 'synced': synced};
    } catch (e) {
      return {'pending': 0, 'synced': 0};
    }
  }

  // ============================================================================
  // OPTIMIZED: Smart sync with retry logic
  // ============================================================================

  Future<Map<String, dynamic>> smartSync() async {
    try {
      // Check if sync is needed using quick stats
      final stats = await getQuickSyncStats();
      final pendingCount = stats['overall']['pending'] ?? 0;

      if (pendingCount == 0) {
        return {
          'message': 'Nothing to sync',
          'total_successful': 0,
          'total_failed': 0,
        };
      }

      log("Starting smart sync for $pendingCount items");

      final results = <String, dynamic>{
        'total_successful': 0,
        'total_failed': 0,
      };

      // Priority 1: Sync updates (more important than inserts)
      final updateResult = await _syncWithRetry(
            () => _syncAllUpdates(),
        maxAttempts: 3,
      );

      results['updates'] = updateResult;
      results['total_successful'] = (results['total_successful'] as int) + (updateResult['total_successful'] as int? ?? 0);
      results['total_failed'] = (results['total_failed'] as int) + (updateResult['total_failed'] as int? ?? 0);

      // Priority 2: Sync inserts
      final insertResult = await _syncWithRetry(
            () => _syncAllInserts(),
        maxAttempts: 3,
      );

      results['inserts'] = insertResult;
      results['total_successful'] = (results['total_successful'] as int) + (insertResult['total_successful'] as int? ?? 0);
      results['total_failed'] = (results['total_failed'] as int) + (insertResult['total_failed'] as int? ?? 0);

      // Update metadata and invalidate cache
      await _updateMetadata();
      SyncCache().invalidate('sync_stats');

      log("Smart sync completed: ${results['total_successful']} successful, ${results['total_failed']} failed");

      return results;
    } catch (e) {
      log("Error in smart sync: $e");
      return {
        'error': e.toString(),
        'total_successful': 0,
        'total_failed': 0,
      };
    }
  }

  Future<Map<String, dynamic>> _syncWithRetry(
      Future<Map<String, dynamic>> Function() syncFunction, {
        int maxAttempts = 3,
      }) async {
    int attempt = 0;
    Duration delay = const Duration(seconds: 1);

    while (attempt < maxAttempts) {
      try {
        final result = await syncFunction();

        // If no error, return success
        if (result['error'] == null) {
          return result;
        }

        // If error, retry
        attempt++;
        if (attempt < maxAttempts) {
          log("Sync attempt $attempt failed, retrying in ${delay.inSeconds}s...");
          await Future.delayed(delay);
          delay *= 2; // Exponential backoff
        }
      } catch (e) {
        attempt++;
        if (attempt >= maxAttempts) {
          return {
            'error': e.toString(),
            'total_successful': 0,
            'total_failed': 0,
          };
        }
        log("Sync error on attempt $attempt: $e, retrying in ${delay.inSeconds}s...");
        await Future.delayed(delay);
        delay *= 2;
      }
    }

    return {
      'error': 'Max retry attempts ($maxAttempts) reached',
      'total_successful': 0,
      'total_failed': 0,
    };
  }

  Future<Map<String, dynamic>> _syncAllUpdates() async {
    final results = await Future.wait([
      syncPendingUpdatesFromFile(),
      syncPendingProfileUpdates(),
    ]);

    int totalSuccessful = 0;
    int totalFailed = 0;

    for (var result in results) {
      totalSuccessful += (result['total_successful'] as int? ?? 0);
      totalFailed += (result['total_failed'] as int? ?? 0);
    }

    return {
      'total_successful': totalSuccessful,
      'total_failed': totalFailed,
    };
  }

  Future<Map<String, dynamic>> _syncAllInserts() async {
    final results = await Future.wait([
      syncPendingInsertsFromFile(),
    ]);

    int totalSuccessful = 0;
    int totalFailed = 0;

    for (var result in results) {
      totalSuccessful += (result['total_successful'] as int? ?? 0);
      totalFailed += (result['total_failed'] as int? ?? 0);
    }

    return {
      'total_successful': totalSuccessful,
      'total_failed': totalFailed,
    };
  }

  // ============================================================================
  // OPTIMIZED: Parallel loading of pending data
  // ============================================================================

  Future<void> loadAllPendingData() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = selectedFolder.value.isNotEmpty
          ? '${directory.path}/${selectedFolder.value}'
          : '${directory.path}/offline_data';

      // Load all files in parallel
      await Future.wait([
        _loadPendingDoctorInserts(folderPath),
        _loadPendingProductInserts(folderPath),
        _loadPendingDoctorUpdates(folderPath),
        _loadPendingProductUpdates(folderPath),
        _loadPendingProfileUpdates(folderPath),
      ]);

      // Update metadata after loading
      await _updateMetadata();
    } catch (e) {
      log("Error loading pending data: $e");
    }
  }

  // Keep your existing loadPendingInserts and loadPendingUpdates for backward compatibility
  Future<void> loadPendingInserts() async {
    await loadAllPendingData();
  }

  Future<void> loadPendingUpdates() async {
    await loadAllPendingData();
  }

  // ============================================================================
  // INSERT METHODS (with metadata update)
  // ============================================================================

  Future<bool> insertDoctorToJson(Map<String, dynamic> doctorData) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = selectedFolder.value.isNotEmpty
          ? '${directory.path}/${selectedFolder.value}'
          : '${directory.path}/offline_data';

      final folder = Directory(folderPath);
      if (!await folder.exists()) {
        await folder.create(recursive: true);
      }

      final filePath = '$folderPath/insert_doctor.json';

      List<Map<String, dynamic>> existingDoctors = [];
      final file = File(filePath);

      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final jsonData = jsonDecode(jsonString);
        if (jsonData['pending_inserts'] != null) {
          existingDoctors = List<Map<String, dynamic>>.from(jsonData['pending_inserts']);
        }
      }

      final uniqueId =
          doctorData['MstrDoctorID'] ?? DateTime.now().millisecondsSinceEpoch.toString();

      final doctorInsertData = {
        'id': uniqueId,
        'status': 'pending',
        'data': doctorData,
        'timestamp': DateTime.now().toIso8601String(),
        'sync_attempts': 0,
      };

      existingDoctors.add(doctorInsertData);
      pendingDoctorInserts.add(doctorInsertData);

      final localDoctor = {
        'value': uniqueId,
        'Text': doctorData['MstrDoctorName'],
        'DoctorAddress': doctorData['MstrDoctorAddress'],
        'Username': 'Offline User',
        'CreatedDate': DateTime.now().toIso8601String(),
        'IsOffline': true,
        'products': doctorData['MDLForProductListing'] ?? [],
      };

      doctorList.add(localDoctor);

      final updatedData = {
        'file_info': {
          'type': 'doctor_inserts',
          'created': DateTime.now().toIso8601String(),
          'last_updated': DateTime.now().toIso8601String(),
        },
        'pending_inserts': existingDoctors,
        'total_pending': existingDoctors.length,
      };

      await file.writeAsString(const JsonEncoder.withIndent('  ').convert(updatedData));

      // NEW: Update metadata
      await _updateMetadata();

      log("Doctor inserted to JSON: ${doctorData['MstrDoctorName']}");
      return true;
    } catch (e) {
      log("Error inserting doctor to JSON: $e");
      return false;
    }
  }

  Future<bool> updateDoctorToJson(Map<String, dynamic> doctorData) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = selectedFolder.value.isNotEmpty
          ? '${directory.path}/${selectedFolder.value}'
          : '${directory.path}/offline_data';

      final folder = Directory(folderPath);
      if (!await folder.exists()) {
        await folder.create(recursive: true);
      }

      final filePath = '$folderPath/update_doctor.json';

      List<Map<String, dynamic>> existingDoctors = [];
      final file = File(filePath);

      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final jsonData = jsonDecode(jsonString);
        if (jsonData['pending_updates'] != null) {
          existingDoctors = List<Map<String, dynamic>>.from(jsonData['pending_updates']);
        }
      }

      final doctorId =
          doctorData['MstrDoctorID'] ?? DateTime.now().millisecondsSinceEpoch.toString();
      final now = DateTime.now().toIso8601String();

      final doctorUpdateData = {
        'id': doctorId,
        'status': 'pending',
        'data': doctorData,
        'timestamp': now,
        'sync_attempts': 0,
      };

      int existingIndex = existingDoctors.indexWhere((update) => update['id'] == doctorId);

      if (existingIndex != -1) {
        existingDoctors[existingIndex] = {
          ...existingDoctors[existingIndex],
          'data': doctorData,
          'timestamp': now,
          'status': 'pending',
          'sync_attempts': existingDoctors[existingIndex]['sync_attempts'] ?? 0,
        };

        int obsIndex = pendingDoctorUpdates.indexWhere((update) => update['id'] == doctorId);
        if (obsIndex != -1) {
          pendingDoctorUpdates[obsIndex] = existingDoctors[existingIndex];
        } else {
          pendingDoctorUpdates.add(existingDoctors[existingIndex]);
        }
      } else {
        existingDoctors.add(doctorUpdateData);
        pendingDoctorUpdates.add(doctorUpdateData);
      }

      final doctorIndex = doctorList.indexWhere((doc) => doc['value'] == doctorId);
      if (doctorIndex != -1) {
        doctorList[doctorIndex] = {
          ...doctorList[doctorIndex],
          'Text': doctorData['MstrDoctorName'],
          'DoctorAddress': doctorData['MstrDoctorAddress'],
          'products': doctorData['MDLForProductListing'] ?? [],
          'last_updated': now,
          'has_pending_update': true,
        };
      }

      final updatedData = {
        'file_info': {
          'type': 'doctor_updates',
          'created': DateTime.now().toIso8601String(),
          'last_updated': DateTime.now().toIso8601String(),
        },
        'pending_updates': existingDoctors,
        'total_pending': existingDoctors.length,
      };

      await file.writeAsString(const JsonEncoder.withIndent('  ').convert(updatedData));

      // NEW: Update metadata
      await _updateMetadata();

      log("Doctor update saved to JSON: ${doctorData['MstrDoctorName']}");
      return true;
    } catch (e) {
      log("Error updating doctor to JSON: $e");
      return false;
    }
  }

  Future<bool> insertProductListingToJson(Map<String, dynamic> productData) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = selectedFolder.value.isNotEmpty
          ? '${directory.path}/${selectedFolder.value}'
          : '${directory.path}/offline_data';

      final folder = Directory(folderPath);
      if (!await folder.exists()) {
        await folder.create(recursive: true);
      }

      final filePath = '$folderPath/insert_product_listing.json';

      List<Map<String, dynamic>> existingProducts = [];
      final file = File(filePath);

      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final jsonData = jsonDecode(jsonString);
        if (jsonData['pending_inserts'] != null) {
          existingProducts = List<Map<String, dynamic>>.from(jsonData['pending_inserts']);
        }
      }

      final uniqueId = DateTime.now().millisecondsSinceEpoch.toString();

      final productInsertData = {
        'id': uniqueId,
        'status': 'pending',
        'data': productData,
        'timestamp': DateTime.now().toIso8601String(),
        'sync_attempts': 0,
      };

      existingProducts.add(productInsertData);
      pendingProductInserts.add(productInsertData);

      final updatedData = {
        'file_info': {
          'type': 'product_listing_inserts',
          'created': DateTime.now().toIso8601String(),
          'last_updated': DateTime.now().toIso8601String(),
        },
        'pending_inserts': existingProducts,
        'total_pending': existingProducts.length,
      };

      await file.writeAsString(const JsonEncoder.withIndent('  ').convert(updatedData));

      // NEW: Update metadata
      await _updateMetadata();

      log("Product listing inserted to JSON");
      return true;
    } catch (e) {
      log("Error inserting product listing to JSON: $e");
      return false;
    }
  }

  Future<bool> updateProductListingToJson(Map<String, dynamic> productData) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = selectedFolder.value.isNotEmpty
          ? '${directory.path}/${selectedFolder.value}'
          : '${directory.path}/offline_data';

      final folder = Directory(folderPath);
      if (!await folder.exists()) {
        await folder.create(recursive: true);
      }

      final filePath = '$folderPath/update_product_listing.json';

      List<Map<String, dynamic>> existingProducts = [];
      final file = File(filePath);

      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final jsonData = jsonDecode(jsonString);
        if (jsonData['pending_updates'] != null) {
          existingProducts = List<Map<String, dynamic>>.from(jsonData['pending_updates']);
        }
      }

      final productId =
          productData['ProductListingID'] ?? DateTime.now().millisecondsSinceEpoch.toString();
      final now = DateTime.now().toIso8601String();

      final productUpdateData = {
        'id': productId,
        'status': 'pending',
        'data': productData,
        'timestamp': now,
        'sync_attempts': 0,
      };

      int existingIndex = existingProducts.indexWhere((update) => update['id'] == productId);

      if (existingIndex != -1) {
        existingProducts[existingIndex] = {
          ...existingProducts[existingIndex],
          'data': productData,
          'timestamp': now,
          'status': 'pending',
          'sync_attempts': existingProducts[existingIndex]['sync_attempts'] ?? 0,
        };

        int obsIndex = pendingProductUpdates.indexWhere((update) => update['id'] == productId);
        if (obsIndex != -1) {
          pendingProductUpdates[obsIndex] = existingProducts[existingIndex];
        } else {
          pendingProductUpdates.add(existingProducts[existingIndex]);
        }
      } else {
        existingProducts.add(productUpdateData);
        pendingProductUpdates.add(productUpdateData);
      }

      final updatedData = {
        'file_info': {
          'type': 'product_listing_updates',
          'created': DateTime.now().toIso8601String(),
          'last_updated': DateTime.now().toIso8601String(),
        },
        'pending_updates': existingProducts,
        'total_pending': existingProducts.length,
      };

      await file.writeAsString(const JsonEncoder.withIndent('  ').convert(updatedData));

      // NEW: Update metadata
      await _updateMetadata();

      log("Product listing update saved to JSON");
      return true;
    } catch (e) {
      log("Error updating product listing to JSON: $e");
      return false;
    }
  }

  Future<bool> insertProfileUpdateToJson(Map<String, dynamic> profileData) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = selectedFolder.value.isNotEmpty
          ? '${directory.path}/${selectedFolder.value}'
          : '${directory.path}/offline_data';

      final folder = Directory(folderPath);
      if (!await folder.exists()) {
        await folder.create(recursive: true);
      }

      final filePath = '$folderPath/update_profile.json';

      List<Map<String, dynamic>> existingProfileUpdates = [];
      final file = File(filePath);

      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final jsonData = jsonDecode(jsonString);
        if (jsonData['pending_updates'] != null) {
          existingProfileUpdates = List<Map<String, dynamic>>.from(jsonData['pending_updates']);
        }
      }

      final uniqueId = DateTime.now().millisecondsSinceEpoch.toString();

      final profileUpdateData = {
        'id': uniqueId,
        'status': 'pending',
        'data': profileData,
        'timestamp': DateTime.now().toIso8601String(),
        'sync_attempts': 0,
      };

      existingProfileUpdates.add(profileUpdateData);

      final updatedData = {
        'file_info': {
          'type': 'profile_updates',
          'created': DateTime.now().toIso8601String(),
          'last_updated': DateTime.now().toIso8601String(),
        },
        'pending_updates': existingProfileUpdates,
        'total_pending': existingProfileUpdates.length,
      };

      await file.writeAsString(const JsonEncoder.withIndent('  ').convert(updatedData));

      // NEW: Update metadata
      await _updateMetadata();

      log("Profile update inserted to JSON: ${profileData['FullName']}");
      return true;
    } catch (e) {
      log("Error inserting profile update to JSON: $e");
      return false;
    }
  }

  // ============================================================================
  // LOAD PENDING DATA METHODS (optimized with parallel loading)
  // ============================================================================

  Future<void> _loadPendingDoctorInserts(String folderPath) async {
    try {
      final filePath = '$folderPath/insert_doctor.json';
      final file = File(filePath);

      pendingDoctorInserts.clear();

      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final jsonData = jsonDecode(jsonString);

        if (jsonData['pending_inserts'] != null) {
          final pendingList = List<Map<String, dynamic>>.from(jsonData['pending_inserts']);
          pendingDoctorInserts.addAll(pendingList);

          for (var pendingDoctor in pendingList) {
            if (pendingDoctor['status'] == 'pending') {
              final doctorData = pendingDoctor['data'];

              String doctorId =
                  pendingDoctor['id']?.toString() ??
                      DateTime.now().millisecondsSinceEpoch.toString();

              final localDoctor = {
                'value': doctorId,
                'Text': doctorData?['MstrDoctorName'] ?? 'Unknown Doctor',
                'DoctorAddress': doctorData?['MstrDoctorAddress'] ?? '',
                'Username': 'Offline User',
                'CreatedDate': pendingDoctor['timestamp'] ?? DateTime.now().toIso8601String(),
                'IsOffline': true,
                'products': doctorData?['MDLForProductListing'] ?? [],
              };

              final exists = doctorList.any((doc) => doc['value'] == localDoctor['value']);
              if (!exists) {
                doctorList.add(localDoctor);
              }
            }
          }
        }
      }
    } catch (e) {
      log("Error loading pending doctor inserts: $e");
    }
  }

  Future<void> _loadPendingDoctorUpdates(String folderPath) async {
    try {
      final filePath = '$folderPath/update_doctor.json';
      final file = File(filePath);

      pendingDoctorUpdates.clear();

      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final jsonData = jsonDecode(jsonString);

        if (jsonData['pending_updates'] != null) {
          final pendingList = List<Map<String, dynamic>>.from(jsonData['pending_updates']);
          pendingDoctorUpdates.addAll(pendingList);

          for (var pendingDoctor in pendingList) {
            if (pendingDoctor['status'] == 'pending') {
              final doctorData = pendingDoctor['data'];
              String doctorId =
                  pendingDoctor['id']?.toString() ??
                      DateTime.now().millisecondsSinceEpoch.toString();

              final existingDoctorIndex = doctorList.indexWhere((doc) => doc['value'] == doctorId);
              if (existingDoctorIndex != -1) {
                doctorList[existingDoctorIndex]['has_pending_update'] = true;
                doctorList[existingDoctorIndex]['last_update_timestamp'] =
                pendingDoctor['timestamp'];
              }
            }
          }
        }
      }
    } catch (e) {
      log("Error loading pending doctor updates: $e");
    }
  }

  Future<void> _loadPendingProductInserts(String folderPath) async {
    try {
      final filePath = '$folderPath/insert_product_listing.json';
      final file = File(filePath);

      pendingProductInserts.clear();

      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final jsonData = jsonDecode(jsonString);

        if (jsonData['pending_inserts'] != null) {
          final pendingList = List<Map<String, dynamic>>.from(jsonData['pending_inserts']);
          pendingProductInserts.addAll(pendingList);
        }
      }
    } catch (e) {
      log("Error loading pending product inserts: $e");
    }
  }

  Future<void> _loadPendingProductUpdates(String folderPath) async {
    try {
      final filePath = '$folderPath/update_product_listing.json';
      final file = File(filePath);

      pendingProductUpdates.clear();

      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final jsonData = jsonDecode(jsonString);

        if (jsonData['pending_updates'] != null) {
          final pendingList = List<Map<String, dynamic>>.from(jsonData['pending_updates']);
          pendingProductUpdates.addAll(pendingList);
        }
      }
    } catch (e) {
      log("Error loading pending product updates: $e");
    }
  }

  Future<void> _loadPendingProfileUpdates(String folderPath) async {
    try {
      final filePath = '$folderPath/update_profile.json';
      final file = File(filePath);

      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final jsonData = jsonDecode(jsonString);

        if (jsonData['pending_updates'] != null) {
          final pendingList = List<Map<String, dynamic>>.from(jsonData['pending_updates']);
          log("Loaded ${pendingList.length} pending profile updates");
        }
      }
    } catch (e) {
      log("Error loading pending profile updates: $e");
    }
  }

  // ============================================================================
  // SYNC METHODS
  // ============================================================================

  Future<Map<String, dynamic>> syncPendingInsertsFromFile() async {
    int successfulDoctorSyncs = 0;
    int failedDoctorSyncs = 0;
    List<String> errorMessages = [];

    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = selectedFolder.value.isNotEmpty
          ? '${directory.path}/${selectedFolder.value}'
          : '${directory.path}/offline_data';

      final doctorFile = File('$folderPath/insert_doctor.json');
      List<Map<String, dynamic>> doctorInserts = [];
      if (await doctorFile.exists()) {
        final jsonString = await doctorFile.readAsString();
        final jsonData = jsonDecode(jsonString);
        if (jsonData['pending_inserts'] != null) {
          doctorInserts = List<Map<String, dynamic>>.from(jsonData['pending_inserts']);
        }
      }

      for (var pendingDoctor in doctorInserts.where((d) => d['status'] == 'pending')) {
        try {
          String doctorId =
              pendingDoctor['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString();

          if (pendingDoctor['id'] == null) {
            pendingDoctor['id'] = doctorId;
          }

          final success = await _syncDoctorInsert(pendingDoctor);

          if (success) {
            successfulDoctorSyncs++;
            await _markInsertAsSynced('doctor', doctorId);
          } else {
            failedDoctorSyncs++;
            await _incrementSyncAttempts('doctor', doctorId);
            errorMessages.add(
              "Failed to sync doctor: ${pendingDoctor['data']?['MstrDoctorName'] ?? 'Unknown'}",
            );
          }
        } catch (e) {
          failedDoctorSyncs++;
          String doctorId =
              pendingDoctor['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString();
          await _incrementSyncAttempts('doctor', doctorId);
          errorMessages.add(
            "Error syncing doctor ${pendingDoctor['data']?['MstrDoctorName'] ?? 'Unknown'}: $e",
          );
        }
      }

      final result = {
        'doctor_syncs': {'successful': successfulDoctorSyncs, 'failed': failedDoctorSyncs},
        'total_successful': successfulDoctorSyncs,
        'total_failed': failedDoctorSyncs,
      };

      if (errorMessages.isNotEmpty) {
        result['error_details'] = errorMessages;
      }

      return result;
    } catch (e) {
      log("Error in syncPendingInsertsFromFile: $e");
      return {
        'error': e.toString(),
        'doctor_syncs': {'successful': successfulDoctorSyncs, 'failed': failedDoctorSyncs},
        'total_successful': successfulDoctorSyncs,
        'total_failed': failedDoctorSyncs,
      };
    }
  }

  Future<Map<String, dynamic>> syncPendingUpdatesFromFile() async {
    int successfulDoctorSyncs = 0;
    int failedDoctorSyncs = 0;
    int successfulProductSyncs = 0;
    int failedProductSyncs = 0;
    List<String> errorMessages = [];

    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = selectedFolder.value.isNotEmpty
          ? '${directory.path}/${selectedFolder.value}'
          : '${directory.path}/offline_data';

      // Sync doctor updates
      final doctorFile = File('$folderPath/update_doctor.json');
      List<Map<String, dynamic>> doctorUpdates = [];
      if (await doctorFile.exists()) {
        final jsonString = await doctorFile.readAsString();
        final jsonData = jsonDecode(jsonString);
        if (jsonData['pending_updates'] != null) {
          doctorUpdates = List<Map<String, dynamic>>.from(jsonData['pending_updates']);
        }
      }

      for (var pendingDoctor in doctorUpdates.where((d) => d['status'] == 'pending')) {
        try {
          String doctorId =
              pendingDoctor['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString();

          if (pendingDoctor['id'] == null) {
            pendingDoctor['id'] = doctorId;
          }

          final success = await _syncDoctorUpdate(pendingDoctor);

          if (success) {
            successfulDoctorSyncs++;
            await _markUpdateAsSynced('doctor', doctorId);
          } else {
            failedDoctorSyncs++;
            await _incrementUpdateSyncAttempts('doctor', doctorId);
            errorMessages.add(
              "Failed to sync doctor update: ${pendingDoctor['data']?['MstrDoctorName'] ?? 'Unknown'}",
            );
          }
        } catch (e) {
          failedDoctorSyncs++;
          String doctorId =
              pendingDoctor['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString();
          await _incrementUpdateSyncAttempts('doctor', doctorId);
          errorMessages.add(
            "Error syncing doctor update ${pendingDoctor['data']?['MstrDoctorName'] ?? 'Unknown'}: $e",
          );
        }
      }

      // Sync product updates
      final productFile = File('$folderPath/update_product_listing.json');
      List<Map<String, dynamic>> productUpdates = [];
      if (await productFile.exists()) {
        final jsonString = await productFile.readAsString();
        final jsonData = jsonDecode(jsonString);
        if (jsonData['pending_updates'] != null) {
          productUpdates = List<Map<String, dynamic>>.from(jsonData['pending_updates']);
        }
      }

      for (var pendingProduct in productUpdates.where((p) => p['status'] == 'pending')) {
        try {
          String productId =
              pendingProduct['id']?.toString() ??
                  DateTime.now().millisecondsSinceEpoch.toString();

          if (pendingProduct['id'] == null) {
            pendingProduct['id'] = productId;
          }

          final success = await _syncProductUpdate(pendingProduct);

          if (success) {
            successfulProductSyncs++;
            await _markUpdateAsSynced('product', productId);
          } else {
            failedProductSyncs++;
            await _incrementUpdateSyncAttempts('product', productId);
            errorMessages.add("Failed to sync product update");
          }
        } catch (e) {
          failedProductSyncs++;
          String productId =
              pendingProduct['id']?.toString() ??
                  DateTime.now().millisecondsSinceEpoch.toString();
          await _incrementUpdateSyncAttempts('product', productId);
          errorMessages.add("Error syncing product update: $e");
        }
      }

      final result = {
        'doctor_syncs': {'successful': successfulDoctorSyncs, 'failed': failedDoctorSyncs},
        'product_syncs': {'successful': successfulProductSyncs, 'failed': failedProductSyncs},
        'total_successful': successfulDoctorSyncs + successfulProductSyncs,
        'total_failed': failedDoctorSyncs + failedProductSyncs,
      };

      if (errorMessages.isNotEmpty) {
        result['error_details'] = errorMessages;
      }

      return result;
    } catch (e) {
      log("Error in syncPendingUpdatesFromFile: $e");
      return {
        'error': e.toString(),
        'doctor_syncs': {'successful': successfulDoctorSyncs, 'failed': failedDoctorSyncs},
        'product_syncs': {'successful': successfulProductSyncs, 'failed': failedProductSyncs},
        'total_successful': successfulDoctorSyncs + successfulProductSyncs,
        'total_failed': failedDoctorSyncs + failedProductSyncs,
      };
    }
  }

  Future<Map<String, dynamic>> syncPendingProfileUpdates() async {
    int successfulProfileSyncs = 0;
    int failedProfileSyncs = 0;
    List<String> errorMessages = [];

    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = selectedFolder.value.isNotEmpty
          ? '${directory.path}/${selectedFolder.value}'
          : '${directory.path}/offline_data';

      final profileFile = File('$folderPath/update_profile.json');
      List<Map<String, dynamic>> profileUpdates = [];

      if (await profileFile.exists()) {
        final jsonString = await profileFile.readAsString();
        final jsonData = jsonDecode(jsonString);
        if (jsonData['pending_updates'] != null) {
          profileUpdates = List<Map<String, dynamic>>.from(jsonData['pending_updates']);
        }
      }

      for (var pendingProfile in profileUpdates.where((p) => p['status'] == 'pending')) {
        try {
          String profileId =
              pendingProfile['id']?.toString() ??
                  DateTime.now().millisecondsSinceEpoch.toString();

          if (pendingProfile['id'] == null) {
            pendingProfile['id'] = profileId;
          }

          final success = await _syncProfileUpdate(pendingProfile);

          if (success) {
            successfulProfileSyncs++;
            await _markProfileUpdateAsSynced(profileId);
          } else {
            failedProfileSyncs++;
            await _incrementProfileSyncAttempts(profileId);
            errorMessages.add(
              "Failed to sync profile update: ${pendingProfile['data']?['FullName'] ?? 'Unknown'}",
            );
          }
        } catch (e) {
          failedProfileSyncs++;
          String profileId =
              pendingProfile['id']?.toString() ??
                  DateTime.now().millisecondsSinceEpoch.toString();
          await _incrementProfileSyncAttempts(profileId);
          errorMessages.add(
            "Error syncing profile ${pendingProfile['data']?['FullName'] ?? 'Unknown'}: $e",
          );
        }
      }

      final result = {
        'profile_syncs': {'successful': successfulProfileSyncs, 'failed': failedProfileSyncs},
        'total_successful': successfulProfileSyncs,
        'total_failed': failedProfileSyncs,
      };

      if (errorMessages.isNotEmpty) {
        result['error_details'] = errorMessages;
      }

      return result;
    } catch (e) {
      log("Error in syncPendingProfileUpdates: $e");
      return {
        'error': e.toString(),
        'profile_syncs': {'successful': successfulProfileSyncs, 'failed': failedProfileSyncs},
        'total_successful': successfulProfileSyncs,
        'total_failed': failedProfileSyncs,
      };
    }
  }

  // Keep legacy methods for backward compatibility
  Future<Map<String, dynamic>> syncPendingInserts() async {
    return await syncPendingInsertsFromFile();
  }

  Future<Map<String, dynamic>> syncPendingUpdates() async {
    return await syncPendingUpdatesFromFile();
  }

  // ============================================================================
  // SYNC HELPER METHODS
  // ============================================================================

  Future<bool> _syncDoctorInsert(Map<String, dynamic> pendingDoctor) async {
    try {
      if (!await Network.isConnected()) {
        log("No internet connection for syncing doctor");
        return false;
      }

      final doctorData = pendingDoctor['data'];
      log("Doctor Data : $doctorData insertDoctorURL : $insertDoctorURL");

      var response = await DioClient().post(insertDoctorURL, doctorData);

      if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
        log("Successfully synced doctor: ${doctorData['MstrDoctorName']}");
        return true;
      } else {
        log("Failed to sync doctor: ${response['Message'] ?? 'Unknown error'}");
        return false;
      }
    } catch (e) {
      log("Error syncing doctor insert: $e");
      return false;
    }
  }

  Future<bool> _syncDoctorUpdate(Map<String, dynamic> pendingDoctor) async {
    try {
      if (!await Network.isConnected()) {
        log("No internet connection for syncing doctor update");
        return false;
      }

      final doctorData = pendingDoctor['data'];
      log("Doctor Update Data : $doctorData updateDoctorURL : $insertDoctorURL");

      var response = await DioClient().post(insertDoctorURL, doctorData);

      if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
        log("Successfully synced doctor update: ${doctorData['MstrDoctorName']}");
        return true;
      } else {
        log("Failed to sync doctor update: ${response['Message'] ?? 'Unknown error'}");
        return false;
      }
    } catch (e) {
      log("Error syncing doctor update: $e");
      return false;
    }
  }

  Future<bool> _syncProductInsert(Map<String, dynamic> pendingProduct) async {
    try {
      if (!await Network.isConnected()) {
        log("No internet connection for syncing product");
        return false;
      }

      final productData = pendingProduct['data'];

      var response = await DioClient().post(insertProductURL, productData);

      if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
        log("Successfully synced product listing");
        return true;
      } else {
        log("Failed to sync product: ${response['Message'] ?? 'Unknown error'}");
        return false;
      }
    } catch (e) {
      log("Error syncing product insert: $e");
      return false;
    }
  }

  Future<bool> _syncProductUpdate(Map<String, dynamic> pendingProduct) async {
    try {
      if (!await Network.isConnected()) {
        log("No internet connection for syncing product update");
        return false;
      }

      final productData = pendingProduct['data'];

      var response = await DioClient().post(insertProductURL, productData);

      if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
        log("Successfully synced product update");
        return true;
      } else {
        log("Failed to sync product update: ${response['Message'] ?? 'Unknown error'}");
        return false;
      }
    } catch (e) {
      log("Error syncing product update: $e");
      return false;
    }
  }

  Future<bool> _syncProfileUpdate(Map<String, dynamic> pendingProfile) async {
    try {
      if (!await Network.isConnected()) {
        log("No internet connection for syncing profile");
        return false;
      }

      final profileData = pendingProfile['data'];
      log("Profile Data : $profileData profileUpdateURL : $profileUpdateURL");

      var response = await DioClient().post(profileUpdateURL, profileData);

      if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
        log("Successfully synced profile: ${profileData['FullName']}");
        return true;
      } else {
        log("Failed to sync profile: ${response['Message'] ?? 'Unknown error'}");
        return false;
      }
    } catch (e) {
      log("Error syncing profile update: $e");
      return false;
    }
  }

  // ============================================================================
  // MARK AS SYNCED METHODS
  // ============================================================================

  Future<void> _markInsertAsSynced(String type, String id) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = selectedFolder.value.isNotEmpty
          ? '${directory.path}/${selectedFolder.value}'
          : '${directory.path}/offline_data';

      final fileName = type == 'doctor' ? 'insert_doctor.json' : 'insert_product_listing.json';
      final filePath = '$folderPath/$fileName';
      final file = File(filePath);

      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final jsonData = jsonDecode(jsonString);

        if (jsonData['pending_inserts'] != null) {
          List<Map<String, dynamic>> pendingList =
          List<Map<String, dynamic>>.from(jsonData['pending_inserts']);

          for (var item in pendingList) {
            if (item['id'] == id) {
              item['status'] = 'synced';
              item['synced_at'] = DateTime.now().toIso8601String();
              break;
            }
          }

          jsonData['pending_inserts'] = pendingList;
          jsonData['file_info']['last_updated'] = DateTime.now().toIso8601String();

          await file.writeAsString(const JsonEncoder.withIndent('  ').convert(jsonData));
        }
      }

      // Update local observables
      if (type == 'doctor') {
        final index = pendingDoctorInserts.indexWhere((item) => item['id'] == id);
        if (index >= 0) {
          pendingDoctorInserts[index]['status'] = 'synced';
          pendingDoctorInserts[index]['synced_at'] = DateTime.now().toIso8601String();
        }

        doctorList.removeWhere((doc) => doc['value'] == id && doc['IsOffline'] == true);
      } else {
        final index = pendingProductInserts.indexWhere((item) => item['id'] == id);
        if (index >= 0) {
          pendingProductInserts[index]['status'] = 'synced';
          pendingProductInserts[index]['synced_at'] = DateTime.now().toIso8601String();
        }
      }

      // NEW: Update metadata
      await _updateMetadata();
    } catch (e) {
      log("Error marking insert as synced: $e");
    }
  }

  Future<void> _markUpdateAsSynced(String type, String id) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = selectedFolder.value.isNotEmpty
          ? '${directory.path}/${selectedFolder.value}'
          : '${directory.path}/offline_data';

      final fileName = type == 'doctor' ? 'update_doctor.json' : 'update_product_listing.json';
      final filePath = '$folderPath/$fileName';
      final file = File(filePath);

      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final jsonData = jsonDecode(jsonString);

        if (jsonData['pending_updates'] != null) {
          List<Map<String, dynamic>> pendingList =
          List<Map<String, dynamic>>.from(jsonData['pending_updates']);

          for (var item in pendingList) {
            if (item['id'] == id) {
              item['status'] = 'synced';
              item['synced_at'] = DateTime.now().toIso8601String();
              break;
            }
          }

          jsonData['pending_updates'] = pendingList;
          jsonData['file_info']['last_updated'] = DateTime.now().toIso8601String();

          await file.writeAsString(const JsonEncoder.withIndent('  ').convert(jsonData));
        }
      }

      // Update local observables
      if (type == 'doctor') {
        final index = pendingDoctorUpdates.indexWhere((item) => item['id'] == id);
        if (index >= 0) {
          pendingDoctorUpdates[index]['status'] = 'synced';
          pendingDoctorUpdates[index]['synced_at'] = DateTime.now().toIso8601String();
        }

        final doctorIndex = doctorList.indexWhere((doc) => doc['value'] == id);
        if (doctorIndex >= 0) {
          doctorList[doctorIndex]['has_pending_update'] = false;
          doctorList[doctorIndex].remove('last_update_timestamp');
        }
      } else {
        final index = pendingProductUpdates.indexWhere((item) => item['id'] == id);
        if (index >= 0) {
          pendingProductUpdates[index]['status'] = 'synced';
          pendingProductUpdates[index]['synced_at'] = DateTime.now().toIso8601String();
        }
      }

      // NEW: Update metadata
      await _updateMetadata();
    } catch (e) {
      log("Error marking update as synced: $e");
    }
  }

  Future<void> _markProfileUpdateAsSynced(String profileId) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = selectedFolder.value.isNotEmpty
          ? '${directory.path}/${selectedFolder.value}'
          : '${directory.path}/offline_data';

      final filePath = '$folderPath/update_profile.json';
      final file = File(filePath);

      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final jsonData = jsonDecode(jsonString);

        if (jsonData['pending_updates'] != null) {
          List<Map<String, dynamic>> pendingList =
          List<Map<String, dynamic>>.from(jsonData['pending_updates']);

          for (var item in pendingList) {
            if (item['id'] == profileId) {
              item['status'] = 'synced';
              item['synced_at'] = DateTime.now().toIso8601String();
              break;
            }
          }

          jsonData['pending_updates'] = pendingList;
          jsonData['file_info']['last_updated'] = DateTime.now().toIso8601String();

          await file.writeAsString(const JsonEncoder.withIndent('  ').convert(jsonData));
        }
      }

      // NEW: Update metadata
      await _updateMetadata();
    } catch (e) {
      log("Error marking profile update as synced: $e");
    }
  }

  // ============================================================================
  // INCREMENT SYNC ATTEMPTS METHODS
  // ============================================================================

  Future<void> _incrementSyncAttempts(String type, String id) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = selectedFolder.value.isNotEmpty
          ? '${directory.path}/${selectedFolder.value}'
          : '${directory.path}/offline_data';

      final fileName = type == 'doctor' ? 'insert_doctor.json' : 'insert_product_listing.json';
      final filePath = '$folderPath/$fileName';
      final file = File(filePath);

      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final jsonData = jsonDecode(jsonString);

        if (jsonData['pending_inserts'] != null) {
          List<Map<String, dynamic>> pendingList =
          List<Map<String, dynamic>>.from(jsonData['pending_inserts']);

          for (var item in pendingList) {
            if (item['id'] == id) {
              item['sync_attempts'] = (item['sync_attempts'] ?? 0) + 1;
              item['last_sync_attempt'] = DateTime.now().toIso8601String();
              break;
            }
          }

          jsonData['pending_inserts'] = pendingList;
          jsonData['file_info']['last_updated'] = DateTime.now().toIso8601String();

          await file.writeAsString(const JsonEncoder.withIndent('  ').convert(jsonData));
        }
      }

      final targetList = type == 'doctor' ? pendingDoctorInserts : pendingProductInserts;
      final index = targetList.indexWhere((item) => item['id'] == id);
      if (index >= 0) {
        targetList[index]['sync_attempts'] = (targetList[index]['sync_attempts'] ?? 0) + 1;
        targetList[index]['last_sync_attempt'] = DateTime.now().toIso8601String();
      }
    } catch (e) {
      log("Error incrementing sync attempts: $e");
    }
  }

  Future<void> _incrementUpdateSyncAttempts(String type, String id) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = selectedFolder.value.isNotEmpty
          ? '${directory.path}/${selectedFolder.value}'
          : '${directory.path}/offline_data';

      final fileName = type == 'doctor' ? 'update_doctor.json' : 'update_product_listing.json';
      final filePath = '$folderPath/$fileName';
      final file = File(filePath);

      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final jsonData = jsonDecode(jsonString);

        if (jsonData['pending_updates'] != null) {
          List<Map<String, dynamic>> pendingList =
          List<Map<String, dynamic>>.from(jsonData['pending_updates']);

          for (var item in pendingList) {
            if (item['id'] == id) {
              item['sync_attempts'] = (item['sync_attempts'] ?? 0) + 1;
              item['last_sync_attempt'] = DateTime.now().toIso8601String();
              break;
            }
          }

          jsonData['pending_updates'] = pendingList;
          jsonData['file_info']['last_updated'] = DateTime.now().toIso8601String();

          await file.writeAsString(const JsonEncoder.withIndent('  ').convert(jsonData));
        }
      }

      final targetList = type == 'doctor' ? pendingDoctorUpdates : pendingProductUpdates;
      final index = targetList.indexWhere((item) => item['id'] == id);
      if (index >= 0) {
        targetList[index]['sync_attempts'] = (targetList[index]['sync_attempts'] ?? 0) + 1;
        targetList[index]['last_sync_attempt'] = DateTime.now().toIso8601String();
      }
    } catch (e) {
      log("Error incrementing update sync attempts: $e");
    }
  }

  Future<void> _incrementProfileSyncAttempts(String profileId) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = selectedFolder.value.isNotEmpty
          ? '${directory.path}/${selectedFolder.value}'
          : '${directory.path}/offline_data';

      final filePath = '$folderPath/update_profile.json';
      final file = File(filePath);

      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final jsonData = jsonDecode(jsonString);

        if (jsonData['pending_updates'] != null) {
          List<Map<String, dynamic>> pendingList =
          List<Map<String, dynamic>>.from(jsonData['pending_updates']);

          for (var item in pendingList) {
            if (item['id'] == profileId) {
              item['sync_attempts'] = (item['sync_attempts'] ?? 0) + 1;
              item['last_sync_attempt'] = DateTime.now().toIso8601String();
              break;
            }
          }

          jsonData['pending_updates'] = pendingList;
          jsonData['file_info']['last_updated'] = DateTime.now().toIso8601String();

          await file.writeAsString(const JsonEncoder.withIndent('  ').convert(jsonData));
        }
      }
    } catch (e) {
      log("Error incrementing profile sync attempts: $e");
    }
  }

  // ============================================================================
  // CLEAR SYNCED RECORDS
  // ============================================================================

  Future<void> clearSyncedRecords() async {
    try {
      await Future.wait([
        _clearSyncedFromFile('insert_doctor.json', pendingDoctorInserts, 'pending_inserts'),
        _clearSyncedFromFile(
            'insert_product_listing.json', pendingProductInserts, 'pending_inserts'),
        _clearSyncedFromFile('update_doctor.json', pendingDoctorUpdates, 'pending_updates'),
        _clearSyncedFromFile(
            'update_product_listing.json', pendingProductUpdates, 'pending_updates'),
        _clearSyncedProfileUpdatesFromFile(),
      ]);

      // NEW: Update metadata
      await _updateMetadata();
      SyncCache().invalidate('sync_stats');
    } catch (e) {
      log("Error clearing synced records: $e");
    }
  }

  Future<void> _clearSyncedFromFile(
      String fileName,
      RxList<Map<String, dynamic>> observableList,
      String jsonKey,
      ) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = selectedFolder.value.isNotEmpty
          ? '${directory.path}/${selectedFolder.value}'
          : '${directory.path}/offline_data';

      final filePath = '$folderPath/$fileName';
      final file = File(filePath);

      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final jsonData = jsonDecode(jsonString);

        if (jsonData[jsonKey] != null) {
          List<Map<String, dynamic>> pendingList =
          List<Map<String, dynamic>>.from(jsonData[jsonKey]);

          pendingList.removeWhere((item) => item['status'] == 'synced');
          observableList.removeWhere((item) => item['status'] == 'synced');

          jsonData[jsonKey] = pendingList;
          jsonData['total_pending'] = pendingList.length;
          jsonData['file_info']['last_updated'] = DateTime.now().toIso8601String();

          await file.writeAsString(const JsonEncoder.withIndent('  ').convert(jsonData));
        }
      }
    } catch (e) {
      log("Error clearing synced from file $fileName: $e");
    }
  }

  Future<void> _clearSyncedProfileUpdatesFromFile() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = selectedFolder.value.isNotEmpty
          ? '${directory.path}/${selectedFolder.value}'
          : '${directory.path}/offline_data';

      final filePath = '$folderPath/update_profile.json';
      final file = File(filePath);

      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final jsonData = jsonDecode(jsonString);

        if (jsonData['pending_updates'] != null) {
          List<Map<String, dynamic>> pendingList =
          List<Map<String, dynamic>>.from(jsonData['pending_updates']);

          pendingList.removeWhere((item) => item['status'] == 'synced');

          jsonData['pending_updates'] = pendingList;
          jsonData['total_pending'] = pendingList.length;
          jsonData['file_info']['last_updated'] = DateTime.now().toIso8601String();

          await file.writeAsString(const JsonEncoder.withIndent('  ').convert(jsonData));
        }
      }
    } catch (e) {
      log("Error clearing synced profile updates from file: $e");
    }
  }

  // ============================================================================
  // GET PENDING STATS FROM FILES
  // ============================================================================

  Future<Map<String, dynamic>> getPendingInsertsStatsFromFile() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = selectedFolder.value.isNotEmpty
          ? '${directory.path}/${selectedFolder.value}'
          : '${directory.path}/offline_data';

      final doctorFile = File('$folderPath/insert_doctor.json');
      List<Map<String, dynamic>> doctorInserts = [];
      if (await doctorFile.exists()) {
        final jsonString = await doctorFile.readAsString();
        final jsonData = jsonDecode(jsonString);
        if (jsonData['pending_inserts'] != null) {
          doctorInserts = List<Map<String, dynamic>>.from(jsonData['pending_inserts']);
        }
      }

      final productFile = File('$folderPath/insert_product_listing.json');
      List<Map<String, dynamic>> productInserts = [];
      if (await productFile.exists()) {
        final jsonString = await productFile.readAsString();
        final jsonData = jsonDecode(jsonString);
        if (jsonData['pending_inserts'] != null) {
          productInserts = List<Map<String, dynamic>>.from(jsonData['pending_inserts']);
        }
      }

      final pendingDoctors = doctorInserts.where((doc) => doc['status'] == 'pending').length;
      final syncedDoctors = doctorInserts.where((doc) => doc['status'] == 'synced').length;
      final pendingProducts = productInserts.where((prod) => prod['status'] == 'pending').length;
      final syncedProducts = productInserts.where((prod) => prod['status'] == 'synced').length;

      return {
        'doctors': {
          'pending': pendingDoctors,
          'synced': syncedDoctors,
          'total': doctorInserts.length
        },
        'products': {
          'pending': pendingProducts,
          'synced': syncedProducts,
          'total': productInserts.length
        },
        'overall': {
          'pending': pendingDoctors + pendingProducts,
          'synced': syncedDoctors + syncedProducts,
          'total': doctorInserts.length + productInserts.length,
        },
      };
    } catch (e) {
      log("Error reading pending inserts stats from file: $e");
      return {
        'doctors': {'pending': 0, 'synced': 0, 'total': 0},
        'products': {'pending': 0, 'synced': 0, 'total': 0},
        'overall': {'pending': 0, 'synced': 0, 'total': 0},
      };
    }
  }

  Future<Map<String, dynamic>> getPendingUpdatesStatsFromFile() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = selectedFolder.value.isNotEmpty
          ? '${directory.path}/${selectedFolder.value}'
          : '${directory.path}/offline_data';

      final doctorFile = File('$folderPath/update_doctor.json');
      List<Map<String, dynamic>> doctorUpdates = [];
      if (await doctorFile.exists()) {
        final jsonString = await doctorFile.readAsString();
        final jsonData = jsonDecode(jsonString);
        if (jsonData['pending_updates'] != null) {
          doctorUpdates = List<Map<String, dynamic>>.from(jsonData['pending_updates']);
        }
      }

      final productFile = File('$folderPath/update_product_listing.json');
      List<Map<String, dynamic>> productUpdates = [];
      if (await productFile.exists()) {
        final jsonString = await productFile.readAsString();
        final jsonData = jsonDecode(jsonString);
        if (jsonData['pending_updates'] != null) {
          productUpdates = List<Map<String, dynamic>>.from(jsonData['pending_updates']);
        }
      }

      final pendingDoctors = doctorUpdates.where((doc) => doc['status'] == 'pending').length;
      final syncedDoctors = doctorUpdates.where((doc) => doc['status'] == 'synced').length;
      final pendingProducts = productUpdates.where((prod) => prod['status'] == 'pending').length;
      final syncedProducts = productUpdates.where((prod) => prod['status'] == 'synced').length;

      return {
        'doctors': {
          'pending': pendingDoctors,
          'synced': syncedDoctors,
          'total': doctorUpdates.length
        },
        'products': {
          'pending': pendingProducts,
          'synced': syncedProducts,
          'total': productUpdates.length
        },
        'overall': {
          'pending': pendingDoctors + pendingProducts,
          'synced': syncedDoctors + syncedProducts,
          'total': doctorUpdates.length + productUpdates.length,
        },
      };
    } catch (e) {
      log("Error reading pending updates stats from file: $e");
      return {
        'doctors': {'pending': 0, 'synced': 0, 'total': 0},
        'products': {'pending': 0, 'synced': 0, 'total': 0},
        'overall': {'pending': 0, 'synced': 0, 'total': 0},
      };
    }
  }

  Future<Map<String, dynamic>> getPendingProfileUpdateStats() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = selectedFolder.value.isNotEmpty
          ? '${directory.path}/${selectedFolder.value}'
          : '${directory.path}/offline_data';

      final profileFile = File('$folderPath/update_profile.json');
      List<Map<String, dynamic>> profileUpdates = [];

      if (await profileFile.exists()) {
        final jsonString = await profileFile.readAsString();
        final jsonData = jsonDecode(jsonString);
        if (jsonData['pending_updates'] != null) {
          profileUpdates = List<Map<String, dynamic>>.from(jsonData['pending_updates']);
        }
      }

      final pendingProfiles = profileUpdates.where((prof) => prof['status'] == 'pending').length;
      final syncedProfiles = profileUpdates.where((prof) => prof['status'] == 'synced').length;

      return {
        'profiles': {
          'pending': pendingProfiles,
          'synced': syncedProfiles,
          'total': profileUpdates.length
        },
      };
    } catch (e) {
      log("Error reading pending profile update stats: $e");
      return {
        'profiles': {'pending': 0, 'synced': 0, 'total': 0},
      };
    }
  }

  Future<void> clearSyncedProfileUpdates() async {
    try {
      await _clearSyncedProfileUpdatesFromFile();
    } catch (e) {
      log("Error clearing synced profile updates: $e");
    }
  }

  // ============================================================================
  // LEGACY STATS METHODS (keep for backward compatibility)
  // ============================================================================

  Map<String, dynamic> getPendingInsertsStats() {
    final pendingDoctors = pendingDoctorInserts.where((doc) => doc['status'] == 'pending').length;
    final syncedDoctors = pendingDoctorInserts.where((doc) => doc['status'] == 'synced').length;
    final pendingProducts =
        pendingProductInserts.where((prod) => prod['status'] == 'pending').length;
    final syncedProducts =
        pendingProductInserts.where((prod) => prod['status'] == 'synced').length;

    return {
      'doctors': {
        'pending': pendingDoctors,
        'synced': syncedDoctors,
        'total': pendingDoctorInserts.length,
      },
      'products': {
        'pending': pendingProducts,
        'synced': syncedProducts,
        'total': pendingProductInserts.length,
      },
      'overall': {
        'pending': pendingDoctors + pendingProducts,
        'synced': syncedDoctors + syncedProducts,
        'total': pendingDoctorInserts.length + pendingProductInserts.length,
      },
    };
  }

  Map<String, dynamic> getPendingUpdatesStats() {
    final pendingDoctors = pendingDoctorUpdates.where((doc) => doc['status'] == 'pending').length;
    final syncedDoctors = pendingDoctorUpdates.where((doc) => doc['status'] == 'synced').length;
    final pendingProducts =
        pendingProductUpdates.where((prod) => prod['status'] == 'pending').length;
    final syncedProducts =
        pendingProductUpdates.where((prod) => prod['status'] == 'synced').length;

    return {
      'doctors': {
        'pending': pendingDoctors,
        'synced': syncedDoctors,
        'total': pendingDoctorUpdates.length,
      },
      'products': {
        'pending': pendingProducts,
        'synced': syncedProducts,
        'total': pendingProductUpdates.length,
      },
      'overall': {
        'pending': pendingDoctors + pendingProducts,
        'synced': syncedDoctors + syncedProducts,
        'total': pendingDoctorUpdates.length + pendingProductUpdates.length,
      },
    };
  }

  // ============================================================================
  // DELETE OPERATIONS (for offline delete support)
  // ============================================================================

  Future<bool> storePendingDelete(
      String itemId,
      String itemType,
      Map<String, dynamic> itemData,
      ) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = selectedFolder.value.isNotEmpty
          ? '${directory.path}/${selectedFolder.value}'
          : '${directory.path}/offline_data';

      final folder = Directory(folderPath);
      if (!await folder.exists()) {
        await folder.create(recursive: true);
      }

      final filePath = '$folderPath/pending_deletes.json';

      List<Map<String, dynamic>> existingDeletes = [];
      final file = File(filePath);

      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final jsonData = jsonDecode(jsonString);
        if (jsonData['pending_deletes'] != null) {
          existingDeletes = List<Map<String, dynamic>>.from(jsonData['pending_deletes']);
        }
      }

      final deleteData = {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'item_id': itemId,
        'item_type': itemType,
        'item_data': itemData,
        'status': 'pending',
        'timestamp': DateTime.now().toIso8601String(),
        'sync_attempts': 0,
      };

      existingDeletes.add(deleteData);

      final updatedData = {
        'file_info': {
          'type': 'pending_deletes',
          'created': DateTime.now().toIso8601String(),
          'last_updated': DateTime.now().toIso8601String(),
        },
        'pending_deletes': existingDeletes,
        'total_pending': existingDeletes.length,
      };

      await file.writeAsString(const JsonEncoder.withIndent('  ').convert(updatedData));

      // Update metadata
      await _updateMetadata();

      log("Delete operation stored for offline sync: $itemType - $itemId");
      return true;
    } catch (e) {
      log("Error storing pending delete: $e");
      return false;
    }
  }

  Future<Map<String, dynamic>> syncPendingDeletes() async {
    int successfulDeletes = 0;
    int failedDeletes = 0;
    List<String> errorMessages = [];

    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = selectedFolder.value.isNotEmpty
          ? '${directory.path}/${selectedFolder.value}'
          : '${directory.path}/offline_data';

      final deleteFile = File('$folderPath/pending_deletes.json');
      List<Map<String, dynamic>> pendingDeletes = [];

      if (await deleteFile.exists()) {
        final jsonString = await deleteFile.readAsString();
        final jsonData = jsonDecode(jsonString);
        if (jsonData['pending_deletes'] != null) {
          pendingDeletes = List<Map<String, dynamic>>.from(jsonData['pending_deletes']);
        }
      }

      for (var pendingDelete in pendingDeletes.where((d) => d['status'] == 'pending')) {
        try {
          final success = await _syncDeleteOperation(pendingDelete);
          if (success) {
            successfulDeletes++;
            await _markDeleteAsSynced(pendingDelete['id']);
          } else {
            failedDeletes++;
            await _incrementDeleteSyncAttempts(pendingDelete['id']);
            errorMessages.add(
              "Failed to delete ${pendingDelete['item_type']}: ${pendingDelete['item_id']}",
            );
          }
        } catch (e) {
          failedDeletes++;
          await _incrementDeleteSyncAttempts(pendingDelete['id']);
          errorMessages.add(
            "Error syncing delete for ${pendingDelete['item_type']} ${pendingDelete['item_id']}: $e",
          );
        }
      }

      final result = {
        'delete_syncs': {'successful': successfulDeletes, 'failed': failedDeletes},
        'total_successful': successfulDeletes,
        'total_failed': failedDeletes,
      };

      if (errorMessages.isNotEmpty) {
        result['error_details'] = errorMessages;
      }

      return result;
    } catch (e) {
      log("Error in syncPendingDeletes: $e");
      return {
        'error': e.toString(),
        'delete_syncs': {'successful': successfulDeletes, 'failed': failedDeletes},
        'total_successful': successfulDeletes,
        'total_failed': failedDeletes,
      };
    }
  }

  Future<bool> _syncDeleteOperation(Map<String, dynamic> pendingDelete) async {
    try {
      if (!await Network.isConnected()) {
        log("No internet connection for syncing delete");
        return false;
      }

      final itemType = pendingDelete['item_type'];
      final itemId = pendingDelete['item_id'];

      String apiEndpoint = '';
      Map<String, dynamic> deleteParams = {};

      // NOTE: Make sure these URLs are defined in your url.dart file
      // If not, add them like: const deleteDoctorURL = "your_api_endpoint/deleteDoctor";
      switch (itemType) {
        case 'doctor':
        // Use your existing delete URL or add: const deleteDoctorURL = "...";
          apiEndpoint = deleteDoctorsURL;
          deleteParams = {'UserID': PreferenceUtils.getLoginUserId(), 'MstrDoctorID': itemId};
          break;
        case 'product':
        // Use your existing delete URL or add: const deleteProductURL = "...";
          apiEndpoint = deleteProductsURL;
          deleteParams = {'UserID': PreferenceUtils.getLoginUserId(), 'ProductID': itemId};
          break;
        default:
          log("Unknown item type for delete: $itemType");
          return false;
      }

      var response = await DioClient().post(apiEndpoint, deleteParams);

      if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
        log("Successfully synced delete for $itemType: $itemId");
        return true;
      } else {
        log("Failed to sync delete: ${response['Message'] ?? 'Unknown error'}");
        return false;
      }
    } catch (e) {
      log("Error syncing delete operation: $e");
      return false;
    }
  }

  Future<void> _markDeleteAsSynced(String deleteId) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = selectedFolder.value.isNotEmpty
          ? '${directory.path}/${selectedFolder.value}'
          : '${directory.path}/offline_data';

      final filePath = '$folderPath/pending_deletes.json';
      final file = File(filePath);

      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final jsonData = jsonDecode(jsonString);

        if (jsonData['pending_deletes'] != null) {
          List<Map<String, dynamic>> pendingList =
          List<Map<String, dynamic>>.from(jsonData['pending_deletes']);

          for (var item in pendingList) {
            if (item['id'] == deleteId) {
              item['status'] = 'synced';
              item['synced_at'] = DateTime.now().toIso8601String();
              break;
            }
          }

          jsonData['pending_deletes'] = pendingList;
          jsonData['file_info']['last_updated'] = DateTime.now().toIso8601String();

          await file.writeAsString(const JsonEncoder.withIndent('  ').convert(jsonData));
        }
      }

      await _updateMetadata();
    } catch (e) {
      log("Error marking delete as synced: $e");
    }
  }

  Future<void> _incrementDeleteSyncAttempts(String deleteId) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = selectedFolder.value.isNotEmpty
          ? '${directory.path}/${selectedFolder.value}'
          : '${directory.path}/offline_data';

      final filePath = '$folderPath/pending_deletes.json';
      final file = File(filePath);

      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final jsonData = jsonDecode(jsonString);

        if (jsonData['pending_deletes'] != null) {
          List<Map<String, dynamic>> pendingList =
          List<Map<String, dynamic>>.from(jsonData['pending_deletes']);

          for (var item in pendingList) {
            if (item['id'] == deleteId) {
              item['sync_attempts'] = (item['sync_attempts'] ?? 0) + 1;
              item['last_sync_attempt'] = DateTime.now().toIso8601String();
              break;
            }
          }

          jsonData['pending_deletes'] = pendingList;
          jsonData['file_info']['last_updated'] = DateTime.now().toIso8601String();

          await file.writeAsString(const JsonEncoder.withIndent('  ').convert(jsonData));
        }
      }
    } catch (e) {
      log("Error incrementing delete sync attempts: $e");
    }
  }

  // ============================================================================
  // UTILITY METHODS (your existing methods)
  // ============================================================================

  Future<bool> importJsonFromExternalSource() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        allowMultiple: true,
      );

      if (result != null) {
        final directory = await getApplicationDocumentsDirectory();
        final importTimestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
        final importFolderPath = '${directory.path}/imported_data_$importTimestamp';

        final importFolder = Directory(importFolderPath);
        if (!await importFolder.exists()) {
          await importFolder.create(recursive: true);
        }

        for (var file in result.files) {
          if (file.path != null) {
            final sourceFile = File(file.path!);
            final targetFile = File('$importFolderPath/${file.name}');
            await sourceFile.copy(targetFile.path);
          }
        }

        return true;
      }
      return false;
    } catch (e) {
      log("Error importing JSON files: $e");
      return false;
    }
  }

  List<Map<String, dynamic>> getFilteredDoctors({String? categoryId, String? searchText}) {
    List<Map<String, dynamic>> filtered = List.from(doctorList);

    if (categoryId != null && categoryId.isNotEmpty && categoryId != "ALL") {
      filtered = filtered.where((doctor) {
        return doctor['CategoryId']?.toString() == categoryId;
      }).toList();
    }

    if (searchText != null && searchText.isNotEmpty) {
      filtered = filtered.where((doctor) {
        final name = doctor['Text']?.toString().toLowerCase() ?? '';
        final address = doctor['DoctorAddress']?.toString().toLowerCase() ?? '';
        final searchLower = searchText.toLowerCase();
        return name.contains(searchLower) || address.contains(searchLower);
      }).toList();
    }

    return filtered;
  }

  List<Map<String, dynamic>> getFilteredProducts({String? categoryId, String? searchText}) {
    List<Map<String, dynamic>> filteredProducts = List.from(productList);

    if (categoryId != null && categoryId.isNotEmpty && categoryId != '0') {
      filteredProducts = filteredProducts.where((product) {
        return product['CategoreyID']?.toString() == categoryId;
      }).toList();
    }

    if (searchText != null && searchText.isNotEmpty) {
      final searchLower = searchText.toLowerCase();
      filteredProducts = filteredProducts.where((product) {
        final productName = product['ProductName']?.toString().toLowerCase() ?? '';
        final description = product['Description']?.toString().toLowerCase() ?? '';
        return productName.contains(searchLower) || description.contains(searchLower);
      }).toList();
    }

    return filteredProducts;
  }

  Future<List<Map<String, dynamic>>> loadDoctorProducts(String doctorId) async {
    try {
      final doctor = doctorList.firstWhere(
            (doc) => doc['value'] == doctorId,
        orElse: () => <String, dynamic>{},
      );

      if (doctor.isNotEmpty && doctor.containsKey('products')) {
        return List<Map<String, dynamic>>.from(doctor['products']);
      }

      return <Map<String, dynamic>>[];
    } catch (e) {
      log('Error loading doctor products: $e');
      return <Map<String, dynamic>>[];
    }
  }

  Map<String, int> getProductCountByCategory() {
    Map<String, int> categoryCount = {};

    for (var product in productList) {
      final categoryId = product['CategoreyID']?.toString() ?? 'Unknown';
      final categoryName = product['CategoreyName']?.toString() ?? 'Unknown';
      final key = '$categoryName|$categoryId';

      categoryCount[key] = (categoryCount[key] ?? 0) + 1;
    }

    return categoryCount;
  }

  List<Map<String, dynamic>> getFilteredNotifications({
    String? searchText,
    DateTime? fromDate,
    DateTime? toDate,
  }) {
    List<Map<String, dynamic>> filtered = List.from(notificationList);

    if (searchText != null && searchText.isNotEmpty) {
      filtered = filtered.where((notification) {
        final title = notification['NotificationTitle']?.toString().toLowerCase() ?? '';
        final message = notification['NotificationMessage']?.toString().toLowerCase() ?? '';
        final searchLower = searchText.toLowerCase();

        return title.contains(searchLower) || message.contains(searchLower);
      }).toList();
    }

    if (fromDate != null || toDate != null) {
      filtered = filtered.where((notification) {
        try {
          final dateStr = notification['CreateDate']?.toString();
          if (dateStr == null || dateStr.isEmpty) return false;

          final notificationDate = DateTime.parse(dateStr);

          if (fromDate != null && notificationDate.isBefore(fromDate)) {
            return false;
          }

          if (toDate != null && notificationDate.isAfter(toDate)) {
            return false;
          }

          return true;
        } catch (e) {
          return false;
        }
      }).toList();
    }

    filtered.sort((a, b) {
      try {
        final dateA = DateTime.parse(a['CreateDate']?.toString() ?? '');
        final dateB = DateTime.parse(b['CreateDate']?.toString() ?? '');
        return dateB.compareTo(dateA);
      } catch (e) {
        return 0;
      }
    });

    return filtered;
  }

  String getAppLabel(String key, {String defaultValue = ''}) {
    try {
      return appLabels[key]?.toString() ?? defaultValue;
    } catch (e) {
      log("Error getting app label for key '$key': $e");
      return defaultValue;
    }
  }

  bool get hasAppLabels => appLabels.isNotEmpty;
  bool get hasNotificationData => notificationList.isNotEmpty;
  int get notificationCount => notificationList.length;

  int get unreadNotificationCount {
    return notificationList.where((notification) {
      final isRead = notification['IsRead']?.toString().toLowerCase();
      return isRead != 'true' && isRead != '1';
    }).length;
  }

  Map<String, dynamic> getAllAppLabels() => Map<String, dynamic>.from(appLabels);

  Future<Map<String, dynamic>?> readJsonFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        final jsonString = await file.readAsString();
        return jsonDecode(jsonString);
      }
      return null;
    } catch (e) {
      log("Error reading JSON file $filePath: $e");
      return null;
    }
  }
}