import 'package:material_ui/material_ui.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_status.dart';

class AssistantTheme {
  const AssistantTheme._();

  static const Color background = Color(0xFF08090F);
  static const Color surface = Color(0xFF121421);
  static const Color surfaceHigh = Color(0xFF1B1E30);
  static const Color violet = Color(0xFF8B5CF6);
  static const Color indigo = Color(0xFF6366F1);
  static const Color cyan = Color(0xFF22D3EE);
  static const Color mint = Color(0xFF34D399);
  static const Color amber = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFFB7185);

  static const LinearGradient idleGradient = LinearGradient(
    colors: [violet, indigo, cyan],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient listeningGradient = LinearGradient(
    colors: [cyan, Color(0xFF3B82F6), indigo],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient processingGradient = LinearGradient(
    colors: [violet, Color(0xFFEC4899), amber],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient speakingGradient = LinearGradient(
    colors: [mint, cyan, Color(0xFF14B8A6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient errorGradient = LinearGradient(
    colors: [danger, amber],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient gradientFor(AssistantStatus status) => switch (status) {
    AssistantStatus.listening => listeningGradient,
    AssistantStatus.processing => processingGradient,
    AssistantStatus.speaking => speakingGradient,
    AssistantStatus.error => errorGradient,
    AssistantStatus.idle => idleGradient,
  };

  static Color accentFor(AssistantStatus status) =>
      gradientFor(status).colors.first;

  /// Dark-first theme used by every assistant screen regardless of the app's
  /// global light/dark setting.
  static ThemeData darkThemeOf(BuildContext context) {
    final base = Theme.of(context);
    final scheme = ColorScheme.fromSeed(
      seedColor: violet,
      brightness: Brightness.dark,
      surface: surface,
      primary: violet,
      secondary: cyan,
      tertiary: indigo,
      error: danger,
    ).copyWith(
      onPrimary: Colors.white,
      primaryContainer: surfaceHigh,
      onPrimaryContainer: Colors.white,
      secondaryContainer: const Color(0xFF12313B),
      onSecondaryContainer: const Color(0xFFB7F4FF),
      surfaceContainerHighest: surfaceHigh,
    );

    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xEA08090F),
        surfaceTintColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceHigh,
        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.45)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: violet, width: 1.5),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: violet,
        thumbColor: Colors.white,
        inactiveTrackColor: Colors.white.withValues(alpha: 0.16),
      ),
      textTheme: base.textTheme.apply(
        bodyColor: Colors.white,
        displayColor: Colors.white,
      ),
    );
  }
}
