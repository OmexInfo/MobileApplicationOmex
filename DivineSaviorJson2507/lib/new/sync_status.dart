import 'dart:developer';

import 'package:divine_savior_2507/utils/color_config.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

import '../modules/product/controllers/home_view_controller.dart';
import '../utils/network.dart';
import '../widget/widget/custom_snackbar.dart';

// ============================================================================
// OPTIMIZED SYNC STATUS WIDGET
// Uses StreamBuilder for reactive updates without rebuilding
// ============================================================================

class SyncStatusWidget extends StatelessWidget {
  final HomeViewController controller;

  const SyncStatusWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, dynamic>>(
      stream: controller.jsonDataController.value.syncStatsStream,
      initialData: const {
        'overall': {'pending': 0, 'synced': 0},
        'doctors': {'pending': 0, 'synced': 0},
        'products': {'pending': 0, 'synced': 0},
      },
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox.shrink();
        }

        final stats = snapshot.data!;
        final pendingCount = stats['overall']['pending'] ?? 0;
        final syncedCount = stats['overall']['synced'] ?? 0;

        // Don't show widget if nothing to display
        if (pendingCount == 0 && syncedCount == 0) {
          return const SizedBox.shrink();
        }

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: pendingCount > 0
                ? Colors.white
                : Colors.green.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: pendingCount > 0 ? Colors.grey : Colors.green,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                pendingCount > 0 ? Icons.sync_problem : Icons.sync,
                color: pendingCount > 0
                    ? ColorConfig.lightPrimaryColor
                    : Colors.green,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pendingCount > 0
                          ? "Offline Data: $pendingCount pending sync"
                          : "All data synced ($syncedCount items)",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: pendingCount > 0
                            ? ColorConfig.lightPrimaryColor
                            : Colors.green[800],
                      ),
                    ),
                    if (pendingCount > 0) ...[
                      const SizedBox(height: 4),
                      Text(
                        "Doctors: ${stats['doctors']['pending']} • Products: ${stats['products']['pending']}",
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ],
                ),
              ),
              if (pendingCount > 0) ...[
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => _showSyncOptions(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorConfig.lightPrimaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    minimumSize: const Size(0, 32),
                  ),
                  child: const Text("Sync", style: TextStyle(fontSize: 12)),
                ),
              ] else if (syncedCount > 0) ...[
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => controller.clearSyncedRecords(),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: const Size(0, 28),
                  ),
                  child: const Text("Clear", style: TextStyle(fontSize: 11)),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _showSyncOptions(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: screenHeight * 0.8,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: SyncOptionsBottomSheet(controller: controller),
      ),
    );
  }
}

// ============================================================================
// OPTIMIZED SYNC OPTIONS BOTTOM SHEET
// Also uses StreamBuilder with loading state management
// ============================================================================

class SyncOptionsBottomSheet extends StatefulWidget {
  final HomeViewController controller;

  const SyncOptionsBottomSheet({super.key, required this.controller});

  @override
  State<SyncOptionsBottomSheet> createState() => _SyncOptionsBottomSheetState();
}

class _SyncOptionsBottomSheetState extends State<SyncOptionsBottomSheet> {
  bool _isSyncing = false;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, dynamic>>(
      stream: widget.controller.jsonDataController.value.syncStatsStream,
      initialData: const {
        'overall': {'pending': 0, 'synced': 0},
        'doctors': {'pending': 0, 'synced': 0},
        'products': {'pending': 0, 'synced': 0},
      },
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox(
            height: 100,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final stats = snapshot.data!;

        return Column(
          children: [
            // Drag handle
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        FaIcon(
                          _isSyncing
                              ? FontAwesomeIcons.arrowsRotate
                              : FontAwesomeIcons.arrowsRotate,
                          color: ColorConfig.lightPrimaryColor,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _isSyncing ? "Syncing..." : "Sync Offline Data",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Sync items
                    syncItem(
                      "Doctors",
                      stats['doctors']['pending'] ?? 0,
                      stats['doctors']['synced'] ?? 0,
                      FontAwesomeIcons.userDoctor,
                    ),
                    const SizedBox(height: 8),
                    syncItem(
                      "Products",
                      stats['products']['pending'] ?? 0,
                      stats['products']['synced'] ?? 0,
                      FontAwesomeIcons.boxArchive,
                    ),

                    // Progress indicator during sync
                    if (_isSyncing) ...[
                      const SizedBox(height: 16),
                      const LinearProgressIndicator(),
                      const SizedBox(height: 8),
                      Text(
                        "Please wait while syncing...",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Bottom buttons
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                border: const Border(top: BorderSide(color: Colors.black)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey[400]!),
                      ),
                      child: TextButton(
                        onPressed: _isSyncing
                            ? null
                            : () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Cancel',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            color: _isSyncing ? Colors.grey : Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: _isSyncing
                            ? Colors.grey
                            : ColorConfig.lightPrimaryColor,
                      ),
                      child: TextButton(
                        onPressed: _isSyncing ? null : _performSync,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (_isSyncing) ...[
                              const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            Text(
                              _isSyncing ? 'Syncing...' : 'Sync All',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget syncItem(String title, int pending, int synced, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        children: [
          FaIcon(icon, color: Colors.grey[600], size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (pending > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: ColorConfig.lightPrimaryColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                "$pending pending",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            )
          else if (synced > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                "$synced synced",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            )
          else
            Text(
              "No data",
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
        ],
      ),
    );
  }

  Future<void> _performSync() async {
    if (_isSyncing) return;

    setState(() => _isSyncing = true);

    try {
      await widget.controller.syncPendingOfflineData();

      // Give some time for UI to update
      await Future.delayed(const Duration(milliseconds: 500));

      if (mounted) {
        Navigator.pop(context);
      }
    } finally {
      if (mounted) {
        setState(() => _isSyncing = false);
      }
    }
  }
}

// ============================================================================
// OPTIMIZED HOME VIEW CONTROLLER EXTENSION
// Uses smartSync with retry logic and better error handling
// ============================================================================

extension HomeNewControllerSync on HomeViewController {
  /// Main sync method - now using optimized smartSync
  Future<void> syncPendingOfflineData() async {
    try {
      // Check internet connection
      if (!await Network.isConnected()) {
        CustomSnackBarHelper.showGetXCustomSnackBar(
          message: "No internet connection for syncing",
          backgroundColor: Colors.red,
        );
        return;
      }

      // Use optimized smart sync with retry logic
      final syncResults = await jsonDataController.value.smartSync();

      // Handle errors
      if (syncResults.containsKey('error')) {
        CustomSnackBarHelper.showGetXCustomSnackBar(
          message: "Sync failed: ${syncResults['error']}",
          backgroundColor: Colors.red,
        );
        return;
      }

      // Get results
      final totalSuccessful = syncResults['total_successful'] as int? ?? 0;
      final totalFailed = syncResults['total_failed'] as int? ?? 0;

      // Prepare message
      String message = "";
      Color backgroundColor = Colors.green;

      if (totalSuccessful > 0 && totalFailed == 0) {
        message = "Successfully synced $totalSuccessful items";
        backgroundColor = Colors.green;
      } else if (totalSuccessful > 0 && totalFailed > 0) {
        message = "Synced $totalSuccessful items, $totalFailed failed";
        backgroundColor = ColorConfig.lightPrimaryColor;
      } else if (totalSuccessful == 0 && totalFailed > 0) {
        message = "Failed to sync $totalFailed items";
        backgroundColor = Colors.red;
      } else {
        message = "No items to sync";
        backgroundColor = Colors.grey;
      }

      // Show result
      CustomSnackBarHelper.showGetXCustomSnackBar(
        message: message,
        backgroundColor: backgroundColor,
      );

      // Refresh data if successful
      if (totalSuccessful > 0) {
        await _refreshAfterSync();
      }
    } catch (e) {
      log("Error syncing offline data: $e");
      CustomSnackBarHelper.showGetXCustomSnackBar(
        message: "Sync error: ${e.toString()}",
        backgroundColor: Colors.red,
      );
    }
  }

  /// Refresh data after successful sync
  Future<void> _refreshAfterSync() async {
    try {
      if (isJsonMode.value) {
        await loadDataFromJson();
      } else {
        currentPage.value = 1;
        await Future.wait([
          fetchCategoryListJson(),
          fetchDoctorListJson(),
          fetchProductListJson(),
        ]);
      }
    } catch (e) {
      log("Error refreshing data after sync: $e");
    }
  }

  /// Clear synced records
  Future<void> clearSyncedRecords() async {
    try {
      if (isJsonMode.value) {
        await jsonDataController.value.clearSyncedRecords();
        CustomSnackBarHelper.showGetXCustomSnackBar(
          message: "Cleared synced records",
          backgroundColor: Colors.green,
        );
      }
    } catch (e) {
      log("Error clearing synced records: $e");
      CustomSnackBarHelper.showGetXCustomSnackBar(
        message: "Failed to clear synced records",
        backgroundColor: Colors.red,
      );
    }
  }

  /// Get sync status - now using optimized quick stats
  Future<Map<String, dynamic>> getSyncStatus() async {
    return await jsonDataController.value.getQuickSyncStats();
  }
}