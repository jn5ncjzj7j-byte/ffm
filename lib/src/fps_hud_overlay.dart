import 'dart:async';
import 'dart:ui' show FontFeature, FrameTiming;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

class FpsHudOverlay extends StatefulWidget {
  const FpsHudOverlay({
    this.initialPosition = const Offset(16, 100),
    this.updateInterval = const Duration(milliseconds: 500),
    super.key,
  });

  final Offset initialPosition;
  final Duration updateInterval;

  @override
  State<FpsHudOverlay> createState() => _FpsHudOverlayState();
}

class _FpsHudOverlayState extends State<FpsHudOverlay> {
  static const double _hudWidth = 208;
  static const double _hudHeight = 48;

  late Offset _position;
  Timer? _timer;
  int _frameCount = 0;
  int _buildMicros = 0;
  int _rasterMicros = 0;
  DateTime _lastSample = DateTime.now();
  double? _fps;
  double _buildMs = 0;
  double _rasterMs = 0;

  @override
  void initState() {
    super.initState();
    _position = widget.initialPosition;
    _lastSample = DateTime.now();
    SchedulerBinding.instance.addTimingsCallback(_onFrameTimings);
    _timer = Timer.periodic(widget.updateInterval, (_) => _publishSample());
  }

  void _onFrameTimings(List<FrameTiming> timings) {
    for (final timing in timings) {
      _frameCount++;
      _buildMicros += timing.buildDuration.inMicroseconds;
      _rasterMicros += timing.rasterDuration.inMicroseconds;
    }
  }

  void _publishSample() {
    if (!mounted) return;

    final now = DateTime.now();
    final elapsedMicros = now.difference(_lastSample).inMicroseconds;
    if (elapsedMicros <= 0) return;

    final frames = _frameCount;
    final nextFps = frames >= 3 ? frames * 1000000 / elapsedMicros : null;
    final nextBuildMs = frames == 0 ? 0.0 : _buildMicros / frames / 1000;
    final nextRasterMs = frames == 0 ? 0.0 : _rasterMicros / frames / 1000;

    setState(() {
      _fps = nextFps;
      _buildMs = nextBuildMs;
      _rasterMs = nextRasterMs;
    });

    _frameCount = 0;
    _buildMicros = 0;
    _rasterMicros = 0;
    _lastSample = now;
  }

  Color get _statusColor {
    final fps = _fps;
    if (fps == null) return Colors.white70;
    if (fps >= 55) return Colors.greenAccent;
    if (fps >= 30) return Colors.amberAccent;
    return Colors.redAccent;
  }

  String get _fpsLabel => _fps == null ? '--' : _fps!.toStringAsFixed(0);

  void _moveBy(DragUpdateDetails details, BoxConstraints constraints) {
    final maxLeft = (constraints.maxWidth - _hudWidth).clamp(0.0, double.infinity).toDouble();
    final maxTop = (constraints.maxHeight - _hudHeight).clamp(0.0, double.infinity).toDouble();

    setState(() {
      _position = Offset(
        (_position.dx + details.delta.dx).clamp(0.0, maxLeft).toDouble(),
        (_position.dy + details.delta.dy).clamp(0.0, maxTop).toDouble(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxLeft = (constraints.maxWidth - _hudWidth).clamp(0.0, double.infinity).toDouble();
        final maxTop = (constraints.maxHeight - _hudHeight).clamp(0.0, double.infinity).toDouble();
        final left = _position.dx.clamp(0.0, maxLeft).toDouble();
        final top = _position.dy.clamp(0.0, maxTop).toDouble();

        return Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              left: left,
              top: top,
              width: _hudWidth,
              height: _hudHeight,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanUpdate: (details) => _moveBy(details, constraints),
                child: Material(
                  color: Colors.transparent,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xE8202028),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: _statusColor.withOpacity(0.85)),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                      child: Row(
                        children: [
                          Icon(Icons.speed_rounded, color: _statusColor, size: 18),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'FPS $_fpsLabel  ·  B ${_buildMs.toStringAsFixed(1)} ms',
                                  maxLines: 1,
                                  overflow: TextOverflow.clip,
                                  style: TextStyle(
                                    color: _statusColor,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: const [FontFeature.tabularFigures()],
                                  ),
                                ),
                                Text(
                                  'Raster ${_rasterMs.toStringAsFixed(1)} ms',
                                  maxLines: 1,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 9,
                                    fontFeatures: [FontFeature.tabularFigures()],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.drag_indicator, color: Colors.white54, size: 16),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    SchedulerBinding.instance.removeTimingsCallback(_onFrameTimings);
    super.dispose();
  }
}
