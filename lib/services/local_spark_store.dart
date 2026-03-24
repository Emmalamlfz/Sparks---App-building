import 'dart:async';

import 'package:spark/models/spark_note.dart';

/// LocalSparkStore 是“本地持久化层”的模拟实现。
///
/// 为什么先 mock：
/// - Demo 第一阶段优先验证“3 秒捕捉灵感”的核心体验。
/// - 用抽象的存储接口可以降低未来替换成本（例如切换到 sqflite / hive）。
///
/// IT Risk Note:
/// - 通过独立服务层隔离数据操作，未来做 GDPR 的“遗忘权（Hard Delete）”
///   可以在同一处集中处理，避免漏删。
class LocalSparkStore {
  final List<SparkNote> _memory = <SparkNote>[];

  /// 保存一条 spark（模拟本地数据库写入）。
  Future<void> saveSpark(SparkNote note) async {
    // 模拟极短耗时的本地 I/O；保持接口为异步，便于未来平滑替换成真实数据库。
    await Future<void>.delayed(const Duration(milliseconds: 30));
    _memory.insert(0, note); // newest first：直接插入头部
  }

  /// 读取所有 spark（newest first）。
  Future<List<SparkNote>> getAllSparks() async {
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return List<SparkNote>.unmodifiable(_memory);
  }

  /// GDPR 遗忘权：硬删除所有本地数据。
  Future<void> hardDeleteAll() async {
    await Future<void>.delayed(const Duration(milliseconds: 30));
    _memory.clear();
  }
}
