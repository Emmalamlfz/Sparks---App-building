import 'package:flutter/material.dart';
import 'package:spark/models/spark_note.dart';
import 'package:spark/services/local_spark_store.dart';

/// SparkDetailScreen：查看、编辑、收藏、删除单条灵感。
class SparkDetailScreen extends StatefulWidget {
  const SparkDetailScreen({
    super.key,
    required this.store,
    required this.noteId,
  });

  final LocalSparkStore store;
  final String noteId;

  @override
  State<SparkDetailScreen> createState() => _SparkDetailScreenState();
}

class _SparkDetailScreenState extends State<SparkDetailScreen> {
  SparkNote? _note;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNote();
  }

  Future<void> _loadNote() async {
    final note = await widget.store.getSparkById(widget.noteId);
    if (!mounted) return;
    setState(() {
      _note = note;
      _isLoading = false;
    });
  }

  Future<void> _toggleFavorite() async {
    final note = _note;
    if (note == null) return;
    await widget.store.toggleFavorite(note.id);
    await _loadNote();
  }

  List<String> _extractTags(String text) {
    final words = text.split(RegExp(r'\s+'));
    final tags = <String>{};
    for (final word in words) {
      if (word.startsWith('#') && word.length > 1) {
        tags.add(word.substring(1).toLowerCase());
      }
    }
    return tags.toList(growable: false);
  }

  Future<void> _editNote() async {
    final note = _note;
    if (note == null) return;

    final controller = TextEditingController(text: note.rawText);
    final updatedText = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Text(
                '编辑灵感',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                minLines: 3,
                maxLines: 6,
                decoration: const InputDecoration(
                  hintText: '修改内容，也可以继续用 #tag',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(
                  controller.text.trim(),
                ),
                child: const Text('保存修改'),
              ),
            ],
          ),
        );
      },
    );

    if (updatedText == null || updatedText.isEmpty) return;
    await widget.store.updateSpark(
      note.copyWith(
        rawText: updatedText,
        tags: _extractTags(updatedText),
      ),
    );
    await _loadNote();
  }

  Future<void> _deleteNote() async {
    final note = _note;
    if (note == null) return;
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('删除这条灵感？'),
          content: const Text('删除后不可恢复。'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFEF476F),
              ),
              child: const Text('删除'),
            ),
          ],
        );
      },
    );
    if (shouldDelete != true) return;
    await widget.store.deleteSpark(note.id);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    const softDark = Color(0xFF1F2430);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '灵感详情',
          style: TextStyle(color: softDark, fontWeight: FontWeight.w700),
        ),
        actions: <Widget>[
          IconButton(
            onPressed: _editNote,
            icon: const Icon(Icons.edit_rounded),
            tooltip: '编辑',
          ),
          IconButton(
            onPressed: _deleteNote,
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: '删除',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _note == null
          ? const Center(child: Text('这条灵感不存在或已删除'))
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F8FC),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            _note!.rawText,
                            style: const TextStyle(
                              color: softDark,
                              fontSize: 16,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _formatDate(_note!.createdAt),
                            style: const TextStyle(
                              color: Color(0xFF7C879C),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_note!.tags.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _note!.tags
                            .map(
                              (tag) => Chip(
                                label: Text('#$tag'),
                                backgroundColor: const Color(0x229B5DE5),
                                side: BorderSide.none,
                              ),
                            )
                            .toList(growable: false),
                      ),
                    ],
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: _toggleFavorite,
                      icon: Icon(
                        _note!.isFavorite
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                      ),
                      label: Text(_note!.isFavorite ? '取消收藏' : '加入收藏'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  String _formatDate(DateTime date) {
    final yyyy = date.year.toString().padLeft(4, '0');
    final mm = date.month.toString().padLeft(2, '0');
    final dd = date.day.toString().padLeft(2, '0');
    final hh = date.hour.toString().padLeft(2, '0');
    final min = date.minute.toString().padLeft(2, '0');
    return '$yyyy-$mm-$dd $hh:$min';
  }
}
