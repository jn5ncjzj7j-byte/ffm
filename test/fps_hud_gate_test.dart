import 'package:ffm/fps_hud.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('does not mount the HUD while disconnected', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: FpsHudGate(
          isConnected: false,
          child: Text('screen'),
        ),
      ),
    );

    expect(find.text('screen'), findsOneWidget);
    expect(find.byIcon(Icons.speed_rounded), findsNothing);
  });

  testWidgets('mounts the HUD while connected', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: FpsHudGate(
          isConnected: true,
          child: Text('screen'),
        ),
      ),
    );

    expect(find.text('screen'), findsOneWidget);
    expect(find.byIcon(Icons.speed_rounded), findsOneWidget);
  });

  testWidgets('removes the HUD when connection changes to disconnected', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: FpsHudGate(
          isConnected: true,
          child: Text('screen'),
        ),
      ),
    );
    expect(find.byIcon(Icons.speed_rounded), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(
        home: FpsHudGate(
          isConnected: false,
          child: Text('screen'),
        ),
      ),
    );

    expect(find.byIcon(Icons.speed_rounded), findsNothing);
  });
}
