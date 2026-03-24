import 'package:flutter/material.dart';
import 'package:spark/services/local_spark_store.dart';

/// SettingsScreen:
/// - 当前只放一项核心控制：“Hard Delete All Data”。
/// - 这是 GDPR by Design 的最小可演示入口。
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.store,
    required this.onDeleted,
  });

  final LocalSparkStore store;
  final Future<void> Function() onDeleted;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isDeleting = false;

  Future<void> _confirmAndDeleteAll() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hard Delete'),
          content: const Text(
            '此操作会永久删除所有本地灵感数据，且无法恢复。是否继续？',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('确认删除'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true || !mounted) return;

    setState(() {
      _isDeleting = true;
    });

    // IT Risk Note:
    // 这里调用的是“硬删除”接口（clear 内存 / 后续可替换为数据库彻底删除），
    // 用于满足 GDPR “被遗忘权”的核心原则：不只是隐藏，而是彻底移除。
    await widget.store.hardDeleteAll();
    await widget.onDeleted();

    if (!mounted) return;
    setState(() {
      _isDeleting = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All local data has been hard deleted.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    const softDark = Color(0xFF1F2430);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(color: softDark, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F8FC),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Privacy Controls',
                  style: TextStyle(
                    color: softDark,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'GDPR by Design: 你可以在这里一键彻底删除本地数据。',
                  style: TextStyle(color: Color(0xFF596377)),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFEF476F),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _isDeleting ? null : _confirmAndDeleteAll,
                  icon: _isDeleting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Icon(Icons.delete_forever_rounded),
                  label: const Text('Hard Delete All Data'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
