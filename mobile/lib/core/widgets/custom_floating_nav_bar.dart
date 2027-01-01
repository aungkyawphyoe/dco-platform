import 'package:dco_mobile/core/onboarding/tour_targets.dart';
import 'package:dco_mobile/core/theme/dco_tokens.dart';
import 'package:flutter/material.dart';

class CustomFloatingNavBar extends StatefulWidget {
  const CustomFloatingNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.height = 64,
    this.bottomMargin = 4,
  });

  final List<CustomNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final double height;
  final double bottomMargin;

  @override
  State<CustomFloatingNavBar> createState() => _CustomFloatingNavBarState();
}

class _CustomFloatingNavBarState extends State<CustomFloatingNavBar> {
  static const _radius = 50.0;
  static const _outerPadding = EdgeInsets.symmetric(horizontal: 6, vertical: 6);

  @override
  Widget build(BuildContext context) {
    final selectedIndex = widget.currentIndex;
    final items = widget.items;
    final tokens = context.tokens;
    final barBackground = tokens.background.secondary;
    final inactiveIcon = tokens.icon.inactive;
    final inactiveLabel = tokens.text.secondary;
    final activeContent = tokens.text.accent;

    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = MediaQuery.sizeOf(context).width;
        final barWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : screenWidth;
        final itemWidth =
            (barWidth - _outerPadding.horizontal) / items.length;
        final widthScale = (itemWidth / 74).clamp(0.72, 1.1);
        final screenScale = (screenWidth / 390).clamp(0.9, 1.1);
        final fontSize = (11.0 * widthScale * screenScale).clamp(8.0, 12.0);

        return Padding(
          padding: EdgeInsets.only(bottom: widget.bottomMargin),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(_radius),
            clipBehavior: Clip.none,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: barBackground,
                borderRadius: BorderRadius.circular(_radius),
              ),
              child: Padding(
                padding: _outerPadding,
                child: SizedBox(
                  height: widget.height - 12,
                  child: Row(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      for (var i = 0; i < items.length; i++)
                        Expanded(
                          child: items[i].tourTarget != null
                              ? TourAnchor(
                                  target: items[i].tourTarget!,
                                  child: _NavItem(
                                    item: items[i],
                                    selected: selectedIndex == i,
                                    onTap: () => widget.onTap(i),
                                    barRadius: _radius,
                                    inactiveIcon: inactiveIcon,
                                    inactiveLabel: inactiveLabel,
                                    activeContent: activeContent,
                                    fontSize: fontSize,
                                  ),
                                )
                              : _NavItem(
                                  item: items[i],
                                  selected: selectedIndex == i,
                                  onTap: () => widget.onTap(i),
                                  barRadius: _radius,
                                  inactiveIcon: inactiveIcon,
                                  inactiveLabel: inactiveLabel,
                                  activeContent: activeContent,
                                  fontSize: fontSize,
                                ),
                        ),
                    ],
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

class CustomNavItem {
  const CustomNavItem({
    required this.label,
    required this.icon,
    this.activeIcon,
    this.tourTarget,
  });

  final String label;
  final IconData icon;
  final IconData? activeIcon;

  /// Optional onboarding tour anchor for this control.
  final TourTarget? tourTarget;
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.item,
    required this.selected,
    required this.onTap,
    required this.barRadius,
    required this.inactiveIcon,
    required this.inactiveLabel,
    required this.activeContent,
    required this.fontSize,
  });

  final CustomNavItem item;
  final bool selected;
  final VoidCallback onTap;
  final double barRadius;
  final Color inactiveIcon;
  final Color inactiveLabel;
  final Color activeContent;
  final double fontSize;

  static const _animDuration = Duration(milliseconds: 320);

  @override
  Widget build(BuildContext context) {
    final iconColor = selected ? activeContent : inactiveIcon;
    final labelColor = selected ? activeContent : inactiveLabel;
    final iconData = selected ? (item.activeIcon ?? item.icon) : item.icon;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(barRadius),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSwitcher(
              duration: _animDuration,
              transitionBuilder: (child, anim) =>
                  FadeTransition(opacity: anim, child: child),
              child: Icon(
                iconData,
                key: ValueKey(iconData),
                size: 24,
                color: iconColor,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: _animDuration,
              curve: Curves.easeOutCubic,
              style: TextStyle(
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                fontSize: fontSize,
                height: 1.15,
                color: labelColor,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  item.label,
                  maxLines: 1,
                  softWrap: false,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
