import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:vehicle_repair_service/app/theme/assistant_theme.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_status.dart';

class AssistantOrb extends StatefulWidget {
  const AssistantOrb({
    required this.status,
    this.soundLevel = 0,
    this.size = 132,
    super.key,
  });

  final AssistantStatus status;
  final double soundLevel;
  final double size;

  @override
  State<AssistantOrb> createState() => _AssistantOrbState();
}

class _AssistantOrbState extends State<AssistantOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant AssistantOrb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.status != widget.status) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.status != AssistantStatus.idle;
    final size = widget.size * (active ? 1.06 : 1.0);
    final gradient = AssistantTheme.gradientFor(widget.status);

    return Semantics(
      label: 'Assistant status ${widget.status.label}',
      child: AnimatedBuilder(
        animation: _curve,
        builder: (context, _) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: gradient,
              boxShadow: [
                BoxShadow(
                  color: gradient.colors.first.withValues(
                    alpha: active ? 0.42 : 0.24,
                  ),
                  blurRadius: active ? 42 : 26,
                  spreadRadius: active ? 6 : 2,
                ),
              ],
            ),
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _OrbPainter(
                  progress: _curve.value,
                  status: widget.status,
                  soundLevel: widget.soundLevel.clamp(0, 1).toDouble(),
                ),
                child: Center(
                  child: Icon(
                    _iconFor(widget.status),
                    color: Colors.white,
                    size: size * 0.36,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  IconData _iconFor(AssistantStatus status) => switch (status) {
    AssistantStatus.listening => Icons.mic_rounded,
    AssistantStatus.processing => Icons.auto_awesome,
    AssistantStatus.speaking => Icons.graphic_eq_rounded,
    AssistantStatus.error => Icons.error_outline_rounded,
    AssistantStatus.idle => Icons.auto_awesome_rounded,
  };
}

class _OrbPainter extends CustomPainter {
  const _OrbPainter({
    required this.progress,
    required this.status,
    required this.soundLevel,
  });

  final double progress;
  final AssistantStatus status;
  final double soundLevel;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final gradient = AssistantTheme.gradientFor(status);
    final shader = gradient.createShader(
      Rect.fromCircle(center: center, radius: radius),
    );

    final core = Paint()
      ..shader = shader
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * (0.62 + progress * 0.04), core);

    final ringPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.22 * (1 - progress))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawCircle(center, radius * (0.58 + progress * 0.4), ringPaint);
    canvas.drawCircle(center, radius * (0.5 + progress * 0.5), ringPaint);

    final wavePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.5)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final bars = 28;
    final amplitude = status == AssistantStatus.listening
        ? 0.1 + soundLevel * 0.13
        : status == AssistantStatus.processing
            ? 0.1
            : status == AssistantStatus.speaking
                ? 0.08
                : 0.04;

    for (var i = 0; i < bars; i++) {
      final angle = (i / bars) * math.pi * 2;
      final variation = 0.5 + 0.5 * math.sin(i * 1.7 + progress * math.pi * 2);
      final length = radius * amplitude * variation;
      final inner = radius * (0.72 + progress * 0.03);
      final outer = inner + length;
      canvas.drawLine(
        center + Offset(math.cos(angle) * inner, math.sin(angle) * inner),
        center + Offset(math.cos(angle) * outer, math.sin(angle) * outer),
        wavePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _OrbPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.status != status ||
      oldDelegate.soundLevel != soundLevel;
}
