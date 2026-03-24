import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:spark/models/spark_note.dart';

/// LocalSparkStore：MVP 本地数据层。
///
/// - 使用 SharedPreferences 持久化，确保重启应用后数据不丢失。
/// - 统一通过该服务操作数据，方便后续替换为数据库实现。
class LocalSparkStore {
  static const String _storageKey = 'spark_notes_v1';

  List<SparkNote> _memory = <SparkNote>[];
  bool _loaded = false;

  Future<void> _ensureLoaded() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      _memory = <SparkNote>[];
      _loaded = true;
      return;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        _memory = decoded
            .whereType<Map>()
            .map(
              (item) => SparkNote.fromJson(
                item.map(
                  (key, value) => MapEntry(key.toString(), value),
                ),
              ),
            )
            .toList(growable: true);
      } else {
        _memory = <SparkNote>[];
      }
    } catch (_) {
      // 数据损坏时降级为空，避免应用崩溃。
      _memory = <SparkNote>[];
    }

    _loaded = true;
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final payload = _memory.map((note) => note.toJson()).toList(growable: false);
    await prefs.setString(_storageKey, jsonEncode(payload));
  }

  Future<void> saveSpark(SparkNote note) async {
    await _ensureLoaded();
    _memory.insert(0, note);
    await _persist();
  }

  Future<List<SparkNote>> getAllSparks() async {
    await _ensureLoaded();
    return List<SparkNote>.unmodifiable(_memory);
  }

  Future<SparkNote?> getSparkById(String id) async {
    await _ensureLoaded();
    for (final note in _memory) {
      if (note.id == id) return note;
    }
    return null;
  }

  Future<void> updateSpark(SparkNote updatedNote) async {
    await _ensureLoaded();
    final index = _memory.indexWhere((note) => note.id == updatedNote.id);
    if (index < 0) return;
    _memory[index] = updatedNote;
    _memory.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    await _persist();
  }

  Future<void> deleteSpark(String id) async {
    await _ensureLoaded();
    _memory.removeWhere((note) => note.id == id);
    await _persist();
  }

  Future<void> toggleFavorite(String id) async {
    await _ensureLoaded();
    final index = _memory.indexWhere((note) => note.id == id);
    if (index < 0) return;
    final current = _memory[index];
    _memory[index] = current.copyWith(isFavorite: !current.isFavorite);
    await _persist();
  }

  Future<List<SparkNote>> searchSparks(String query) async {
    await _ensureLoaded();
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return List<SparkNote>.unmodifiable(_memory);
    return _memory.where((note) {
      final textHit = note.rawText.toLowerCase().contains(q);
      final tagHit = note.tags.any((tag) => tag.toLowerCase().contains(q));
      return textHit || tagHit;
    }).toList(growable: false);
  }

  Future<List<SparkNote>> getDailyReview({
    int limit = 3,
    DateTime? now,
  }) async {
    await _ensureLoaded();
    if (_memory.isEmpty) return <SparkNote>[];

    final base = now ?? DateTime.now();
    final daySeed = DateTime(base.year, base.month, base.day).millisecondsSinceEpoch;
    final start = daySeed % _memory.length;
    final review = <SparkNote>[];
    for (int i = 0; i < _memory.length && review.length < limit; i++) {
      review.add(_memory[(start + i) % _memory.length]);
    }
    return review;
  }

  Future<void> hardDeleteAll() async {
    await _ensureLoaded();
    _memory = <SparkNote>[];
    await _persist();
  }
}
