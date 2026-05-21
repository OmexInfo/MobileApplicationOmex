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