import 'package:bluty/core/theme/bluty_colors.dart';
import 'package:flutter/material.dart';

/// The logo: an arched door on a rounded tile, as in the design's login.
class BrandMark extends StatelessWidget {
  const BrandMark({this.size = 88, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    final c = BlutyColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: dark ? c.background : c.heroBadge,
        borderRadius: BorderRadius.circular(size * 0.34),
      ),
      child: CustomPaint(
        size: Size.square(size * 0.6),
        painter: _DoorPainter(
          door: dark ? const Color(0xFF2DD4BF) : c.primary,
          knob: dark ? c.background : c.heroBadge,
          floor: dark ? c.primaryText : c.onPrimarySoft,
        ),
      ),
    );
  }
}

class _DoorPainter extends CustomPainter {
  const _DoorPainter({
    required this.door,
    required this.knob,
    required this.floor,
  });

  final Color door;
  final Color knob;
  final Color floor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final doorWidth = w * 0.56;
    final left = (w - doorWidth) / 2;
    final top = h * 0.14;
    final bottom = h * 0.82;

    canvas
      ..drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(left, top, left + doorWidth, bottom),
          topLeft: Radius.circular(doorWidth / 2),
          topRight: Radius.circular(doorWidth / 2),
        ),
        Paint()..color = door,
      )
      ..drawCircle(
        Offset(left + doorWidth * 0.72, top + (bottom - top) * 0.58),
        w * 0.045,
        Paint()..color = knob,
      )
      ..drawLine(
        Offset(w * 0.12, bottom),
        Offset(w * 0.88, bottom),
        Paint()
          ..color = floor
          ..strokeWidth = w * 0.073
          ..strokeCap = StrokeCap.round,
      );
  }

  @override
  bool shouldRepaint(_DoorPainter old) =>
      old.door != door || old.knob != knob || old.floor != floor;
}
