import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../data/product_catalog.dart';
import '../models.dart';
import '../state/inventory_state.dart';
import 'suggest_field.dart';

/// Shown when a scanned barcode has no match in 資料庫.
/// Returns the newly created Product, or null if cancelled.
Future<Product?> showNewProductDialog(BuildContext context, String barcode) {
  return showDialog<Product>(
    context: context,
    barrierDismissible: false,
    builder: (_) => NewProductDialog(barcode: barcode),
  );
}

class NewProductDialog extends StatefulWidget {
  final String barcode;
  const NewProductDialog({super.key, required this.barcode});

  @override
  State<NewProductDialog> createState() => _NewProductDialogState();
}

class _NewProductDialogState extends State<NewProductDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController(text: kCategories.first);
  final _brandCtrl = TextEditingController();
  final _seriesCtrl = TextEditingController();
  final _styleCtrl = TextEditingController();
  final _sizeCtrl = TextEditingController();
  final _piecesCtrl = TextEditingController();
  final _costCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _marginCtrl = TextEditingController();
  final _boxQtyCtrl = TextEditingController();
  String _unitType = '散裝';
  String? _linkedBarcode;
  bool _useMarginCalc = false;
  // 使用者自己改過品名後，就不再用 品牌+系列+款式+尺寸+片數 自動覆蓋
  bool _nameTouched = false;

  @override
  void initState() {
    super.initState();
    _costCtrl.addListener(_recomputeAutoPrice);
    _marginCtrl.addListener(_recomputeAutoPrice);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _categoryCtrl.dispose();
    _brandCtrl.dispose();
    _seriesCtrl.dispose();
    _styleCtrl.dispose();
    _sizeCtrl.dispose();
    _piecesCtrl.dispose();
    _costCtrl.dispose();
    _priceCtrl.dispose();
    _marginCtrl.dispose();
    _boxQtyCtrl.dispose();
    super.dispose();
  }

  void _composeName() {
    if (_nameTouched) return;
    final pieces = _piecesCtrl.text.trim();
    _nameCtrl.text = [
      _brandCtrl.text.trim(),
      _seriesCtrl.text.trim(),
      _styleCtrl.text.trim(),
      _sizeCtrl.text.trim(),
      if (pieces.isNotEmpty) ' $pieces片',
    ].join();
  }

  void _recomputeAutoPrice() {
    if (!_useMarginCalc) return;
    final cost = double.tryParse(_costCtrl.text);
    final margin = double.tryParse(_marginCtrl.text);
    if (cost == null || margin == null) return;
    _priceCtrl.text = (cost * (1 + margin / 100)).toStringAsFixed(0);
  }

  bool get _isDiaper => _categoryCtrl.text.trim() == '尿布';
  bool get _sizeRequired => isSizeRequired(_categoryCtrl.text);

  @override
  Widget build(BuildContext context) {
    final state = context.watch<InventoryState>();
    final looseProducts = state.products
        .where((p) => p.unitType == '散裝')
        .toList();

    return AlertDialog(
      scrollable:
          true, // keeps the form reachable when the on-screen keyboard covers half the dialog
      title: const Text('新條碼，資料庫無此項目'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '條碼：${widget.barcode}',
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 12),
              SuggestField(
                controller: _categoryCtrl,
                label: '類別 *（可從選單選或直接輸入新的）',
                options: () => [...kCategories, ...state.categories],
                onChanged: (_) => setState(() {}),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? '請選擇類別' : null,
              ),
              const SizedBox(height: 12),
              SuggestField(
                controller: _brandCtrl,
                label: '品牌（可從選單選或直接輸入新的）',
                // 資料庫已有的品牌名稱優先；型錄裡同一個品牌（含別名）就不再重複列出
                options: () => brandOptions(state.brands, includeDiaperCatalog: _isDiaper),
                onChanged: (_) => setState(_composeName),
              ),
              const SizedBox(height: 12),
              SuggestField(
                controller: _seriesCtrl,
                label: '系列（可從選單選或直接輸入）',
                helperText: _isDiaper && findDiaperBrand(_brandCtrl.text) == null
                    ? '先選品牌，這裡就會列出該品牌的系列'
                    : null,
                options: () => findDiaperBrand(_brandCtrl.text)?.series ?? const <String>[],
                onChanged: (_) => setState(_composeName),
              ),
              if (_isDiaper) ...[
                const SizedBox(height: 12),
                SuggestField(
                  controller: _styleCtrl,
                  label: '款式（黏貼／褲型）',
                  options: () => styleOptionsFor(_brandCtrl.text),
                  onChanged: (_) => setState(_composeName),
                ),
              ],
              const SizedBox(height: 12),
              SuggestField(
                controller: _sizeCtrl,
                label: _sizeRequired ? '尺寸 *' : '尺寸（選填）',
                options: () => sizeOptionsFor(_categoryCtrl.text),
                onChanged: (_) => setState(_composeName),
                validator: (v) => _sizeRequired && (v == null || v.trim().isEmpty)
                    ? '${_categoryCtrl.text.trim()}的尺寸必填'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _piecesCtrl,
                decoration: InputDecoration(
                  labelText: _isDiaper ? '片數 *（一包幾片）' : '片數（選填）',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (_) => setState(_composeName),
                validator: (v) => _isDiaper && (int.tryParse(v?.trim() ?? '') ?? 0) <= 0
                    ? '尿布的片數必填'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: '品名 *',
                  helperText: '自動帶入「品牌＋系列＋款式＋尺寸＋片數」，也可以自己改',
                ),
                onChanged: (v) => _nameTouched = v.trim().isNotEmpty,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? '請輸入品名' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('是否整箱：'),
                  const SizedBox(width: 12),
                  ChoiceChip(
                    label: const Text('散裝'),
                    selected: _unitType == '散裝',
                    onSelected: (_) => setState(() => _unitType = '散裝'),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('整箱'),
                    selected: _unitType == '整箱',
                    onSelected: (_) => setState(() => _unitType = '整箱'),
                  ),
                ],
              ),
              if (_unitType == '整箱') ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _linkedBarcode,
                  decoration: const InputDecoration(
                    labelText: '對應的散裝品項（若尚未建立可留空）',
                  ),
                  items: looseProducts
                      .map(
                        (p) => DropdownMenuItem(
                          value: p.barcode,
                          child: Text('${p.name}（${p.barcode}）'),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _linkedBarcode = v),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _boxQtyCtrl,
                  decoration: const InputDecoration(labelText: '一箱等於幾包散裝'),
                  keyboardType: TextInputType.number,
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _costCtrl,
                decoration: const InputDecoration(labelText: '成本（選填）'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Checkbox(
                    value: _useMarginCalc,
                    onChanged: (v) => setState(() {
                      _useMarginCalc = v ?? false;
                      _recomputeAutoPrice();
                    }),
                  ),
                  const Expanded(child: Text('用利潤 % 自動換算訂價（勾選後輸入利潤%，訂價會即時算出）')),
                ],
              ),
              if (_useMarginCalc) ...[
                TextFormField(
                  controller: _marginCtrl,
                  decoration: const InputDecoration(labelText: '想賺的利潤 %'),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: _priceCtrl,
                enabled: !_useMarginCalc,
                decoration: InputDecoration(
                  labelText: '訂價（選填）',
                  helperText: _useMarginCalc ? '由成本 × (1+利潤%) 自動算出' : null,
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () async {
            if (!_formKey.currentState!.validate()) return;
            final product = Product(
              barcode: widget.barcode,
              name: _nameCtrl.text.trim(),
              category: _categoryCtrl.text.trim().isEmpty ? '待分類' : _categoryCtrl.text.trim(),
              brand: _brandCtrl.text.trim(),
              size: _sizeCtrl.text.trim().isEmpty ? null : _sizeCtrl.text.trim(),
              pieces: int.tryParse(_piecesCtrl.text.trim()),
              unitType: _unitType,
              boxQty: _unitType == '整箱' ? int.tryParse(_boxQtyCtrl.text) : null,
              linkedLooseBarcode: _unitType == '整箱' ? _linkedBarcode : null,
              cost: double.tryParse(_costCtrl.text),
              price: double.tryParse(_priceCtrl.text),
            );
            try {
              await context.read<InventoryState>().addOrUpdateProduct(product);
              if (context.mounted) Navigator.pop(context, product);
            } catch (e) {
              // Keep the dialog open on failure (e.g. Sheets connection
              // broken) instead of looking stuck with no feedback at all.
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('存檔失敗：$e')),
                );
              }
            }
          },
          child: const Text('新增'),
        ),
      ],
    );
  }
}
