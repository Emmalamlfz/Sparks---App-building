import 'package:flutter/material.dart';
import 'package:spark/models/spark_note.dart';
import 'package:spark/screens/daily_review_screen.dart';
import 'package:spark/screens/spark_detail_screen.dart';
import 'package:spark/screens/settings_screen.dart';
import 'package:spark/services/local_spark_store.dart';

/// HomeScreen:
/// - 负责 Capture MVP 的核心闭环：快速记录、搜索、收藏、进入详情。
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _inputController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _inputFocusNode = FocusNode();
  final LocalSparkStore _store = LocalSparkStore();

  List<SparkNote> _sparks = <SparkNote>[];
  bool _showFavoritesOnly = false;
  bool _isSaving = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadInitialSparks();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _inputFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    _searchController.dispose();
    _inputFocusNode.dispose();
    super.dispose();
  }

  Future<void> _refreshSparks() async {
    final data = await _store.getAllSparks();
    if (!mounted) return;
    setState(() {
      _sparks = data;
      _isLoading = false;
    });
  }

  Future<void> _loadInitialSparks() => _refreshSparks();

  Future<void> _saveSpark() async {
    final raw = _inputController.text.trim();
    if (raw.isEmpty || _isSaving) return;

    setState(() {
      _isSaving = true;
    });

    final tags = _extractTags(raw);
    final note = SparkNote(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      rawText: raw,
      tags: tags,
      createdAt: DateTime.now(),
      isFavorite: false,
    );

    await _store.saveSpark(note);
    final latest = await _store.getAllSparks();

    if (!mounted) return;
    setState(() {
      _sparks = latest;
      _isSaving = false;
      _inputController.clear();
    });

    // 连续记录体验：保存后自动回到输入状态，方便下一条灵感快速输入。
    _inputFocusNode.requestFocus();
  }

  List<String> _extractTags(String text) {
    // 简单规则：以 # 开头，去重。
    // 例："new idea #ux #risk #ux" -> [ux, risk]
    final words = text.split(RegExp(r'\s+'));
    final tags = <String>{};
    for (final word in words) {
      if (word.startsWith('#') && word.length > 1) {
        tags.add(word.substring(1).toLowerCase());
      }
    }
    return tags.toList(growable: false);
  }

  List<SparkNote> get _displayedSparks {
    final q = _searchController.text.trim().toLowerCase();
    final filtered = _sparks.where((note) {
      if (_showFavoritesOnly && !note.isFavorite) return false;
      if (q.isEmpty) return true;
      final textHit = note.rawText.toLowerCase().contains(q);
      final tagHit = note.tags.any((tag) => tag.toLowerCase().contains(q));
      return textHit || tagHit;
    });
    return filtered.toList(growable: false);
  }

  Future<void> _toggleFavorite(SparkNote note) async {
    await _store.toggleFavorite(note.id);
    await _refreshSparks();
  }

  Future<void> _openDetail(SparkNote note) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SparkDetailScreen(
          store: _store,
          noteId: note.id,
        ),
      ),
    );
    await _refreshSparks();
  }

  Future<void> _openDailyReview() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DailyReviewScreen(store: _store),
      ),
    );
    await _refreshSparks();
  }

  @override
  Widget build(BuildContext context) {
    const surface = Color(0xFFF7F8FC); // 极浅灰底，保持呼吸感
    const softDark = Color(0xFF1F2430); // 不是纯黑
    final displayedSparks = _displayedSparks;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Text(
          'Capture',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: softDark,
          ),
        ),
        actions: <Widget>[
          IconButton(
            tooltip: 'Daily Review',
            onPressed: _openDailyReview,
            icon: const Icon(Icons.auto_awesome_rounded, color: softDark),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SettingsScreen(
                    store: _store,
                    onDeleted: _refreshSparks,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.tune_rounded, color: softDark),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _InputCaptureCard(
                controller: _inputController,
                focusNode: _inputFocusNode,
                isSaving: _isSaving,
                onSave: _saveSpark,
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _searchController,
                onChanged: (_) {
                  setState(() {});
                },
                decoration: InputDecoration(
                  hintText: '搜索灵感内容或 #tag',
                  filled: true,
                  fillColor: surface,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  FilterChip(
                    selected: !_showFavoritesOnly,
                    label: const Text('全部'),
                    onSelected: (_) {
                      setState(() {
                        _showFavoritesOnly = false;
                      });
                    },
                  ),
                  const SizedBox(width: 10),
                  FilterChip(
                    selected: _showFavoritesOnly,
                    label: const Text('仅收藏'),
                    onSelected: (_) {
                      setState(() {
                        _showFavoritesOnly = true;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Recent Captures',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: softDark.withOpacity(0.85),
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : displayedSparks.isEmpty
                    ? Container(
                        decoration: BoxDecoration(
                          color: surface,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Center(
                          child: Text(
                            '还没有匹配灵感，试试记录一条新的。',
                            style: TextStyle(color: Color(0xFF596377)),
                          ),
                        ),
                      )
                    : ListView.separated(
                        itemCount: displayedSparks.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final note = displayedSparks[index];
                          return _SparkCard(
                            note: note,
                            onTap: () => _openDetail(note),
                            onToggleFavorite: () => _toggleFavorite(note),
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
}

/// 输入区域卡片：
/// - 以极简卡片承载输入框，用户视觉焦点明确。
/// - 保存按钮使用渐变强调，传递“可行动作”。
class _InputCaptureCard extends StatelessWidget {
  const _InputCaptureCard({
    required this.controller,
    required this.focusNode,
    required this.isSaving,
    required this.onSave,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isSaving;
  final Future<void> Function() onSave;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FC),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              autofocus: true, // 双保险：配合 requestFocus 提高兼容性
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => onSave(),
              minLines: 1,
              maxLines: 4,
              decoration: const InputDecoration(
                border: InputBorder.none,
                isCollapsed: true,
                hintText: 'Capture it now... 也可以加 #tag',
                hintStyle: TextStyle(
                  color: Color(0xFF7C879C),
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          _GradientSaveButton(
            isSaving: isSaving,
            onTap: onSave,
          ),
        ],
      ),
    );
  }
}

class _GradientSaveButton extends StatelessWidget {
  const _GradientSaveButton({
    required this.isSaving,
    required this.onTap,
  });

  final bool isSaving;
  final Future<void> Function() onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[
            Color(0xFF9B5DE5), // purple
            Color(0xFFF15BB5), // pink
            Color(0xFFFFA552), // orange
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x229B5DE5),
            blurRadius: 12,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: isSaving ? null : onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(
                      Icons.arrow_upward_rounded,
                      color: Colors.white,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SparkCard extends StatelessWidget {
  const _SparkCard({
    required this.note,
    required this.onTap,
    required this.onToggleFavorite,
  });

  final SparkNote note;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    const textColor = Color(0xFF1F2430);

    final preview = note.rawText.length > 120
        ? '${note.rawText.substring(0, 120)}...'
        : note.rawText;

    return Material(
      color: const Color(0xFFF7F8FC),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      preview,
                      style: const TextStyle(
                        color: textColor,
                        fontSize: 15,
                        height: 1.4,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: onToggleFavorite,
                    icon: Icon(
                      note.isFavorite
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: note.isFavorite
                          ? const Color(0xFFF4A300)
                          : const Color(0xFF7C879C),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                _formatDate(note.createdAt),
                style: const TextStyle(
                  color: Color(0xFF7C879C),
                  fontSize: 12,
                ),
              ),
              if (note.tags.isNotEmpty) ...<Widget>[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: note.tags
                      .map(
                        (tag) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            gradient: const LinearGradient(
                              colors: <Color>[
                                Color(0x229B5DE5),
                                Color(0x22F15BB5),
                              ],
                            ),
                          ),
                          child: Text(
                            '#$tag',
                            style: const TextStyle(
                              color: Color(0xFF5D4A88),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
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
