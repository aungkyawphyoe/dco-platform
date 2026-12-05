import 'package:flutter/material.dart';

import '../theme/dco_theme.dart';
import '../theme/dco_tokens.dart';

enum DcoButtonVariant { primary, secondary, tertiary, destructive }

class DcoButton extends StatelessWidget {
  const DcoButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = DcoButtonVariant.primary,
    this.loading = false,
    this.expanded = true,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final DcoButtonVariant variant;
  final bool loading;
  final bool expanded;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final handler = loading ? null : onPressed;
    final child = loading
        ? Semantics(
            label: label,
            child: const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20),
                SizedBox(width: tokens.space.s2),
              ],
              Flexible(child: Text(label, textAlign: TextAlign.center)),
            ],
          );

    final button = switch (variant) {
      DcoButtonVariant.primary => FilledButton(
        onPressed: handler,
        child: child,
      ),
      DcoButtonVariant.secondary => OutlinedButton(
        onPressed: handler,
        child: child,
      ),
      DcoButtonVariant.tertiary => TextButton(onPressed: handler, child: child),
      DcoButtonVariant.destructive => OutlinedButton(
        style: buildDcoButtonStyle(tokens.button.destructive),
        onPressed: handler,
        child: child,
      ),
    };
    if (!expanded) return button;
    return SizedBox(width: double.infinity, child: button);
  }
}
