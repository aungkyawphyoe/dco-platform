import 'package:flutter/material.dart';

import '../theme/dco_tokens.dart';

/// Shows the app-wide error dialog on the root navigator.
Future<void> showDcoErrorDialog(
  BuildContext context, {
  String title = 'Something went wrong',
  required String message,
  String actionLabel = 'OK',
  VoidCallback? onAction,
}) {
  return showDialog<void>(
    context: context,
    useRootNavigator: true,
    builder: (_) => DcoErrorDialog(
      title: title,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
    ),
  );
}

class DcoErrorDialog extends StatelessWidget {
  const DcoErrorDialog({
    super.key,
    this.title = 'Something went wrong',
    required this.message,
    this.actionLabel = 'OK',
    this.onAction,
  });

  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return AlertDialog(
      icon: Icon(Icons.error_outline, color: tokens.status.dangerFg, size: 32),
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            onAction?.call();
          },
          child: Text(actionLabel),
        ),
      ],
    );
  }
}
