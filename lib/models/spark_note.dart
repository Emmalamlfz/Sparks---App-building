/// SparkNote 是一条灵感记录的数据模型。
/// 
/// 设计原因（审计/风险视角）：
/// 1) 将用户数据抽象为独立模型，后续要做“硬删除”时更容易统一处理。
/// 2) createdAt 明确记录写入时间，便于未来做时间线审计（谁在何时写入什么数据）。
class SparkNote {
  SparkNote({
    required this.id,
    required this.rawText,
    required this.tags,
    required this.createdAt,
  });

  final String id;
  final String rawText;
  final List<String> tags;
  final DateTime createdAt;
}
