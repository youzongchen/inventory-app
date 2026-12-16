import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/models.dart';
import 'package:inventory_app/state/inventory_state.dart';
import 'package:inventory_app/widgets/new_product_dialog.dart';
import 'package:provider/provider.dart';

void main() {
  Future<InventoryState> openDialog(WidgetTester tester, List<Product?> result) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final state = InventoryState();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async => result.add(await showNewProductDialog(context, '1234567890123')),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return state;
  }

  Future<void> pick(WidgetTester tester, String fieldLabel, String option) async {
    await tester.tap(find.widgetWithText(TextFormField, fieldLabel));
    await tester.pumpAndSettle();
    await tester.tap(find.text(option).last);
    await tester.pumpAndSettle();
  }

  testWidgets('品牌→系列→尺寸 選單自動組品名', (tester) async {
    final result = <Product?>[];
    final state = await openDialog(tester, result);

    await pick(tester, '品牌（可從選單選或直接輸入新的）', '好奇');
    await pick(tester, '系列（可從選單選或直接輸入）', '小森林黏貼');
    await pick(tester, '尺寸 *', 'S');

    final name = tester.widget<TextFormField>(find.widgetWithText(TextFormField, '品名 *'));
    expect(name.controller!.text, '好奇小森林黏貼S');

    await tester.tap(find.text('新增'));
    await tester.pumpAndSettle();
    expect(result.single!.name, '好奇小森林黏貼S');
    expect(result.single!.brand, '好奇');
    expect(result.single!.size, 'S');
    expect(result.single!.category, '尿布');
    expect(state.products.single.barcode, '1234567890123');
  });

  testWidgets('尿布沒填尺寸不能新增', (tester) async {
    final result = <Product?>[];
    await openDialog(tester, result);

    await tester.enterText(find.widgetWithText(TextFormField, '品名 *'), '測試尿布');
    await tester.tap(find.text('新增'));
    await tester.pumpAndSettle();
    expect(find.text('尿布的尺寸必填'), findsOneWidget);
    expect(result, isEmpty);
  });
}
