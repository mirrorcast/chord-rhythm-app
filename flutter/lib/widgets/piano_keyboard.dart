import 'package:material_ui/material_ui.dart';

import '../models/note.dart';

/// 건반 위에 표시할 음 하나.
class KeyHighlight {
  const KeyHighlight({required this.color, this.label});
  final Color color;

  /// 건반 위에 쓸 글자 (손가락 번호 등)
  final String? label;
}

/// [startMidi]..[endMidi] 범위의 피아노 건반. 범위는 흰 건반으로 시작·끝나야 한다.
class PianoKeyboard extends StatelessWidget {
  const PianoKeyboard({
    super.key,
    this.startMidi = 48,
    this.endMidi = 83,
    this.highlights = const {},
    this.onKeyDown,
    this.onKeyUp,
  });

  final int startMidi;
  final int endMidi;
  final Map<int, KeyHighlight> highlights;
  final ValueChanged<int>? onKeyDown;
  final ValueChanged<int>? onKeyUp;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = _KeyboardLayout(
          startMidi: startMidi,
          endMidi: endMidi,
          size: Size(constraints.maxWidth, constraints.maxHeight),
        );
        return GestureDetector(
          onTapDown: (d) {
            final midi = layout.hitTest(d.localPosition);
            if (midi != null) onKeyDown?.call(midi);
          },
          onTapUp: (d) {
            final midi = layout.hitTest(d.localPosition);
            if (midi != null) onKeyUp?.call(midi);
          },
          child: CustomPaint(
            size: Size.infinite,
            painter: _PianoPainter(layout, highlights),
          ),
        );
      },
    );
  }
}

class _KeyboardLayout {
  _KeyboardLayout({
    required this.startMidi,
    required this.endMidi,
    required this.size,
  }) {
    final whites = [
      for (var m = startMidi; m <= endMidi; m++)
        if (!Note.isBlackKey(m)) m,
    ];
    whiteWidth = size.width / whites.length;
    blackWidth = whiteWidth * 0.6;
    blackHeight = size.height * 0.62;
    var x = 0.0;
    for (var m = startMidi; m <= endMidi; m++) {
      if (Note.isBlackKey(m)) {
        rects[m] = Rect.fromLTWH(
          x - blackWidth / 2,
          0,
          blackWidth,
          blackHeight,
        );
      } else {
        rects[m] = Rect.fromLTWH(x, 0, whiteWidth, size.height);
        x += whiteWidth;
      }
    }
  }

  final int startMidi;
  final int endMidi;
  final Size size;
  late final double whiteWidth;
  late final double blackWidth;
  late final double blackHeight;
  final Map<int, Rect> rects = {};

  Iterable<int> get whiteKeys => rects.keys.where((m) => !Note.isBlackKey(m));
  Iterable<int> get blackKeys => rects.keys.where(Note.isBlackKey);

  int? hitTest(Offset p) {
    for (final m in blackKeys) {
      if (rects[m]!.contains(p)) return m;
    }
    for (final m in whiteKeys) {
      if (rects[m]!.contains(p)) return m;
    }
    return null;
  }
}

class _PianoPainter extends CustomPainter {
  _PianoPainter(this.layout, this.highlights);

  final _KeyboardLayout layout;
  final Map<int, KeyHighlight> highlights;

  @override
  void paint(Canvas canvas, Size size) {
    final border = Paint()
      ..color = Colors.black87
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (final m in layout.whiteKeys) {
      final r = layout.rects[m]!;
      canvas.drawRect(r, Paint()..color = Colors.white);
      canvas.drawRect(r, border);
      if (m % 12 == 0) {
        _text(
          canvas,
          Note.nameWithOctave(m),
          Offset(r.center.dx, r.bottom - 12),
          10,
          Colors.black45,
        );
      }
    }
    for (final m in layout.blackKeys) {
      final r = layout.rects[m]!;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          r,
          bottomLeft: const Radius.circular(3),
          bottomRight: const Radius.circular(3),
        ),
        Paint()..color = const Color(0xFF222222),
      );
    }

    // 하이라이트 (원 + 손가락 번호)
    highlights.forEach((m, h) {
      final r = layout.rects[m];
      if (r == null) return;
      final black = Note.isBlackKey(m);
      // 흑건은 폭이 좁아서 흰 건반 기준 크기로 그린다 (조금 넘쳐도 잘 보이게).
      final radius = layout.whiteWidth * 0.36;
      final center = Offset(
        r.center.dx,
        black ? r.bottom - radius - 6 : r.bottom - radius - 26,
      );
      canvas.drawCircle(center, radius, Paint()..color = h.color);
      if (h.label != null) {
        _text(canvas, h.label!, center, radius * 1.1, Colors.white, bold: true);
      }
    });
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
  bool shouldRepaint(_PianoPainter old) =>
      old.highlights != highlights ||
      old.layout.size != layout.size ||
      old.layout.startMidi != layout.startMidi;
}
