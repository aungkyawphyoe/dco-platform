import 'package:dco_mobile/core/theme/dco_layout.dart';
import 'package:dco_mobile/core/theme/dco_tokens.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

typedef TimelineEntry = ({
  String title,
  String caption,
  String value,
  String route,
  IconData icon,
  Color color,
});

/// Displays newest-first records, connecting icons within each calendar month.
/// A preview is embedded in its parent's scroll view and connects across months.
class HistoryTimeline<T> extends StatelessWidget {
  const HistoryTimeline({
    super.key,
    required this.items,
    required this.dateOf,
    required this.entryOf,
    this.preview = false,
  });

  final List<T> items;
  final DateTime Function(T) dateOf;
  final TimelineEntry Function(T) entryOf;
  final bool preview;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!.localeName;
    final date = DateFormat('d MMM yyyy', locale);
    if (preview) {
      return Column(
        children: [
          for (var i = 0; i < items.length; i++)
            _ActivityRow(
              item: entryOf(items[i]),
              date: date.format(dateOf(items[i])),
              first: i == 0,
              last: i == items.length - 1,
            ),
        ],
      );
    }
    final tokens = context.tokens;
    final month = DateFormat.yMMMM(locale);
    return ListView.builder(
      padding: const EdgeInsets.all(DcoLayout.screenPadding),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final day = dateOf(items[i]);
        final first =
            i == 0 || !DateUtils.isSameMonth(day, dateOf(items[i - 1]));
        final last =
            i == items.length - 1 ||
            !DateUtils.isSameMonth(day, dateOf(items[i + 1]));
        final row = _ActivityRow(
          item: entryOf(items[i]),
          date: date.format(day),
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
                month.format(day),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            SizedBox(height: tokens.space.s2),
            row,
          ],
        );
      },
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.item,
    required this.date,
    required this.first,
    required this.last,
  });

  final TimelineEntry item;
  final String date;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final style = Theme.of(context).textTheme;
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
                  SizedBox(
                    width: 32,
                    height: 32,
                    child: Icon(item.icon, size: 20, color: item.color),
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
                                '$date  ·  ${item.caption}',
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
