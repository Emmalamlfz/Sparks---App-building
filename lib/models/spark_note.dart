/// SparkNote 代表一条生活灵感。
///
/// MVP 采用 Local-First 设计：
/// - 所有字段都可序列化到 JSON，便于本地持久化。
/// - 通过 isFavorite 支持“二次回顾”场景。
class SparkNote {
  SparkNote({
    required this.id,
    required this.rawText,
    required this.tags,
    required this.createdAt,
    required this.isFavorite,
  });

  final String id;
  final String rawText;
  final List<String> tags;
  final DateTime createdAt;
  final bool isFavorite;

  SparkNote copyWith({
    String? id,
    String? rawText,
    List<String>? tags,
    DateTime? createdAt,
    bool? isFavorite,
  }) {
    return SparkNote(
      id: id ?? this.id,
      rawText: rawText ?? this.rawText,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'rawText': rawText,
      'tags': tags,
      'createdAt': createdAt.toIso8601String(),
      'isFavorite': isFavorite,
    };
  }

  factory SparkNote.fromJson(Map<String, dynamic> json) {
    final tagsRaw = json['tags'];
    final tags = tagsRaw is List
        ? tagsRaw.map((item) => item.toString()).toList(growable: false)
        : <String>[];

    return SparkNote(
      id: json['id'].toString(),
      rawText: json['rawText']?.toString() ?? '',
      tags: tags,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      isFavorite: json['isFavorite'] == true,
    );
  }
}
