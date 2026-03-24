import 'package:flutter/material.dart';
import 'package:spark/models/spark_note.dart';
import 'package:spark/screens/settings_screen.dart';
import 'package:spark/services/local_spark_store.dart';

/// HomeScreen（Ignition Screen）：
/// - 打开 App 就能立即输入，满足 “Speed is King”。
/// - 页面只保留最关键元素：输入框 + 最近灵感流，避免干扰。
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _inputController = TextEditingController();
  final FocusNode _inputFocusNode = FocusNode();
  final LocalSparkStore _store = LocalSparkStore();

  List<SparkNote> _sparks = <SparkNote>[];
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadInitialSparks();

    // UX 关键点：
    // 使用 addPostFrameCallback，确保首帧绘制完成后再请求焦点，
    // 能稳定弹出键盘，减少“启动后还要手点一次输入框”的摩擦。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _inputFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    _inputFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadInitialSparks() async {
    final data = await _store.getAllSparks();
    if (!mounted) return;
    setState(() {
      _sparks = data;
    });
  }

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
    );

    // Local-First 核心：先本地写入，再更新 UI，确保感知速度极快。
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

  @override
  Widget build(BuildContext context) {
    const surface = Color(0xFFF7F8FC); // 极浅灰底，保持呼吸感
    const softDark = Color(0xFF1F2430); // 不是纯黑

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Text(
          'Spark',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: softDark,
          ),
        ),
        actions: <Widget>[
          IconButton(
            tooltip: 'Settings',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SettingsScreen(
                    store: _store,
                    onDeleted: () async {
                      final latest = await _store.getAllSparks();
                      if (!mounted) return;
                      setState(() {
                        _sparks = latest;
                      });
                    },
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
              Text(
                'Recent Sparks',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: softDark.withOpacity(0.85),
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: _sparks.isEmpty
                    ? Container(
                        decoration: BoxDecoration(
                          color: surface,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Center(
                          child: Text(
                            '你的第一条灵感，正在等你点燃。',
                            style: TextStyle(color: Color(0xFF596377)),
                          ),
                        ),
                      )
                    : ListView.separated(
                        itemCount: _sparks.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          return _SparkCard(note: _sparks[index]);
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
  const _SparkCard({required this.note});

  final SparkNote note;

  @override
  Widget build(BuildContext context) {
    const textColor = Color(0xFF1F2430);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FC),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            note.rawText,
            style: const TextStyle(
              color: textColor,
              fontSize: 15,
              height: 1.4,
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
    );
  }
}
