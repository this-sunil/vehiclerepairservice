import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vehicle_repair_service/app/theme/assistant_theme.dart';
import 'package:vehicle_repair_service/core/bloc/theme/theme_bloc.dart';
import 'package:vehicle_repair_service/core/routes/app_routes.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_language.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_preferences.dart';
import 'package:vehicle_repair_service/features/voice_assistant/presentation/state/assistant_bloc.dart';
import 'package:vehicle_repair_service/features/voice_assistant/presentation/state/assistant_event.dart';
import 'package:vehicle_repair_service/features/voice_assistant/presentation/state/assistant_state.dart';

class AssistantSettingsScreen extends StatelessWidget {
  const AssistantSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AssistantTheme.darkThemeOf(context),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Assistant Settings'),
          actions: [
            IconButton(
              tooltip: 'Connection status',
              icon: const Icon(Icons.sensors_rounded),
              onPressed: () => context.go(AppRoute.assistantStatus),
            ),
          ],
        ),
        body: BlocBuilder<AssistantBloc, AssistantState>(
          builder: (context, state) {
            final bloc = context.read<AssistantBloc>();
            final preferences = state.preferences;
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
                  children: [
                    _Section(
                      title: 'Conversation',
                      children: [
                        _SettingTile(
                          icon: Icons.language_rounded,
                          title: 'Language',
                          subtitle:
                              'Applies to AI replies, speech input, and speech output.',
                          child: DropdownButton<AssistantLanguage>(
                            value: preferences.language,
                            dropdownColor: AssistantTheme.surfaceHigh,
                            onChanged: (value) {
                              if (value == null) return;
                              bloc.add(
                                AssistantPreferencesUpdated(
                                  preferences.copyWith(language: value),
                                ),
                              );
                            },
                            items: [
                              for (final language in AssistantLanguage.values)
                                DropdownMenuItem(
                                  value: language,
                                  child: Text(language.label),
                                ),
                            ],
                          ),
                        ),
                        _SettingTile(
                          icon: Icons.psychology_rounded,
                          title: 'Personality',
                          subtitle: 'Changes the assistant system instructions.',
                          child: DropdownButton<AssistantPersonality>(
                            value: preferences.personality,
                            dropdownColor: AssistantTheme.surfaceHigh,
                            onChanged: (value) {
                              if (value == null) return;
                              bloc.add(
                                AssistantPreferencesUpdated(
                                  preferences.copyWith(personality: value),
                                ),
                              );
                            },
                            items: [
                              for (final personality
                                  in AssistantPersonality.values)
                                DropdownMenuItem(
                                  value: personality,
                                  child: Text(personality.label),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    _Section(
                      title: 'Voice',
                      children: [
                        _SliderTile(
                          icon: Icons.speed_rounded,
                          title: 'Speech rate',
                          value: preferences.speechRate,
                          min: AssistantPreferences.minSpeechRate,
                          max: AssistantPreferences.maxSpeechRate,
                          onChanged: (value) => bloc.add(
                            AssistantPreferencesUpdated(
                              preferences.copyWith(speechRate: value),
                            ),
                          ),
                        ),
                        _SliderTile(
                          icon: Icons.graphic_eq_rounded,
                          title: 'Voice pitch',
                          value: preferences.speechPitch,
                          min: AssistantPreferences.minSpeechPitch,
                          max: AssistantPreferences.maxSpeechPitch,
                          onChanged: (value) => bloc.add(
                            AssistantPreferencesUpdated(
                              preferences.copyWith(speechPitch: value),
                            ),
                          ),
                        ),
                      ],
                    ),
                    _Section(
                      title: 'Appearance & data',
                      children: [
                        BlocBuilder<ThemeBloc, ThemeState>(
                          builder: (context, theme) {
                            return SwitchListTile(
                              secondary: const Icon(Icons.dark_mode_rounded),
                              title: const Text('Dark theme'),
                              subtitle: const Text(
                                'Assistant screens are always dark-first.',
                              ),
                              value: theme.isDark,
                              onChanged: (_) => context.read<ThemeBloc>().add(
                                ToggleThemeEvent(),
                              ),
                            );
                          },
                        ),
                        ListTile(
                          leading: const Icon(Icons.delete_forever_rounded),
                          title: const Text('Clear conversation history'),
                          subtitle: const Text(
                            'Removes all on-device assistant messages.',
                          ),
                          onTap: () => bloc.add(
                            const AssistantConversationCleared(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Text(
              title.toUpperCase(),
              style: const TextStyle(
                fontSize: 11,
                letterSpacing: 1.4,
                color: AssistantTheme.cyan,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Card(child: Column(children: children)),
        ],
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: SizedBox(width: 130, child: child),
    );
  }
}

class _SliderTile extends StatelessWidget {
  const _SliderTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Slider(
        value: value.clamp(min, max).toDouble(),
        min: min,
        max: max,
        divisions: 10,
        label: value.toStringAsFixed(2),
        onChanged: onChanged,
      ),
    );
  }
}
