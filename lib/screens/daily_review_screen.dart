import 'package:flutter/material.dart';
import 'package:spark/models/spark_note.dart';
import 'package:spark/screens/spark_detail_screen.dart';
import 'package:spark/services/local_spark_store.dart';

/// DailyReviewScreen：展示今日推荐回顾的灵感条目。
class DailyReviewScreen extends StatefulWidget {
  const DailyReviewScreen({
    super.key,
    required this.store,
  });

  final LocalSparkStore store;

  @override
  State<DailyReviewScreen> createState() => _DailyReviewScreenState();
}

class _DailyReviewScreenState extends State<DailyReviewScreen> {
  bool _isLoading = true;
  List<SparkNote> _items = <SparkNote>[];

  @override
  void initState() {
    super.initState();
    _loadReview();
  }

  Future<void> _loadReview() async {
    final list = await widget.store.getDailyReview(limit: 3);
    if (!mounted) return;
    setState(() {
      _items = list;
      _isLoading = false;
    });
  }

  Future<void> _openDetail(SparkNote note) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SparkDetailScreen(
          store: widget.store,
          noteId: note.id,
        ),
      ),
    );
    await _loadReview();
  }

  @override
  Widget build(BuildContext context) {
    const softDark = Color(0xFF1F2430);
    final today = DateTime.now();
    final dateLabel =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '每日回顾',
          style: TextStyle(color: softDark, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F8FC),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        '今天（$dateLabel）推荐重看 ${_items.length} 条灵感',
                        style: const TextStyle(
                          color: softDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Expanded(
                      child: _items.isEmpty
                          ? const Center(child: Text('暂无可回顾内容，先去记录一条吧。'))
                          : ListView.separated(
                              itemCount: _items.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final note = _items[index];
                                return Material(
                                  color: const Color(0xFFF7F8FC),
                                  borderRadius: BorderRadius.circular(14),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(14),
                                    onTap: () => _openDetail(note),
                                    child: Padding(
                                      padding: const EdgeInsets.all(14),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(
                                            note.rawText,
                                            maxLines: 3,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: softDark,
                                              fontSize: 15,
                                              height: 1.4,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            _formatDate(note.createdAt),
                                            style: const TextStyle(
                                              color: Color(0xFF7C879C),
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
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
