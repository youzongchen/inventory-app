import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/data/product_catalog.dart';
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

  testWidgets('品牌→系列→款式→尺寸→片數 自動組品名', (tester) async {
    final result = <Product?>[];
    final state = await openDialog(tester, result);

    await pick(tester, '品牌（可從選單選或直接輸入新的）', '好奇');
    await pick(tester, '系列（可從選單選或直接輸入）', '小森林');
    await pick(tester, '款式（黏貼／褲型）', '黏貼');
    await pick(tester, '尺寸 *', 'S');
    await tester.enterText(find.widgetWithText(TextFormField, '片數 *（一包幾片）'), '52');
    await tester.pumpAndSettle();

    final name = tester.widget<TextFormField>(find.widgetWithText(TextFormField, '品名 *'));
    expect(name.controller!.text, '小森林黏貼S 52片');

    await tester.tap(find.text('新增'));
    await tester.pumpAndSettle();
    expect(result.single!.name, '小森林黏貼S 52片');
    expect(result.single!.brand, '好奇');
    expect(result.single!.size, 'S');
    expect(result.single!.pieces, 52);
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
    expect(find.text('尿布的片數必填'), findsOneWidget);
    expect(result, isEmpty);
  });

  test('品牌選單：資料庫已有的寫法優先，型錄同品牌不重複', () {
    // 試算表實際的品牌寫法（2026-12-17）
    const existing = [
      'Noopii美好', 'MamyPoko滿意寶寶', 'GOO.N大王', 'Mother-k', 'Aiwibi愛薇彼',
      'Pampers幫寶適', 'HUSSIGE好奇', 'Mirafeel', 'MOLTEX舒比', 'Nepia', 'UniDry優力寶',
      'Merries妙兒舒', 'Genki日本王子', 'Libero麗貝樂', '小淘氣', 'Mamaway媽媽餵', '麗貝樂',
    ];
    final opts = brandOptions(existing, includeDiaperCatalog: true);
    // 型錄裡跟既有品牌重複的一個都不能多出來
    for (final dup in ['幫寶適', '好奇', '滿意寶寶', '大王', 'KMOM', 'aiwibi', 'MOLTEX', 'Noopi',
        'UniDry', '妙兒舒', 'Libero', 'Mamaway', '小淘氣']) {
      expect(opts.where((b) => b == dup).length, existing.where((b) => b == dup).length, reason: dup);
    }
    expect(opts.take(existing.length), existing);
    expect(opts, contains('Moony')); // 資料庫沒有的品牌照樣補上
    expect(findDiaperBrand('GOO.N大王')!.series, contains('柔觸肌'));
    expect(findDiaperBrand('HUSSIGE好奇')!.series, contains('小森林'));
    expect(findDiaperBrand('MamyPoko滿意寶寶')!.series, contains('極上呵護'));
    expect(findDiaperBrand('Merries妙兒舒')!.series, contains('極透舒膚'));
  });
}
