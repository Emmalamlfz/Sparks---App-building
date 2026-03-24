import 'package:flutter/material.dart';
import 'package:spark/screens/home_screen.dart';

/// 应用入口：
/// - 这里只负责启动 MaterialApp，不放业务逻辑。
/// - 风险控制视角：入口尽量简单，便于后续审计和排错。
void main() {
  runApp(const SparkApp());
}

/// Capture 根组件：
/// - 统一定义主题，确保视觉一致性。
/// - 采用柔和文字颜色，避免纯黑造成“压迫感”。
class SparkApp extends StatelessWidget {
  const SparkApp({super.key});

  @override
  Widget build(BuildContext context) {
    const softDark = Color(0xFF1F2430); // 不是纯黑，符合设计要求

    return MaterialApp(
      title: 'Capture',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF9B5DE5),
          brightness: Brightness.light,
        ),
        textTheme: Theme.of(context).textTheme.apply(
              bodyColor: softDark,
              displayColor: softDark,
            ),
      ),
      home: const HomeScreen(),
    );
  }
}
