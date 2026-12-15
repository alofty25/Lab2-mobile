import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../calibration_store.dart';

/// Lab 6, Tasks 1 & 2: live accelerometer / gyroscope readings + calibration.
/// Responsive (scrolls; side-by-side cards in landscape) and animated.
class SensorLabScreen extends StatefulWidget {
  const SensorLabScreen({super.key});

  @override
  State<SensorLabScreen> createState() => _SensorLabScreenState();
}

class _SensorLabScreenState extends State<SensorLabScreen>
    with SingleTickerProviderStateMixin {
  static const int _sampleCount = 50;
  static const double _gravity = 9.81;

  List<double> _offsets = [0, 0, 0];
  bool _calibrating = false;

  // Created once (Task 2.4) so rebuilds don't resubscribe. Broadcast so the
  // calibration routine can listen to the same stream as the StreamBuilder.
  late final Stream<AccelerometerEvent> _accelStream;
  late final Stream<GyroscopeEvent> _gyroStream;

  // Explicit animation: staggered entry of the cards.
  late final AnimationController _entry;

  @override
  void initState() {
    super.initState();
    _accelStream = accelerometerEventStream().asBroadcastStream();
    _gyroStream = gyroscopeEventStream();
    _entry = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
    CalibrationStore.load().then((o) {
      if (mounted) setState(() => _offsets = o);
    });
  }

  @override
  void dispose() {
    _entry.dispose();
    super.dispose();
  }

  Future<void> _calibrate() async {
    setState(() => _calibrating = true);
    final samples = <AccelerometerEvent>[];
    final done = Completer<void>();
    late final StreamSubscription<AccelerometerEvent> sub;
    sub = _accelStream.listen(
      (e) {
        samples.add(e);
        if (samples.length >= _sampleCount && !done.isCompleted) done.complete();
      },
      onError: (Object err) {
        if (!done.isCompleted) done.completeError(err);
      },
    );

    try {
      await done.future.timeout(const Duration(seconds: 5));
      double sx = 0, sy = 0, sz = 0;
      for (final s in samples) {
        sx += s.x;
        sy += s.y;
        sz += s.z;
      }
      final n = samples.length;
      final offsets = [sx / n - 0, sy / n - 0, sz / n - _gravity];
      await CalibrationStore.save(offsets);
      if (!mounted) return;
      setState(() => _offsets = offsets);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Calibration saved')),
      );
    } on TimeoutException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('No accelerometer data received in 5 s — calibration cancelled.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Calibration failed: $e')),
      );
    } finally {
      await sub.cancel();
      if (mounted) setState(() => _calibrating = false);
    }
  }

  /// Wraps [child] in a fade + slide driven by a slice of [_entry].
  Widget _staggered(double start, double end, Widget child) {
    final anim = CurvedAnimation(
      parent: _entry,
      curve: Interval(start, end, curve: Curves.easeOut),
    );
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.15), end: Offset.zero).animate(anim),
        child: child,
      ),
    );
  }

  Widget _accelCard() {
    return _SensorCard(
      title: 'Accelerometer (calibrated, m/s²)',
      icon: Icons.speed,
      content: StreamBuilder<AccelerometerEvent>(
        stream: _accelStream,
        builder: (context, snapshot) {
          final Widget content;
          if (snapshot.hasError) {
            content = const Text('Accelerometer not available on this device.',
                key: ValueKey('err'));
          } else if (!snapshot.hasData) {
            content = const Text('Waiting for accelerometer data...',
                key: ValueKey('wait'));
          } else {
            final e = snapshot.data!;
            content = _AxisReadings(
              key: const ValueKey('data'),
              values: [e.x - _offsets[0], e.y - _offsets[1], e.z - _offsets[2]],
              maxAbs: 15,
            );
          }
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: content,
          );
        },
      ),
      footer: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        child: Text(
          'Offsets → X: ${_offsets[0].toStringAsFixed(2)}, '
          'Y: ${_offsets[1].toStringAsFixed(2)}, '
          'Z: ${_offsets[2].toStringAsFixed(2)}',
          key: ValueKey(_offsets.join(',')),
          style: const TextStyle(color: Colors.grey),
        ),
      ),
    );
  }

  Widget _gyroCard() {
    return _SensorCard(
      title: 'Gyroscope (rad/s)',
      icon: Icons.threesixty,
      content: StreamBuilder<GyroscopeEvent>(
        stream: _gyroStream,
        builder: (context, snapshot) {
          final Widget content;
          if (snapshot.hasError) {
            content = const Text('Gyroscope not available on this device.',
                key: ValueKey('err'));
          } else if (!snapshot.hasData) {
            content = const Text('Waiting for gyroscope data...', key: ValueKey('wait'));
          } else {
            final e = snapshot.data!;
            content = _AxisReadings(
              key: const ValueKey('data'),
              values: [e.x, e.y, e.z],
              maxAbs: 5,
            );
          }
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: content,
          );
        },
      ),
    );
  }

  Widget _calibrateSection() {
    Widget pop(Widget child, Animation<double> a) =>
        ScaleTransition(scale: a, child: child);
    return Column(
      children: [
        ElevatedButton.icon(
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: pop,
            child: _calibrating
                ? const SizedBox(
                    key: ValueKey('spin'),
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.tune, key: ValueKey('icon')),
          ),
          label: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: pop,
            child: Text(
              _calibrating ? 'Hold still…' : 'Calibrate Sensors',
              key: ValueKey(_calibrating),
            ),
          ),
          onPressed: _calibrating ? null : _calibrate,
        ),
        const SizedBox(height: 8),
        const Text('Lay the phone flat and still before calibrating.',
            textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    final accel = _staggered(0.0, 0.6, _accelCard());
    final gyro = _staggered(0.2, 0.8, _gyroCard());

    return Scaffold(
      appBar: AppBar(title: const Text('Sensor Lab')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (landscape)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: accel),
                      const SizedBox(width: 16),
                      Expanded(child: gyro),
                    ],
                  )
                else ...[
                  accel,
                  const SizedBox(height: 16),
                  gyro,
                ],
                const SizedBox(height: 24),
                _staggered(0.4, 1.0, _calibrateSection()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SensorCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget content;
  final Widget? footer;

  const _SensorCard({
    required this.title,
    required this.icon,
    required this.content,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(title,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            content,
            if (footer != null) ...[const SizedBox(height: 8), footer!],
          ],
        ),
      ),
    );
  }
}

/// X / Y / Z rows, each with a number and a centre-origin bar.
class _AxisReadings extends StatelessWidget {
  final List<double> values;
  final double maxAbs;

  const _AxisReadings({super.key, required this.values, required this.maxAbs});

  static const _labels = ['X', 'Y', 'Z'];
  static const _colors = [Colors.red, Colors.green, Colors.blue];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < 3; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: _AxisRow(
              label: _labels[i],
              value: values[i],
              maxAbs: maxAbs,
              color: _colors[i],
            ),
          ),
      ],
    );
  }
}

class _AxisRow extends StatelessWidget {
  final String label;
  final double value;
  final double maxAbs;
  final Color color;

  const _AxisRow({
    required this.label,
    required this.value,
    required this.maxAbs,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    // Implicit animation: glides from the previous value to the new one.
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value),
      duration: const Duration(milliseconds: 150),
      builder: (context, v, _) {
        final frac = (v.abs() / maxAbs).clamp(0.0, 1.0);
        return Row(
          children: [
            SizedBox(
              width: 92,
              child: Text(
                '$label: ${v.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 15, fontFamily: 'monospace'),
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, c) {
                  final half = c.maxWidth / 2;
                  final barW = half * frac;
                  return SizedBox(
                    height: 10,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                        ),
                        Positioned(
                          left: v >= 0 ? half : half - barW,
                          width: barW,
                          top: 0,
                          bottom: 0,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                        ),
                        Positioned(
                          left: half - 0.5,
                          width: 1,
                          top: 0,
                          bottom: 0,
                          child: const ColoredBox(color: Colors.black26),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
