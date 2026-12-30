import 'package:material_ui/material_ui.dart';
import 'package:vehicle_repair_service/app/theme/assistant_theme.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_status.dart';

class AssistantWaveform extends StatelessWidget {
  const AssistantWaveform({
    required this.status,
    this.level = 0,
    this.height = 34,
    super.key,
  });

  final AssistantStatus status;
  final double level;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: CustomPaint(
        painter: _WaveformPainter(
          status: status,
          level: level.clamp(0, 1).toDouble(),
          accent: AssistantTheme.accentFor(status),
        ),
      ),
    );
  }
}

class _WaveformPainter extends CustomPainter {
  const _WaveformPainter({
    required this.status,
    required this.level,
    required this.accent,
  });

  final AssistantStatus status;
  final double level;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final count = 34;
    final spacing = size.width / count;
    final base = status == AssistantStatus.idle ? 0.12 : 0.2 + level * 0.8;
    final paint = Paint()
      ..color = accent.withValues(alpha: 0.75)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < count; i++) {
      final normalized = 0.35 + 0.65 * (0.5 + 0.5 * _wave(i));
      final barHeight = size.height * base * normalized;
      final x = spacing * (i + 0.5);
      canvas.drawLine(
        Offset(x, (size.height - barHeight) / 2),
        Offset(x, (size.height + barHeight) / 2),
        paint,
      );
    }
  }

  double _wave(int index) {
    return switch (status) {
      AssistantStatus.listening => (index % 5) / 4,
      AssistantStatus.processing => (index % 3) / 2,
      AssistantStatus.speaking => (index % 7) / 6,
      AssistantStatus.error => index.isEven ? 1 : -1,
      AssistantStatus.idle => (index % 2 == 0 ? 1 : -1) * 0.3,
    };
  }

  @override
  bool shouldRepaint(covariant _WaveformPainter oldDelegate) =>
      oldDelegate.status != status ||
      oldDelegate.level != level ||
      oldDelegate.accent != accent;
}
