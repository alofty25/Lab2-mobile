import 'dart:math';
import 'dart:ui' show lerpDouble;
import 'package:flutter/material.dart';

/// An original stick-figure ninja that sprints in from the left in a
/// "ninja run" pose (leaning forward, arms trailing back), slows down,
/// and stops standing on the right. Tap to replay.
class NinjaRunner extends StatefulWidget {
  final double height;
  final Duration duration;

  const NinjaRunner({
    super.key,
    this.height = 64,
    this.duration = const Duration(seconds: 3),
  });

  @override
  State<NinjaRunner> createState() => _NinjaRunnerState();
}

class _NinjaRunnerState extends State<NinjaRunner> with TickerProviderStateMixin {
  late final AnimationController _travel =
      AnimationController(vsync: this, duration: widget.duration);
  late final AnimationController _stride = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );
  late final Animation<double> _progress =
      CurvedAnimation(parent: _travel, curve: Curves.easeOutCubic);

  bool _arrived = false;

  @override
  void initState() {
    super.initState();
    _travel.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _stride.stop();
        setState(() => _arrived = true);
      }
    });
    _stride.repeat();
    _travel.forward();
  }

  void _run() {
    setState(() => _arrived = false);
    _stride.repeat();
    _travel.forward(from: 0);
  }

  @override
  void dispose() {
    _travel.dispose();
    _stride.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    final ninjaW = widget.height * 0.9;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _run,
      child: LayoutBuilder(
        builder: (context, c) {
          return AnimatedBuilder(
            animation: Listenable.merge([_travel, _stride]),
            builder: (context, _) {
              final left = lerpDouble(-ninjaW, c.maxWidth - ninjaW, _progress.value)!;
              // easeOutCubic velocity ∝ (1 - t)²: lean and stride shrink as it brakes.
              final speed = _arrived ? 0.0 : pow(1 - _travel.value, 2).toDouble();
              return Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  Positioned(
                    left: left,
                    bottom: 0,
                    width: ninjaW,
                    height: widget.height,
                    child: CustomPaint(
                      painter: _NinjaPainter(
                        stride: _stride.value,
                        speed: speed,
                        arrived: _arrived,
                        color: color,
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _NinjaPainter extends CustomPainter {
  final double stride; // 0..1, repeating
  final double speed; // 0 (stopped) .. 1 (full sprint)
  final bool arrived;
  final Color color;

  _NinjaPainter({
    required this.stride,
    required this.speed,
    required this.arrived,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final w = size.width;
    final body = Paint()
      ..color = color
      ..strokeWidth = h * 0.07
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final band = Paint()
      ..color = Colors.redAccent
      ..strokeWidth = h * 0.045
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final phase = stride * 2 * pi;
    final running = !arrived;
    // Lean: up to ~35° forward while sprinting, upright when stopped.
    final lean = running ? 0.25 + 0.4 * speed : 0.0;
    final amp = running ? 0.35 + 0.55 * speed : 0.0;
    final bob = running ? sin(phase * 2).abs() * h * 0.03 * (0.5 + speed) : 0.0;

    final hip = Offset(w * 0.45, h * 0.58 - bob);
    final torsoLen = h * 0.26;
    final shoulder = hip + Offset(sin(lean), -cos(lean)) * torsoLen;
    final headR = h * 0.1;
    final head = shoulder + Offset(sin(lean), -cos(lean)) * (headR * 1.4);

    // Legs (thigh + shin) — opposite phase.
    final thigh = h * 0.2, shin = h * 0.2;
    for (final s in [1.0, -1.0]) {
      final a = s * sin(phase) * amp;
      final knee = hip + Offset(sin(a), cos(a)) * thigh;
      final bend = running ? (0.2 + 0.6 * max(0, -s * cos(phase))) * amp : 0.0;
      final foot = knee + Offset(sin(a - bend), cos(a - bend)) * shin;
      canvas.drawLine(hip, knee, body);
      canvas.drawLine(knee, foot, body);
    }

    // Torso.
    canvas.drawLine(hip, shoulder, body);

    // Arms: trailing straight back while running, hanging down when stopped.
    final armLen = h * 0.24;
    if (running) {
      for (final dy in [0.0, h * 0.04]) {
        final hand = shoulder + Offset(-armLen * 0.95, armLen * 0.25 + dy);
        canvas.drawLine(shoulder, hand, body);
      }
    } else {
      canvas.drawLine(shoulder, shoulder + Offset(-h * 0.05, armLen), body);
      canvas.drawLine(shoulder, shoulder + Offset(h * 0.05, armLen), body);
    }

    // Head.
    canvas.drawCircle(head, headR, Paint()..color = color);

    // Headband + fluttering tails behind the head.
    final bandL = head + Offset(-headR, 0);
    canvas.drawLine(bandL, head + Offset(headR, 0), band);
    final flutter = running ? sin(phase * 2) * h * 0.04 : 0.0;
    final tailLen = running ? h * (0.12 + 0.12 * speed) : h * 0.06;
    final droop = running ? h * 0.02 : h * 0.08;
    canvas.drawLine(bandL, bandL + Offset(-tailLen, droop + flutter), band);
    canvas.drawLine(bandL, bandL + Offset(-tailLen * 0.8, droop + h * 0.03 - flutter), band);
  }

  @override
  bool shouldRepaint(_NinjaPainter old) =>
      old.stride != stride ||
      old.speed != speed ||
      old.arrived != arrived ||
      old.color != color;
}
