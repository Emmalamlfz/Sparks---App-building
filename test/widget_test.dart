import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spark/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('Capture 首页应展示核心输入区', (WidgetTester tester) async {
    // 测试目标：
    // 1) App 能正常启动；
    // 2) 首屏可见品牌标题与输入提示文案（核心捕捉路径）。
    await tester.pumpWidget(const SparkApp());

    expect(find.text('Capture'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.textContaining('Capture it now'), findsOneWidget);
  });
}
