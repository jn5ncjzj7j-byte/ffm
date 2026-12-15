import 'package:flutter/material.dart';

import 'fps_hud_overlay.dart';

class FpsHudGate extends StatelessWidget {
  const FpsHudGate({
    required this.isConnected,
    required this.child,
    this.initialPosition = const Offset(16, 100),
    super.key,
  });

  final bool isConnected;
  final Widget child;
  final Offset initialPosition;

  @override
  Widget build(BuildContext context) {
    if (!isConnected) return child;

    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        FpsHudOverlay(initialPosition: initialPosition),
      ],
    );
  }
}
