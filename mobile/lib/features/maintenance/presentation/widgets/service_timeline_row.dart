import 'package:dco_mobile/core/theme/dco_tokens.dart';
import 'package:dco_mobile/core/units/mileage_format.dart';
import 'package:dco_mobile/core/units/mileage_unit.dart';
import 'package:dco_mobile/features/maintenance/domain/due_calculator.dart';
import 'package:dco_mobile/features/maintenance/domain/entities/plan_item.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ServiceTimelineRow extends StatelessWidget {
  const ServiceTimelineRow({
    super.key,
    required this.item,
    required this.now,
    required this.mileage,
    required this.unit,
    required this.urgency,
    required this.first,
    required this.last,
    this.onTap,
  });

  final PlanItem item;
  final DateTime now;
  final double mileage;
  final MileageUnit unit;
  final PlanUrgency urgency;
  final bool first;
  final bool last;
  final VoidCallback? onTap;

  // Compare calendar dates independently of daylight saving transitions.
  DateTime _day(DateTime date) => DateTime.utc(date.year, date.month, date.day);

  ({String relative, String? target, PlanUrgency tone}) _deadline(
    AppLocalizations s,
  ) {
    if (item.initialServiceRequired) {
      return (
        relative: s.planItemInitialServiceRequired,
        target: null,
        tone: PlanUrgency.scheduled,
      );
    }
    final date = item.nextDueOn;
    final distance = item.nextDueMileage;
    final days = date == null ? null : _day(date).difference(_day(now)).inDays;
    final remaining = distance == null
        ? null
        : unit.toDisplay(distance).round() - unit.toDisplay(mileage).round();
    String either(String? km, String? day) => km == null
        ? day!
        : day == null
        ? km
        : s.serviceEither(day, km);
    final target = either(
      distance == null ? null : MileageFormat.labeled(distance, unit),
      date == null ? null : DateFormat('d MMM y', s.localeName).format(date),
    );
    final km = remaining == null
        ? null
        : '${NumberFormat('#,##0').format(remaining.abs())} ${unit.label}';
    if (days != null && days < 0) {
      return (
        relative: s.overdueBy(-days),
        target: target,
        tone: PlanUrgency.overdue,
      );
    }
    if (remaining != null && remaining < 0) {
      return (
        relative: s.serviceLateDistance(km!),
        target: target,
        tone: PlanUrgency.overdue,
      );
    }
    if (days == 0 || remaining == 0) {
      return (
        relative: days == 0 ? s.servicePlanToday : s.servicePlanNow,
        target: target,
        tone: PlanUrgency.dueSoon,
      );
    }
    final amount = either(km, days == null ? null : s.servicePlanDays(days));
    return (
      relative: urgency == PlanUrgency.dueSoon
          ? s.dueIn(amount)
          : s.serviceRemaining(amount),
      target: target,
      tone: urgency,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final s = AppLocalizations.of(context)!;
    final style = Theme.of(context).textTheme;
    final due = _deadline(s);
    final (label, icon, color, bg) = switch (due.tone) {
      PlanUrgency.overdue => (
        s.overdue,
        Icons.priority_high,
        t.feedback.overdue,
        t.status.dangerBg,
      ),
      PlanUrgency.dueSoon => (
        s.dueSoon,
        Icons.schedule,
        t.feedback.dueSoon,
        t.status.warningBg,
      ),
      _ => (
        s.maintenanceScheduled,
        Icons.info_outline,
        t.status.infoFg,
        t.status.infoBg,
      ),
    };
    final connector = SizedBox(
      width: 1,
      child: ColoredBox(color: t.border.divider),
    );
    return InkWell(
      onTap: onTap,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 44,
            child: Column(
              children: [
                SizedBox(height: 12, child: first ? null : connector),
                const SizedBox(height: 4),
                CircleAvatar(
                  radius: 22,
                  backgroundColor: bg,
                  child: Icon(icon, color: color),
                ),
                if (!last) ...[
                  const SizedBox(height: 4),
                  Expanded(child: connector),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 56, top: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: style.labelMedium?.copyWith(color: color)),
                SizedBox(height: t.space.s1),
                Row(
                  children: [
                    Expanded(child: Text(item.name, style: style.titleMedium)),
                    if (onTap != null)
                      Icon(
                        Icons.chevron_right,
                        color: t.text.caption,
                        size: 18,
                      ),
                  ],
                ),
                SizedBox(height: t.space.s1),
                Text(
                  due.relative,
                  style: style.titleMedium?.copyWith(color: color),
                ),
                if (due.target != null) ...[
                  SizedBox(height: t.space.s1),
                  Text(
                    due.target!,
                    style: style.bodySmall?.copyWith(color: t.text.caption),
                  ),
                ],
                if (item.notes?.trim().isNotEmpty ?? false) ...[
                  SizedBox(height: t.space.s1),
                  Text(
                    item.notes!,
                    style: style.bodySmall?.copyWith(color: t.text.caption),
                  ),
                ],
                const SizedBox(height: 16),
                if (!last) Divider(height: 1, color: t.border.divider),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
