import 'package:flutter/material.dart';

/// 文字欄位 + 下拉建議選單：可以從選單點選，也可以直接打字輸入選單沒有的值。
/// 欄位點進去（還沒打字）時會列出全部建議；打字後依關鍵字過濾。
///
/// 用 RawAutocomplete 並傳入外部 controller，呼叫端直接讀 [controller].text 即可，
/// 不需要在 fieldViewBuilder 裡另外掛 listener 同步。
class SuggestField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final Iterable<String> Function() options;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final String? helperText;

  const SuggestField({
    super.key,
    required this.controller,
    required this.label,
    required this.options,
    this.onChanged,
    this.validator,
    this.helperText,
  });

  @override
  State<SuggestField> createState() => _SuggestFieldState();
}

class _SuggestFieldState extends State<SuggestField> {
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RawAutocomplete<String>(
      textEditingController: widget.controller,
      focusNode: _focusNode,
      optionsBuilder: (value) {
        final all = widget.options().toSet().toList();
        final q = value.text.trim().toLowerCase();
        if (q.isEmpty) return all;
        // 已經完全等於某個選項時仍列出全部，方便改選別的
        if (all.any((o) => o.toLowerCase() == q)) return all;
        return all.where((o) => o.toLowerCase().contains(q));
      },
      onSelected: (v) {
        widget.onChanged?.call(v);
        _focusNode.unfocus();
      },
      fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
        return TextFormField(
          controller: controller,
          focusNode: focusNode,
          decoration: InputDecoration(
            labelText: widget.label,
            helperText: widget.helperText,
            suffixIcon: const Icon(Icons.arrow_drop_down),
          ),
          validator: widget.validator,
          onChanged: widget.onChanged,
          onFieldSubmitted: (_) => onSubmitted(),
        );
      },
      optionsViewBuilder: (context, onSelected, options) {
        final list = options.toList();
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 4,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 260, maxWidth: 400),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: list.length,
                itemBuilder: (context, i) => InkWell(
                  onTap: () => onSelected(list[i]),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Text(list[i]),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
