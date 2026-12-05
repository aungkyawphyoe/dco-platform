import 'package:dco_mobile/core/theme/dco_tokens.dart';
import 'package:flutter/material.dart';

class SettingsChoiceRow<T> extends StatelessWidget {
  const SettingsChoiceRow({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<({T value, String label})> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Row(
      children: [
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0) SizedBox(width: tokens.space.s3),
          Expanded(
            child: ChoiceChip(
              label: Text(options[i].label),
              selected: options[i].value == selected,
              onSelected: (_) => onSelected(options[i].value),
            ),
          ),
        ],
      ],
    );
  }
}
