import 'package:ffm/fps_hud.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const FfmExampleApp());
}

class FfmExampleApp extends StatefulWidget {
  const FfmExampleApp({super.key});

  @override
  State<FfmExampleApp> createState() => _FfmExampleAppState();
}

class _FfmExampleAppState extends State<FfmExampleApp> {
  bool _connected = false;
  bool _animate = true;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('FFM FPS HUD example')),
        body: FpsHudGate(
          isConnected: _connected,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_connected ? 'Connected' : 'Disconnected'),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => setState(() => _connected = !_connected),
                  child: Text(_connected ? 'Disconnect' : 'Connect'),
                ),
                const SizedBox(height: 24),
                SwitchListTile(
                  title: const Text('Animate UI'),
                  value: _animate,
                  onChanged: (value) => setState(() => _animate = value),
                ),
                if (_animate) const _FrameAnimation(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FrameAnimation extends StatefulWidget {
  const _FrameAnimation();

  @override
  State<_FrameAnimation> createState() => _FrameAnimationState();
}

class _FrameAnimationState extends State<_FrameAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat(reverse: true);

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _controller,
      child: const Icon(Icons.sync, size: 64),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
