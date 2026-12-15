# FFM — Flutter FPS HUD

A small Flutter package that displays a draggable in-app FPS and frame-timing pill. It uses Flutter's `SchedulerBinding.addTimingsCallback`; it does not use iOS private APIs, native VPN APIs, or cross-app overlays.

## Features

- Mounts only while `isConnected` is true.
- Removes the HUD subtree, timer, and frame-timing callback when disconnected.
- Samples Flutter frame timings every 500 ms by default.
- Shows observed FPS, average Flutter build time, and average raster time.
- Green at 55 FPS and above, amber from 30 to below 55 FPS, red below 30 FPS.
- Draggable within the available app window.
- Uses tabular figures to keep numeric labels aligned.
- Shows `--` when too few frames arrive in a sample, rather than reporting the HUD's own periodic refresh as a meaningful FPS measurement while the app is idle.

## Add to Hiddify

In the Hiddify app's `pubspec.yaml`, add:

```yaml
dependencies:
  ffm:
    git:
      url: https://github.com/jn5ncjzj7j-byte/ffm.git
      ref: main
```

Run `flutter pub get` from the Hiddify project root.

### 1. Import the package

In `lib/features/app/widget/app.dart`, add:

```dart
import 'package:ffm/fps_hud.dart';
```

### 2. Read Hiddify's connection state

Hiddify's current `connectionNotifierProvider` is an `AsyncValue<ConnectionStatus>`. In the `App.build` method, add:

```dart
final connection = ref.watch(connectionNotifierProvider);
final showFpsHud = connection.valueOrNull?.isConnected ?? false;
```

The `ConnectionStatus.isConnected` getter is true only for the `Connected` state. Connecting, waiting, disconnecting, and disconnected states therefore keep the HUD unmounted.

### 3. Wrap the existing MaterialApp builder content

In Hiddify's existing `MaterialApp.router` `builder`, the app already creates a `content` widget (the page stack with notifications and pills). Immediately after that `content` is created, add:

```dart
final contentWithHud = FpsHudGate(
  isConnected: showFpsHud,
  child: content,
);
```

In the accessibility return path, change the child to `contentWithHud`:

```dart
if (kDebugMode && _debugAccessibility) {
  return AccessibilityTools(
    checkFontOverflows: true,
    child: contentWithHud,
  );
}
```

In the normal return path, keep Hiddify's existing `AnnotatedRegion<SystemUiOverlayStyle>` configuration and change only its child from `content` to `contentWithHud`.

Keep the rest of Hiddify's builder, theme, router, `ConnectionWrapper`, and `NetworkExtension` code unchanged. Do not put the HUD in the native iOS extension or attempt to display it outside Hiddify.

### Hiddify integration context

The upstream Hiddify app currently imports `connectionNotifierProvider` in `lib/features/app/widget/app.dart`, and its connection notifier exposes a `Stream<ConnectionStatus>`. The `ConnectionStatus` model provides `isConnected`. Check your fork's current source before applying the snippet because provider paths can change between Hiddify revisions.

## Use in another Flutter app

```dart
import 'package:ffm/fps_hud.dart';

FpsHudGate(
  isConnected: vpnIsConnected,
  child: const YourAppScreen(),
)
```

The widget does not know how VPN state is obtained. The host app supplies the boolean, keeping this package independent of Riverpod and Hiddify internals.

## Metrics notes

- FPS is the number of Flutter frame timing events received during the sample window divided by elapsed time. It describes observed Flutter UI frame throughput while frames are being produced; it is not a guaranteed display refresh rate and is not VPN throughput.
- Build time and raster time are separate averages reported by Flutter. They are not added together.
- `--` appears when fewer than three frames arrive in a sample window. This avoids presenting the HUD's own 500 ms refresh as a meaningful idle FPS measurement.
- Frame timing callbacks are removed and the timer is cancelled in `dispose`.

## Verify

From this package root, run:

```bash
flutter pub get
flutter analyze
flutter test
```

Then build and run the modified Hiddify app on a physical device. Confirm that the HUD appears only in the `Connected` state, disappears after disconnect, can be dragged, and reports timings during animated UI activity.

## License

This repository does not currently declare a license. Add a license file before redistributing the package under an open-source license.
