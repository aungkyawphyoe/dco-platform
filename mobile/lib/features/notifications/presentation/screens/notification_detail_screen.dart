import 'package:flutter/material.dart';

import '../../../../core/theme/dco_tokens.dart';
import '../../../../core/widgets/dco_card.dart';
import '../../../../generated/app_localizations.dart';

class NotificationDetailScreen extends StatelessWidget {
  const NotificationDetailScreen({
    super.key,
    required this.title,
    this.description,
    required this.fields,
  });

  final String title;
  final String? description;
  final List<(String, String)> fields;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final spacing = context.tokens.space;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(s.notificationsDetailTitle)),
      body: ListView(
        padding: EdgeInsets.all(spacing.s4),
        children: [
          DcoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.headlineSmall),
                if (description case final message?) ...[
                  SizedBox(height: spacing.s3),
                  Text(message, style: text.bodyLarge),
                ],
                for (final (label, value) in fields) ...[
                  SizedBox(height: spacing.s4),
                  Text(label, style: text.labelLarge),
                  SizedBox(height: spacing.s1),
                  Text(value, style: text.bodyLarge),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
