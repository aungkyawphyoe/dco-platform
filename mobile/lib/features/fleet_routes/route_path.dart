import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../generated/app_localizations.dart';

typedef RoutePoint = ({double lat, double lng, String? stopId});

List<RoutePoint> plannedPoints(Map<String, dynamic> plan) => [
  for (final point in (plan['path'] as List? ?? const []).cast<Map>())
    (
      lat: (point['lat'] as num).toDouble(),
      lng: (point['lng'] as num).toDouble(),
      stopId: point['stop_id'] as String?,
    ),
];

// Match the portal's north-up projection, taking the short way across ±180°.
List<Offset> projectPath(List<RoutePoint> points, Size size) {
  final north = points.map((p) => p.lat).reduce(math.max);
  final south = points.map((p) => p.lat).reduce(math.min);
  final ratio = math.cos((north + south) * math.pi / 360);
  var longitude = points.first.lng;
  final xs = <double>[];
  for (final (index, point) in points.indexed) {
    if (index != 0) {
      longitude += (point.lng - points[index - 1].lng + 540) % 360 - 180;
    }
    xs.add(longitude * ratio);
  }
  final left = xs.reduce(math.min), right = xs.reduce(math.max);
  final scale = math.min(
    (size.width - 40) / (right - left),
    (size.height - 40) / (north - south),
  );
  final center = size.center(Offset.zero);
  return [
    for (final (index, point) in points.indexed)
      center +
          Offset(
                xs[index] - (left + right) / 2,
                (north + south) / 2 - point.lat,
              ) *
              scale,
  ];
}

class RoutePathPreview extends StatelessWidget {
  const RoutePathPreview({
    super.key,
    required this.points,
    required this.destination,
  });
  final List<RoutePoint> points;
  final String destination;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    if (points.length < 2) return Text(s.routesStopsOnly);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${s.routesDestination} · $destination',
          style: theme.textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        Semantics(
          label: s.routesPlannedPath,
          image: true,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: ColoredBox(
              color: theme.colorScheme.surfaceContainerHighest,
              child: SizedBox(
                width: double.infinity,
                height: 196,
                child: InteractiveViewer(
                  maxScale: 12,
                  child: CustomPaint(
                    painter: _PathPainter(points, theme.colorScheme),
                  ),
                ),
              ),
            ),
          ),
        ),
        Text(s.routesPlannedPath, style: theme.textTheme.bodySmall),
        TextButton.icon(
          icon: const Icon(Icons.format_list_numbered),
          label: Text(s.routesCoordinates),
          onPressed: () => showDialog<void>(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(s.routesCoordinates),
              content: SizedBox(
                width: double.maxFinite,
                height: 360,
                child: ListView.builder(
                  itemCount: points.length,
                  itemBuilder: (_, index) {
                    final p = points[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Text('${index + 1}'),
                      title: SelectableText('${p.lat}, ${p.lng}'),
                      trailing: p.stopId == null
                          ? null
                          : const Icon(Icons.place_outlined),
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    MaterialLocalizations.of(context).closeButtonLabel,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PathPainter extends CustomPainter {
  _PathPainter(this.points, this.colors);
  final List<RoutePoint> points;
  final ColorScheme colors;

  @override
  void paint(Canvas canvas, Size size) {
    final line = projectPath(points, size);
    final stroke = Paint()..color = colors.onSurface.withValues(alpha: 0.1);
    for (var i = 1; i < 4; i++) {
      final x = size.width * i / 4, y = size.height * i / 4;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), stroke);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), stroke);
    }
    canvas.drawPath(
      Path()..addPolygon(line, false),
      Paint()
        ..color = colors.onSurface
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 2.5,
    );
    canvas.drawCircle(line.first, 5, Paint()..color = colors.primary);
    var number = 0;
    for (final (i, point) in points.indexed) {
      if (point.stopId == null) continue;
      final last = i == points.length - 1;
      canvas.drawCircle(
        line[i],
        12,
        Paint()..color = last ? colors.tertiary : colors.primary,
      );
      final label = TextPainter(
        text: TextSpan(
          text: '${++number}',
          style: TextStyle(
            color: last ? colors.onTertiary : colors.onPrimary,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(canvas, line[i] - label.size.center(Offset.zero));
      label.dispose();
    }
  }

  @override
  bool shouldRepaint(_PathPainter oldDelegate) =>
      points != oldDelegate.points || colors != oldDelegate.colors;
}
