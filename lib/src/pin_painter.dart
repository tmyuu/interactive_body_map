import 'package:flutter/material.dart';
import 'models.dart';

class PinPainter extends CustomPainter {
  final List<BodyPin> pins;
  final BodyPin? previewPin;
  final String? selectedPinId;

  final Color pinColor;
  final Color pinBorderColor;
  final Color selectedBorderColor;

  PinPainter({
    required this.pins,
    this.previewPin,
    this.selectedPinId,
    this.pinColor = const Color(0x99FF5252),
    this.pinBorderColor = Colors.white,
    this.selectedBorderColor = Colors.blueAccent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paintFill = Paint()
      ..color = pinColor
      ..style = PaintingStyle.fill;

    final paintBorder = Paint()
      ..color = pinBorderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final paintSelectedBorder = Paint()
      ..color = selectedBorderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0;

    for (var pin in pins) {
      _drawPin(
        canvas,
        size,
        pin,
        paintFill,
        pin.id == selectedPinId ? paintSelectedBorder : paintBorder,
      );
    }

    if (previewPin != null) {
      _drawPin(canvas, size, previewPin!, paintFill, paintSelectedBorder);
    }
  }

  void _drawPin(
    Canvas canvas,
    Size size,
    BodyPin pin,
    Paint fill,
    Paint border,
  ) {
    final pixelX = pin.normalizedPosition.dx * size.width;
    final pixelY = pin.normalizedPosition.dy * size.height;
    final center = Offset(pixelX, pixelY);
    final radius = pin.normalizedRadius * size.width;

    canvas.drawCircle(center, radius, fill);
    canvas.drawCircle(center, radius, border);
  }

  @override
  bool shouldRepaint(covariant PinPainter oldDelegate) {
    return oldDelegate.pins != pins ||
        oldDelegate.previewPin != previewPin ||
        oldDelegate.selectedPinId != selectedPinId ||
        oldDelegate.pinColor != pinColor ||
        oldDelegate.selectedBorderColor != selectedBorderColor;
  }
}
