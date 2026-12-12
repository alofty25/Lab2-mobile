# Lab 6 — Sensors, Location & Nearby Places

Lab 6 adds two new screens, **Sensor Lab** and **Cafes Near You**, and a **shake gesture** on the Destinations screen. It builds on the Lab 5 project.

## Packages & platform setup

| Change | File |
|---|---|
| `sensors_plus: ^7.1.1`, `geolocator: ^14.1.2` | `pubspec.yaml` |
| `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION` | `android/app/src/main/AndroidManifest.xml` |
| `NSMotionUsageDescription`, `NSLocationWhenInUseUsageDescription` | `ios/Runner/Info.plist` |

The Android toolchain was already new enough for sensors_plus 7 (AGP 9.1, Gradle 9.3.1, Kotlin 2.4), so I didn't pin anything. Android doesn't need a permission for motion sensors.

---

## Task 1: Sensor Lab screen
**File:** `lib/screens/sensor_lab_screen.dart`

- A `Scaffold` with the AppBar title **"Sensor Lab"** and a `Column` inside `Padding`.
- `StreamBuilder<AccelerometerEvent>` reads `accelerometerEventStream()` and shows X/Y/Z to 2 decimals. It shows *"Waiting for accelerometer data..."* until the first event arrives.
- A second `StreamBuilder<GyroscopeEvent>` reads `gyroscopeEventStream()` the same way.
- `ProfileScreen` now has an `IconButton(Icons.sensors)` in its AppBar actions that opens `SensorLabScreen` (`lib/screens/profile_screen.dart`).
- Each StreamBuilder shows an "not available on this device" message on stream error, for example on an emulator without a gyroscope.

> Task 1 asks for a `StatelessWidget`. Task 2 then requires a `StatefulWidget`, so the final version is stateful. The two StreamBuilders are unchanged.

## Task 2 (Bonus): Calibration
**Files:** `lib/calibration_store.dart`, `lib/screens/sensor_lab_screen.dart`

- `CalibrationStore.save(List<double>)` / `CalibrationStore.load()` store `offset_x`, `offset_y`, `offset_z` through `SharedPreferencesAsync`. They default to `0.0`.
- Offsets load in `initState()`.
- The accelerometer stream is created **once** in `initState()` as a broadcast stream. The StreamBuilder and the calibration routine both listen to it, and rebuilds don't resubscribe.
- **Calibrate Sensors** collects 50 samples, averages each axis and computes the offsets `(avgX − 0, avgY − 0, avgZ − 9.81)`. It then saves them and updates the screen. The button is disabled and shows "Hold still…" while it collects.
- The StreamBuilder shows each reading minus its offset. The current offsets appear below it.
- The sample collection has a **5-second timeout**. If not enough data arrives, a SnackBar appears and the button turns back on. The subscription is always cancelled in `finally`.

## Task 3: Shake to Surprise Me
**File:** `lib/screens/destinations_screen.dart`

- `_DestinationsScreenState` has `StreamSubscription<AccelerometerEvent>? _shakeSub`, `_offsets` and `_shakeThreshold = 6.0` (m/s² away from gravity).
- `initState()` loads the offsets and starts listening, with an `onError` handler for phones without the sensor. `dispose()` cancels `_shakeSub` before `super.dispose()`.
- The listener subtracts the offsets, computes `sqrt(x²+y²+z²)` (≈ 9.81 when still) and counts a shake when `|force − 9.81| > threshold`.
- These shakes are ignored:
  - shakes less than 1 s after the previous one
  - shakes while another screen is on top (`ModalRoute.of(context).isCurrent` is false)
  - shakes while the dialog is already open (`_dialogOpen`)
- On a shake, an `AlertDialog` shows a random destination's flag and name, with two buttons:
  - **Shake again** picks another destination.
  - **Save to Bucket List** adds it to favorites through the view model's `toggleFavorite` (the Lab 4 favorite logic) and closes the dialog. It only toggles when the destination isn't already saved, so it never un-saves one.
- The person icon now does `await Navigator.push(...)` and then reloads the offsets, in case the user recalibrated in the Sensor Lab (Destinations → Profile → Sensor Lab).

## Task 4: Cafes Near You
**File:** `lib/screens/cafes_screen.dart`

- `Cafe(name, lat, lng)` with a `const` list of 5 cafes. **The coordinates are approximate placeholders in Cairo. Edit the `cafes` list at the top of the file to use real places near you.** To test Check In, add one entry with your current coordinates.
- `CafesScreen` (StatefulWidget) contains the lecture's `_determinePosition()` with all four checks:
  1. service enabled
  2. permission denied, then request
  3. still denied
  4. **deniedForever**

  The only change is that `getCurrentPosition()` gets `LocationSettings(timeLimit: Duration(seconds: 15))`.
- `initState()` calls it inside try/catch, with a separate message for `TimeoutException`. State holds `Position? _position`, `String? _error` and `bool _approximate`.
- **Loading:** shows a `CircularProgressIndicator` while there is neither a position nor an error.
- **Error:** shows the message and a **Try again** button. An **Open settings** button appears only when location is off (it opens location settings) or permanently denied (it opens app settings).
- **Success:**
  - Above the list: "Accurate to ± N m" from `position.accuracy`, and a warning when the user chose *Approximate* location: *"You chose Approximate location: Check In needs Precise."*
  - The cafes are sorted nearest first using `Geolocator.distanceBetween`, with the distance in km. Pull down to refresh.
  - Each row's **Check In** button is enabled only within **100 m** and shows a SnackBar when pressed. It is also disabled under Approximate location, since a fix that coarse can't confirm 100 m.
- `DestinationsScreen`'s AppBar has a **cafe icon** (`Icons.local_cafe`) that opens `CafesScreen`.

---

## How to test

Run with `flutter run` on a **physical Android phone** (recommended). An emulator works for the location parts.

### Task 1: Sensor Lab
1. Sign in → Destinations → **person icon** (Profile) → **sensors icon**.
2. You should briefly see "Waiting for accelerometer data..." before the numbers appear.
3. With the phone flat on a table, the accelerometer reads about X≈0, Y≈0, Z≈9.8. Tilting it changes the values.
4. Rotating the phone makes the gyroscope values jump, and they return to about 0 when it stops.
5. *Emulator:* use **Extended controls (⋯) → Virtual sensors** to move the device.

### Task 2: Calibration
1. Lay the phone flat and still, then tap **Calibrate Sensors**. After about 1 s you get "Calibration saved".
2. The offsets line now shows small non-zero values. The calibrated reading is about X 0.00, Y 0.00, Z 9.81.
3. Close the app completely and reopen the Sensor Lab. The same offsets are still shown, so they were saved.
4. *Timeout:* on a device/emulator with no accelerometer, or a web build, tap Calibrate. After 5 s a SnackBar appears and the button turns back on.

### Task 3: Shake
1. On Destinations (after the list loads), shake the phone firmly. A dialog appears with a random flag and name.
2. **Shake again** picks a different country. **Save to Bucket List** closes the dialog, and the heart turns red / the country appears under the bookmark icon.
3. Shaking while the dialog is open doesn't open a second dialog.
4. Open Profile and shake there. Nothing happens on Destinations.
5. Calibrate in Sensor Lab, then press back twice to Destinations. Shake still works, now with the new offsets.
6. *Emulator:* Extended controls → Virtual sensors → drag the phone model quickly, or set a large acceleration value.

### Task 4: Cafes
1. Destinations → **cafe icon**. On first launch, Android asks for location permission.
2. **Precise / While using the app:** you get a spinner, then "Accurate to ± N m" and the cafes sorted nearest first with km distances.
3. **Check In:** add a cafe at your current coordinates to `cafes`, or on an emulator set the location (Extended controls → Location) to one of the listed coordinates, e.g. `30.0444, 31.2357`. Pull down to refresh. That cafe shows ~0.00 km, its Check In button is enabled, and tapping it shows a SnackBar. Cafes farther than 100 m stay disabled.
4. **Approximate:** in Android settings, set the app to *Approximate location* and reopen the screen. The orange warning appears and Check In is disabled.
5. **Denied:** deny the prompt. You see the error and **Try again**, but no Open settings button.
6. **Denied forever:** deny twice, or choose "Don't allow" in app settings. The error appears with **Open settings**, which opens the app's settings page.
7. **Location off:** turn off location in quick settings, then tap Try again. You get "Location services are disabled." and Open settings opens the system location settings.
8. **Timeout:** indoors with GPS only and no fix, after 15 s you see the timeout message with Try again.

### Static checks
```bash
flutter analyze   # the only issue is the old test/widget_test.dart reference to MyApp, from an earlier lab
flutter build apk --debug
```

---

# Extras: Rotation fix & animations

## 1. Sensor Lab overflow when rotated: fixed
**Problem:** the screen was a fixed `Column`. In landscape the phone is only ~400 px tall, so the content didn't fit and Flutter showed the yellow-black *"BOTTOM OVERFLOWED BY N PIXELS"* stripes.

**Fix** (`lib/screens/sensor_lab_screen.dart`):
- The body is now `SafeArea → SingleChildScrollView → Padding → Column`. If the content is taller than the screen, it scrolls instead of overflowing, and `SafeArea` keeps it clear of the camera cutout in landscape.
- The screen checks `MediaQuery.orientationOf(context)`:
  - **Portrait:** the Accelerometer and Gyroscope cards are stacked.
  - **Landscape:** the two cards sit **side by side** in a `Row` with two `Expanded` children, so less scrolling is needed.
- Each sensor is now its own card (`_SensorCard`), which keeps the layout code small.

## 2. Sensor Lab animations
Flutter has two kinds of animation, and the screen uses both.

| Kind | What you write | Who runs the clock |
|---|---|---|
| **Implicit** (`AnimatedSwitcher`, `TweenAnimationBuilder`, `AnimatedContainer`…) | Just the new target value | Flutter animates from the old value to the new one automatically |
| **Explicit** (`AnimationController` + `FadeTransition`/`SlideTransition`/`AnimatedBuilder`) | A controller you start, stop, repeat and `dispose()` | You do (needs a `TickerProvider` mixin) |

What's animated:
1. **Cards slide and fade in when the screen opens (explicit, staggered).**
   - One `AnimationController` (`_entry`, 700 ms) starts in `initState()`. The State uses `SingleTickerProviderStateMixin` so it can be the controller's `vsync`.
   - Each card listens to only part of the timeline through `CurvedAnimation(curve: Interval(start, end, curve: Curves.easeOut))`:
     - Accelerometer card: 0.0 – 0.6
     - Gyroscope card: 0.2 – 0.8
     - Calibrate section: 0.4 – 1.0

     So they arrive one after another.
   - `FadeTransition` (opacity 0 → 1) and `SlideTransition` (from `Offset(0, 0.15)` to `Offset.zero`, i.e. 15% of its height below its final spot) run on that animation.
   - The controller is disposed in `dispose()`.
2. **Live axis bars and gliding numbers (implicit).**
   - Each axis (X/Y/Z) has a bar that grows left or right from the centre, depending on the sign of the value.
   - The bar is drawn inside a `TweenAnimationBuilder<double>(tween: Tween(end: value), duration: 150ms)`. Every time a new sensor event sets a new `end`, Flutter animates from wherever it currently is to the new value. The jumpy raw readings (about 5 per second) become smooth motion. The number text uses the same animated value, so the digits glide too.
3. **"Waiting for data…" crossfades into the readings (implicit).** An `AnimatedSwitcher` wraps the card content. Because the waiting text and the readings have different `key`s, the switcher fades the old one out and the new one in.
4. **Offsets line (implicit).** It's in an `AnimatedSwitcher` keyed by the offsets text, so after a calibration the old offsets fade out and the new ones fade in.
5. **Calibrate button (implicit).** The icon (tune sliders ↔ spinner) and the label ("Calibrate Sensors" ↔ "Hold still…") are each in an `AnimatedSwitcher` with a `ScaleTransition`, so they pop instead of snapping.

## 3. Heart button animation (Destinations)
**File:** `lib/widgets/animated_heart_button.dart`, used in `destinations_screen.dart`.

- `AnimatedHeartButton` is a `StatefulWidget` with its own `AnimationController` (450 ms).
- **Pop:** a `TweenSequence` drives a `ScaleTransition`: 1.0 → 1.45 (grow) → 0.9 (squash) → 1.0 (settle). Several tweens are chained on one timeline, each with a weight and a curve.
- **Icon swap:** an `AnimatedSwitcher` swaps the outline grey heart for the filled red one.
- **Burst:** when a heart is *favorited*, a `CustomPainter` (`_BurstPainter`) draws 6 small dots that fly outward and fade, driven by the same controller.
- **Trigger:** the animation starts in `didUpdateWidget()` whenever `isFavorite` changes. So it plays whether you tap the heart or save a destination from the shake dialog.
- **Why each heart has `key: ValueKey(d.name)`:** `ListView.builder` reuses row widgets while you scroll. Without a key, a reused row would see `isFavorite` "change" and play the animation for no reason. The key ties each heart's State to its own destination.

## 4. Running ninja (Destinations)
**File:** `lib/widgets/ninja_runner.dart`, placed in a 72 px strip under the destination list.

> An original stick-figure ninja doing the "Naruto run" pose (leaning forward, arms straight back, headband tails fluttering). It is drawn in code, so there are no image assets.

How it works:
- **Two explicit controllers** in one State (`TickerProviderStateMixin`, because there is more than one controller):
  - `_travel` (3 s, plays **once**): moves the ninja across the screen. It's wrapped in `CurvedAnimation(curve: Curves.easeOutCubic)`, so the ninja starts fast and slows to a stop at the right edge.
  - `_stride` (260 ms, **repeats**): swings the legs and flutters the headband.
- **Position:** an `AnimatedBuilder` listens to both controllers (`Listenable.merge`). `LayoutBuilder` gives the available width, and the left offset is `lerpDouble(-ninjaWidth, width - ninjaWidth, progress)`. It enters from off-screen left and ends flush right.
- **Slowing down:** the forward lean and stride size scale with the current speed, `(1 − t)²` (how fast `easeOutCubic` is still moving), so the ninja straightens up as it brakes.
- **Stopping:** when `_travel` completes, a status listener stops `_stride` and sets `_arrived = true`. The painter then draws a **standing pose** (upright, arms at the sides). The ninja **stays on the right** because a finished controller holds its final value (1.0).
- **Replay:** tap the strip to run again (`_travel.forward(from: 0)`, `_stride.repeat()`).
- **Drawing:** `_NinjaPainter` (a `CustomPainter`) draws lines and circles for the body, legs with knees, trailing arms, head and headband. Leg angles come from `sin(stride × 2π)`. `shouldRepaint` returns true only when the pose values change.
- Both controllers are disposed in `dispose()`.

## How to test the extras
1. **Rotation:** open Sensor Lab and rotate the emulator (toolbar rotate button, or turn auto-rotate on). There are no overflow stripes. In landscape the cards are side by side, and you can scroll if needed.
2. **Entry animation:** open Sensor Lab. The cards slide up and fade in one after another.
3. **Bars:** tilt the device (Extended controls → Virtual sensors). The accelerometer bars and numbers glide instead of jumping. Dragging the rotation slider makes the gyroscope bars flick out and glide back to the centre.
4. **Calibrate:** tap it. The icon pops to a spinner and the label changes to "Hold still…". When it's done, the offsets line fades to the new values.
5. **Heart:** on Destinations, tap a heart. It pops, turns red and fires a little dot burst. Tap again: it pops back to grey with no burst. Scroll the list: no hearts animate on their own.
6. **Shake → Save:** save from the shake dialog. That country's heart animates too.
7. **Ninja:** open Destinations. The ninja runs in from the left along the bottom, slows down, stands up and stays on the right. Tap the strip to replay.
