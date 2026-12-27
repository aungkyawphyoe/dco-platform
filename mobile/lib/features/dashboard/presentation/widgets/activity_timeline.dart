import 'package:dco_mobile/core/router/routes.dart';
import 'package:dco_mobile/core/theme/dco_layout.dart';
import 'package:dco_mobile/core/theme/dco_tokens.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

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
        final date = DateFormat('d MMM yyyy', s.localeName);
        if (!history) {
          final recent = items.take(10).toList();
          return Column(
            children: [
              for (var i = 0; i < recent.length; i++)
                _ActivityRow(
                  item: recent[i],
                  date: date.format(recent[i].date),
                  latest: i == 0,
                  first: i == 0,
                  last: i == recent.length - 1,
                ),
            ],
          );
        }
        final month = DateFormat.yMMMM(s.localeName);
        return ListView.builder(
          padding: const EdgeInsets.all(DcoLayout.screenPadding),
          itemCount: items.length,
          itemBuilder: (context, i) {
            final item = items[i];
            final first =
                i == 0 || !DateUtils.isSameMonth(item.date, items[i - 1].date);
            final last =
                i == items.length - 1 ||
                !DateUtils.isSameMonth(item.date, items[i + 1].date);
            final row = _ActivityRow(
              item: item,
              date: date.format(item.date),
              latest: i == 0,
              first: first,
              last: last,
            );
            if (!first) return row;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (i > 0) SizedBox(height: tokens.space.s5),
                Semantics(
                  header: true,
                  child: Text(
                    month.format(item.date),
                    style: style.titleMedium,
                  ),
                ),
                SizedBox(height: tokens.space.s2),
                row,
              ],
            );
          },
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

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.item,
    required this.date,
    required this.latest,
    required this.first,
    required this.last,
  });

  final Activity item;
  final String date;
  final bool latest;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final style = Theme.of(context).textTheme;
    final color = switch (item.role) {
      ActivityRole.service => t.chart.maintenance,
      ActivityRole.fuel => t.chart.fuel,
      ActivityRole.expense => t.chart.other,
    };
    final line = SizedBox(width: 1, child: ColoredBox(color: t.border.divider));
    return Semantics(
      button: true,
      child: InkWell(
        key: ValueKey(item.route),
        onTap: () => context.push(item.route),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 32,
              child: Column(
                children: [
                  Expanded(child: first ? const SizedBox.shrink() : line),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: null,
                    child: Icon(item.icon, size: 20, color: color),
                  ),
                  Expanded(child: last ? const SizedBox.shrink() : line),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 44),
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: t.space.s3),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: style.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: t.space.s1),
                              Text(
                                '$date  ·  ${item.category}',
                                style: style.bodySmall?.copyWith(
                                  color: t.text.caption,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: t.space.s2),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.sizeOf(context).width * 0.37,
                          ),
                          child: Text(
                            item.value,
                            textAlign: TextAlign.end,
                            style: GoogleFonts.ibmPlexMono(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: t.text.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!last) Divider(height: 1, color: t.border.divider),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
