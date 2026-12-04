import 'dart:collection';
import 'dart:convert';

import 'package:remas_land/core/storage/local_storage.dart';

/// Single cached HTTP response payload with creation timestamp and TTL.
class CacheEntry {
  const CacheEntry({
    required this.key,
    required this.path,
    required this.data,
    required this.storedAtMs,
    required this.ttlMs,
  });

  final String key;
  final String path;
  final dynamic data;
  final int storedAtMs;
  final int ttlMs;

  int ageMs(int nowMs) => nowMs - storedAtMs;

  bool isExpired(int nowMs) => ageMs(nowMs) >= ttlMs;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'key': key,
    'path': path,
    'data': data,
    'storedAtMs': storedAtMs,
    'ttlMs': ttlMs,
  };

  static CacheEntry? tryParse(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final key = decoded['key'] as String?;
      final path = decoded['path'] as String?;
      final storedAtMs = (decoded['storedAtMs'] as num?)?.toInt();
      final ttlMs = (decoded['ttlMs'] as num?)?.toInt();
      if (key == null ||
          path == null ||
          storedAtMs == null ||
          ttlMs == null ||
          !decoded.containsKey('data')) {
        return null;
      }
      return CacheEntry(
        key: key,
        path: path,
        data: decoded['data'],
        storedAtMs: storedAtMs,
        ttlMs: ttlMs,
      );
    } on FormatException {
      return null;
    }
  }
}

/// Two-tier API response cache:
/// - **L1 (In-Memory LRU):** Sub-millisecond reads, capped at 64 entries.
/// - **L2 (Disk via [LocalStorage]):** Offline persistence across app restarts.
///
/// Never stores auth tokens or sensitive secrets (those endpoints are
/// `CachePolicy.networkOnly`), and wipes completely on Logout / 401.
class ApiCacheStore {
  ApiCacheStore({
    this._localStorage,
    this._maxMemoryEntries = 64,
    this._maxDiskEntryBytes = 240000,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const String _keyPrefix = 'api_cache::';
  static const String _indexKey = 'api_cache::_index';

  final LocalStorage? _localStorage;
  final int _maxMemoryEntries;
  final int _maxDiskEntryBytes;
  final DateTime Function() _clock;
  final LinkedHashMap<String, CacheEntry> _memory =
      LinkedHashMap<String, CacheEntry>();

  int get nowMs => _clock().millisecondsSinceEpoch;

  /// Reads an entry from L1 memory, falling back to L2 persistent storage.
  CacheEntry? read(String key) {
    final mem = _memory.remove(key);
    if (mem != null) {
      // Promote to most-recently-used position.
      _memory[key] = mem;
      return mem;
    }

    final storage = _localStorage;
    if (storage == null) return null;

    final raw = storage.getString('$_keyPrefix$key');
    if (raw == null || raw.isEmpty) return null;

    final parsed = CacheEntry.tryParse(raw);
    if (parsed == null) return null;

    _putMemory(key, parsed);
    return parsed;
  }

  /// Stores a JSON-serializable payload in L1 memory and L2 disk cache.
  Future<void> write({
    required String key,
    required String path,
    required dynamic data,
    required Duration ttl,
  }) async {
    final entry = CacheEntry(
      key: key,
      path: path,
      data: data,
      storedAtMs: nowMs,
      ttlMs: ttl.inMilliseconds,
    );
    _putMemory(key, entry);

    final storage = _localStorage;
    if (storage == null) return;

    try {
      final encoded = jsonEncode(entry.toJson());
      if (encoded.length > _maxDiskEntryBytes) return;
      await storage.setString('$_keyPrefix$key', encoded);
      await _trackDiskKey(storage, key);
    } on Object {
      // Non-serializable payloads stay safely in L1 without failing the request.
    }
  }

  /// Removes all cached entries whose normalized path starts with [pathPrefix].
  Future<void> invalidateByPrefix(String pathPrefix) async {
    _memory.removeWhere((_, entry) => entry.path.startsWith(pathPrefix));

    final storage = _localStorage;
    if (storage == null) return;

    final keys = _readDiskIndex(storage);
    final remaining = <String>[];
    for (final k in keys) {
      final raw = storage.getString('$_keyPrefix$k');
      final parsed = raw == null ? null : CacheEntry.tryParse(raw);
      if (parsed == null || parsed.path.startsWith(pathPrefix)) {
        await storage.remove('$_keyPrefix$k');
      } else {
        remaining.add(k);
      }
    }
    await storage.setString(_indexKey, jsonEncode(remaining));
  }

  /// Immediately wipes ALL L1 memory and L2 disk API caches (called on Logout & 401).
  Future<void> clearAll() async {
    _memory.clear();
    final storage = _localStorage;
    if (storage == null) return;

    final keys = _readDiskIndex(storage);
    for (final k in keys) {
      await storage.remove('$_keyPrefix$k');
    }
    await storage.remove(_indexKey);
  }

  void _putMemory(String key, CacheEntry entry) {
    _memory.remove(key);
    _memory[key] = entry;
    while (_memory.length > _maxMemoryEntries) {
      _memory.remove(_memory.keys.first);
    }
  }

  List<String> _readDiskIndex(LocalStorage storage) {
    final raw = storage.getString(_indexKey);
    if (raw == null || raw.isEmpty) return <String>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List<dynamic>) {
        return decoded.whereType<String>().toList();
      }
    } on FormatException {
      return <String>[];
    }
    return <String>[];
  }

  Future<void> _trackDiskKey(LocalStorage storage, String key) async {
    final keys = _readDiskIndex(storage);
    if (!keys.contains(key)) {
      keys.add(key);
      await storage.setString(_indexKey, jsonEncode(keys));
    }
  }
}
