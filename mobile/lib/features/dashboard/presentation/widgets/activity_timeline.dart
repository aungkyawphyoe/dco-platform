import 'package:dco_mobile/core/router/routes.dart';
import 'package:dco_mobile/core/theme/dco_layout.dart';
import 'package:dco_mobile/core/theme/dco_tokens.dart';
import 'package:dco_mobile/core/widgets/history_timeline.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'activity_provider.dart';

class ActivityTimeline extends ConsumerWidget {
  const ActivityTimeline({super.key, this.history = false});

  final bool history;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context)!;
    final state = ref.watch(activityProvider(s));
    final style = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final content = state.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              history
                  ? s.activityHistoryLoadError
                  : s.dashboardActivityLoadError,
            ),
            TextButton(
              onPressed: () => retryActivity(ref),
              child: Text(s.retry),
            ),
          ],
        ),
      ),
      data: (items) {
        if (items.isEmpty) {
          return Padding(
            padding: EdgeInsets.symmetric(
              vertical: tokens.space.s2,
              horizontal: history ? DcoLayout.screenPadding : 0,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.dashboardNoActivityYet, style: style.titleMedium),
                SizedBox(height: tokens.space.s2),
                Text(
                  s.dashboardActivityEmptyBody,
                  style: style.bodyMedium?.copyWith(color: tokens.text.caption),
                ),
              ],
            ),
          );
        }
        return HistoryTimeline<Activity>(
          items: history ? items : items.take(10).toList(),
          preview: !history,
          dateOf: (item) => item.date,
          entryOf: (item) => (
            title: item.title,
            caption: item.category,
            value: item.value,
            route: item.route,
            icon: item.icon,
            color: switch (item.role) {
              ActivityRole.service => tokens.chart.maintenance,
              ActivityRole.fuel => tokens.chart.fuel,
              ActivityRole.expense => tokens.chart.other,
            },
          ),
        );
      },
    );
    if (history) return content;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(s.dashboardRecentActivity, style: style.titleLarge),
            ),
            if (state.valueOrNull?.isNotEmpty ?? false)
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * 0.42,
                ),
                child: TextButton.icon(
                  onPressed: () => context.push(AppRoutes.activityHistory),
                  style: TextButton.styleFrom(
                    foregroundColor: tokens.text.link,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(48, 48),
                  ),
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.chevron_right, size: 18),
                  label: Text(s.dashboardSeeMore),
                ),
              ),
          ],
        ),
        SizedBox(height: tokens.space.s2),
        content,
      ],
    );
  }
}
