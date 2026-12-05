import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:expense_planner_flutter/main.dart';
import 'package:expense_planner_flutter/providers/expense_provider.dart';

void main() {
  testWidgets('ExpensePlannerApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ExpenseProvider()),
        ],
        child: const ExpensePlannerApp(),
      ),
    );

    // Verify app renders with title and navigation
    expect(find.text('Trang chủ'), findsOneWidget);
    expect(find.text('Danh mục'), findsOneWidget);
  });
}
