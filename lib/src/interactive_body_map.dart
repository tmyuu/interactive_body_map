import 'package:flutter/material.dart';
import 'models.dart';
import 'pin_painter.dart';

enum _InteractionMode { none, creating, editing }

class InteractiveBodyMap extends StatefulWidget {
  final List<BodyPin> pins;
  final ValueChanged<BodyPin>? onPinCreated;
  final ValueChanged<String>? onPinDeleted;
  final ValueChanged<BodyPin>? onPinChanged;

  final Color pinColor;
  final Color pinBorderColor;
  final Color selectedPinBorderColor;

  const InteractiveBodyMap({
    super.key,
    required this.pins,
    this.onPinCreated,
    this.onPinDeleted,
    this.onPinChanged,
    this.pinColor = const Color(0x99FF5252),
    this.pinBorderColor = Colors.white,
    this.selectedPinBorderColor = Colors.blueAccent,
  });

  @override
  State<InteractiveBodyMap> createState() => _InteractiveBodyMapState();
}

class _InteractiveBodyMapState extends State<InteractiveBodyMap> {
  BodyPin? _activePin;
  Offset? _startLocalPosition;
  double? _initialPinRadius;
  String? _selectedPinId;

  _InteractionMode _mode = _InteractionMode.none;

  static const double _minTouchHitRadius = 24.0;
  static const Size _fixedImageSize = Size(800, 878);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AspectRatio(
        aspectRatio: _fixedImageSize.width / _fixedImageSize.height,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              alignment: Alignment.center,
              children: [
                Image.asset(
                  'assets/body.png',
                  package: 'interactive_body_map',
                  fit: BoxFit.cover,
                  width: constraints.maxWidth,
                  height: constraints.maxHeight,
                ),
                Positioned.fill(
                  child: LayoutBuilder(
                    builder: (context, sizes) {
                      return GestureDetector(
                        onDoubleTapDown: (details) =>
                            _handleDoubleTap(details, sizes),
                        onTapUp: (details) => _handleTap(details, sizes),
                        onScaleStart: (details) =>
                            _handleScaleStart(details, sizes),
                        onScaleUpdate: (details) =>
                            _handleScaleUpdate(details, sizes),
                        onScaleEnd: (details) => _handleScaleEnd(),
                        child: CustomPaint(
                          painter: PinPainter(
                            pins: _mode == _InteractionMode.editing
                                ? widget.pins
                                      .where((p) => p.id != _activePin?.id)
                                      .toList()
                                : widget.pins,
                            previewPin: _activePin,
                            selectedPinId: _selectedPinId,
                            pinColor: widget.pinColor,
                            pinBorderColor: widget.pinBorderColor,
                            selectedBorderColor: widget.selectedPinBorderColor,
                          ),
                          child: Container(color: Colors.transparent),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  BodyPin? _findPinAt(Offset localPos, BoxConstraints sizes) {
    for (final pin in widget.pins.reversed) {
      final pixelCenter = Offset(
        pin.normalizedPosition.dx * sizes.maxWidth,
        pin.normalizedPosition.dy * sizes.maxHeight,
      );

      final pixelRadius = pin.normalizedRadius * sizes.maxWidth;

      final effectiveHitRadius = pixelRadius < _minTouchHitRadius
          ? _minTouchHitRadius
          : pixelRadius;

      if ((localPos - pixelCenter).distance <= effectiveHitRadius) {
        return pin;
      }
    }
    return null;
  }

  void _handleScaleStart(ScaleStartDetails details, BoxConstraints sizes) {
    final localPos = details.localFocalPoint;
    final hitPin = _findPinAt(localPos, sizes);

    if (hitPin != null) {
      setState(() {
        _mode = _InteractionMode.editing;
        _activePin = hitPin;
        _selectedPinId = hitPin.id;
        _initialPinRadius = hitPin.normalizedRadius;
      });
    } else {
      if (details.pointerCount > 1) return;

      setState(() {
        _selectedPinId = null;
        _mode = _InteractionMode.creating;
        _startLocalPosition = localPos;

        final normalizedX = (localPos.dx / sizes.maxWidth).clamp(0.0, 1.0);
        final normalizedY = (localPos.dy / sizes.maxHeight).clamp(0.0, 1.0);

        _activePin = BodyPin(
          id: 'temp_new',
          normalizedPosition: Offset(normalizedX, normalizedY),
          normalizedRadius: 0.0,
        );
      });
    }
  }

  void _handleScaleUpdate(ScaleUpdateDetails details, BoxConstraints sizes) {
    if (_activePin == null) return;

    if (_mode == _InteractionMode.editing) {
      final normalizedX = (details.localFocalPoint.dx / sizes.maxWidth).clamp(
        0.0,
        1.0,
      );
      final normalizedY = (details.localFocalPoint.dy / sizes.maxHeight).clamp(
        0.0,
        1.0,
      );
      final newRadius = (_initialPinRadius! * details.scale).clamp(0.01, 0.5);

      setState(() {
        _activePin = BodyPin(
          id: _activePin!.id,
          normalizedPosition: Offset(normalizedX, normalizedY),
          normalizedRadius: newRadius,
          metaData: _activePin!.metaData,
        );
      });
    } else if (_mode == _InteractionMode.creating) {
      if (details.pointerCount > 1) {
        setState(() {
          _activePin = null;
          _startLocalPosition = null;
          _mode = _InteractionMode.none;
        });
        return;
      }

      if (_startLocalPosition == null) return;
      final distance =
          (details.localFocalPoint - _startLocalPosition!).distance;
      final normalizedRadius = distance / sizes.maxWidth;

      setState(() {
        _activePin = BodyPin(
          id: _activePin!.id,
          normalizedPosition: _activePin!.normalizedPosition,
          normalizedRadius: normalizedRadius,
        );
      });
    }
  }

  void _handleScaleEnd() {
    if (_activePin != null) {
      if (_mode == _InteractionMode.creating) {
        if (_activePin!.normalizedRadius > 0.005) {
          final finalPin = BodyPin(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            normalizedPosition: _activePin!.normalizedPosition,
            normalizedRadius: _activePin!.normalizedRadius,
          );
          widget.onPinCreated?.call(finalPin);
          setState(() => _selectedPinId = finalPin.id);
        }
      } else if (_mode == _InteractionMode.editing) {
        widget.onPinChanged?.call(_activePin!);
      }
    }

    setState(() {
      _activePin = null;
      _startLocalPosition = null;
      _initialPinRadius = null;
      _mode = _InteractionMode.none;
    });
  }

  void _handleTap(TapUpDetails details, BoxConstraints sizes) {
    final hitPin = _findPinAt(details.localPosition, sizes);
    setState(() {
      if (hitPin != null) {
        _selectedPinId = hitPin.id;
      } else {
        _selectedPinId = null;
      }
    });
  }

  void _handleDoubleTap(TapDownDetails details, BoxConstraints sizes) {
    final hitPin = _findPinAt(details.localPosition, sizes);
    if (hitPin != null) {
      widget.onPinDeleted?.call(hitPin.id);
      if (_selectedPinId == hitPin.id) {
        setState(() => _selectedPinId = null);
      }
    }
  }
}
