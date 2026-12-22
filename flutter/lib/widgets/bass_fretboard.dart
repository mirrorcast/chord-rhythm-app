import 'package:material_ui/material_ui.dart';

import '../models/bass_fingering.dart';

/// 지판 위에 표시할 점 하나.
class FretMarker {
  const FretMarker({
    required this.string,
    required this.fret,
    required this.color,
    this.label,
  });
  final int string;
  final int fret;
  final Color color;
  final String? label;
}

/// 4현 베이스 지판. 위쪽이 G줄(높은 줄), 아래쪽이 E줄 — 탭 악보와 같은 방향.
class BassFretboard extends StatelessWidget {
  const BassFretboard({
    super.key,
    this.fretCount = 15,
    this.markers = const [],
    this.stringNames = standardBassStringNames,
    this.onTap,
  });

  final int fretCount;
  final List<FretMarker> markers;
  final List<String> stringNames;

  /// (줄, 프렛) 터치 콜백
  final void Function(int string, int fret)? onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final geo = _FretGeometry(
          Size(c.maxWidth, c.maxHeight),
          fretCount,
          stringNames.length,
        );
        return GestureDetector(
          onTapDown: (d) {
            final hit = geo.hitTest(d.localPosition);
            if (hit != null) onTap?.call(hit.$1, hit.$2);
          },
          child: CustomPaint(
            size: Size.infinite,
            painter: _FretboardPainter(geo, markers, stringNames),
          ),
        );
      },
    );
  }
}

class _FretGeometry {
  _FretGeometry(this.size, this.fretCount, this.stringCount);

  final Size size;
  final int fretCount;
  final int stringCount;

  static const double labelWidth = 22;
  static const double openWidth = 26;
  static const double topPad = 14;
  static const double bottomPad = 22;

  double get nutX => labelWidth + openWidth;
  double get fretWidth => (size.width - nutX - 4) / fretCount;
  double get stringGap =>
      (size.height - topPad - bottomPad) / (stringCount - 1);

  /// 0 = 가장 낮은 줄 → 맨 아래
  double stringY(int s) => topPad + (stringCount - 1 - s) * stringGap;
  double fretLineX(int f) => nutX + f * fretWidth;

  /// 프렛 칸의 가운데 (0 = 개방현 자리)
  double fretCenterX(int f) =>
      f == 0 ? labelWidth + openWidth / 2 : nutX + (f - 0.5) * fretWidth;

  (int, int)? hitTest(Offset p) {
    final s = ((stringCount - 1) - ((p.dy - topPad) / stringGap).round());
    if (s < 0 || s >= stringCount) return null;
    if (p.dx < labelWidth) return null;
    if (p.dx < nutX) return (s, 0);
    final f = ((p.dx - nutX) / fretWidth).floor() + 1;
    if (f > fretCount) return null;
    return (s, f);
  }
}

class _FretboardPainter extends CustomPainter {
  _FretboardPainter(this.geo, this.markers, this.stringNames);

  final _FretGeometry geo;
  final List<FretMarker> markers;
  final List<String> stringNames;

  static const _inlays = {3, 5, 7, 9, 15, 17};

  @override
  void paint(Canvas canvas, Size size) {
    final top = geo.stringY(geo.stringCount - 1);
    final bottom = geo.stringY(0);
    canvas.drawRect(
      Rect.fromLTRB(
        geo.nutX,
        top - 8,
        geo.fretLineX(geo.fretCount),
        bottom + 8,
      ),
      Paint()..color = const Color(0xFF5D4037),
    );

    // 인레이
    final inlay = Paint()..color = Colors.white24;
    final midY = (top + bottom) / 2;
    for (var f = 1; f <= geo.fretCount; f++) {
      final x = geo.fretCenterX(f);
      if (_inlays.contains(f)) canvas.drawCircle(Offset(x, midY), 5, inlay);
      if (f == 12) {
        canvas.drawCircle(Offset(x, midY - geo.stringGap), 5, inlay);
        canvas.drawCircle(Offset(x, midY + geo.stringGap), 5, inlay);
      }
    }

    // 프렛 선
    for (var f = 0; f <= geo.fretCount; f++) {
      final x = geo.fretLineX(f);
      canvas.drawLine(
        Offset(x, top - 8),
        Offset(x, bottom + 8),
        Paint()
          ..color = f == 0 ? Colors.white : Colors.grey.shade400
          ..strokeWidth = f == 0 ? 4 : 1.5,
      );
      if (f > 0 && (f % 2 == 1 || f == 12)) {
        _text(
          canvas,
          '$f',
          Offset(geo.fretCenterX(f), bottom + 16),
          10,
          Colors.black54,
        );
      }
    }

    // 줄
    for (var s = 0; s < geo.stringCount; s++) {
      final y = geo.stringY(s);
      canvas.drawLine(
        Offset(_FretGeometry.labelWidth, y),
        Offset(geo.fretLineX(geo.fretCount), y),
        Paint()
          ..color = Colors.grey.shade300
          ..strokeWidth = 1.2 + (geo.stringCount - 1 - s) * 0.6,
      );
      _text(
        canvas,
        stringNames[s],
        Offset(_FretGeometry.labelWidth / 2, y),
        12,
        Colors.black87,
        bold: true,
      );
    }

    // 표시 점
    final r = (geo.stringGap * 0.38).clamp(6.0, geo.fretWidth * 0.42);
    for (final m in markers) {
      final c = Offset(geo.fretCenterX(m.fret), geo.stringY(m.string));
      if (m.fret == 0) {
        canvas.drawCircle(
          c,
          r,
          Paint()
            ..color = m.color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );
        if (m.label != null) _text(canvas, m.label!, c, r, m.color, bold: true);
      } else {
        canvas.drawCircle(c, r, Paint()..color = m.color);
        if (m.label != null) {
          _text(canvas, m.label!, c, r * 1.1, Colors.white, bold: true);
        }
      }
    }
  }

  void _text(
    Canvas canvas,
    String s,
    Offset center,
    double fontSize,
    Color color, {
    bool bold = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          fontSize: fontSize,
          color: color,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(_FretboardPainter old) =>
      old.markers != markers || old.geo.size != geo.size;
}
