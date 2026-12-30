import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vehicle_repair_service/app/theme/assistant_theme.dart';
import 'package:vehicle_repair_service/core/routes/app_routes.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_language.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_status.dart';
import 'package:vehicle_repair_service/features/voice_assistant/presentation/state/assistant_bloc.dart';
import 'package:vehicle_repair_service/features/voice_assistant/presentation/state/assistant_event.dart';
import 'package:vehicle_repair_service/features/voice_assistant/presentation/state/assistant_state.dart';
import 'package:vehicle_repair_service/features/voice_assistant/presentation/widgets/assistant_language_menu.dart';
import 'package:vehicle_repair_service/features/voice_assistant/presentation/widgets/assistant_orb.dart';
import 'package:vehicle_repair_service/features/voice_assistant/presentation/widgets/assistant_waveform.dart';
import 'package:vehicle_repair_service/features/voice_assistant/presentation/widgets/message_bubble.dart';

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({this.initialPrompt, super.key});

  final String? initialPrompt;

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final TextEditingController _inputController = TextEditingController();
  String? _shownError;

  @override
  void initState() {
    super.initState();
    final bloc = context.read<AssistantBloc>();
    bloc.add(const AssistantStarted());
    final prompt = widget.initialPrompt?.trim();
    if (prompt != null && prompt.isNotEmpty) {
      bloc.add(AssistantResumeRequested(prompt));
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _submitText() {
    final text = _inputController.text;
    if (text.trim().isEmpty) return;
    _inputController.clear();
    context.read<AssistantBloc>().add(AssistantTextSubmitted(text));
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AssistantTheme.darkThemeOf(context),
      child: Scaffold(
        appBar: AppBar(
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('AI Assistant'),
              Text(
                'AURA · FIREBASE GEMINI',
                style: TextStyle(fontSize: 10, letterSpacing: 1.6),
              ),
            ],
          ),
          actions: [
            BlocSelector<AssistantBloc, AssistantState, AssistantLanguage>(
              selector: (state) => state.language,
              builder: (context, language) {
                return AssistantLanguageMenu(
                  current: language,
                  onChanged: (value) => context.read<AssistantBloc>().add(
                    AssistantLanguageChanged(value),
                  ),
                );
              },
            ),
            IconButton(
              tooltip: 'Conversation history',
              icon: const Icon(Icons.history_rounded),
              onPressed: () => context.go(AppRoute.assistantHistory),
            ),
            IconButton(
              tooltip: 'Assistant settings',
              icon: const Icon(Icons.tune_rounded),
              onPressed: () => context.go(AppRoute.assistantSettings),
            ),
            IconButton(
              tooltip: 'Connection status',
              icon: const Icon(Icons.sensors_rounded),
              onPressed: () => context.go(AppRoute.assistantStatus),
            ),
          ],
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: BlocConsumer<AssistantBloc, AssistantState>(
                  listener: (context, state) {
                    final error = state.errorMessage;
                    if (error == null ||
                        state.status != AssistantStatus.error ||
                        error == _shownError) {
                      return;
                    }
                    _shownError = error;
                    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                      SnackBar(
                        content: Text(error),
                        duration: const Duration(seconds: 5),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  builder: (context, state) {
                    if (state.status != AssistantStatus.error) {
                      _shownError = null;
                    }
                    final wide = constraints.maxWidth >= 860;
                    if (wide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: 320,
                            child: _ControlPanel(
                              state: state,
                              compact: false,
                              controller: _inputController,
                              onSubmit: _submitText,
                            ),
                          ),
                          const VerticalDivider(width: 1),
                          Expanded(
                            child: _ConversationPanel(state: state),
                          ),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        _ControlPanel(
                          state: state,
                          compact: constraints.maxWidth < 420,
                          controller: _inputController,
                          onSubmit: _submitText,
                        ),
                        Expanded(child: _ConversationPanel(state: state)),
                      ],
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ControlPanel extends StatelessWidget {
  const _ControlPanel({
    required this.state,
    required this.compact,
    required this.controller,
    required this.onSubmit,
  });

  final AssistantState state;
  final bool compact;
  final TextEditingController controller;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bloc = context.read<AssistantBloc>();

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AssistantTheme.surface.withValues(alpha: 0.95),
            AssistantTheme.background,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: compact ? 16 : 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 18),
              AssistantOrb(
                status: state.status,
                soundLevel: state.soundLevel,
                size: compact ? 108 : 132,
              ),
              const SizedBox(height: 10),
              Text(
                state.status.label,
                style: TextStyle(
                  color: AssistantTheme.accentFor(state.status),
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Firebase AI Logic · Gemini Developer API',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: scheme.onSurface.withValues(alpha: 0.55),
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 8),
              AssistantWaveform(
                status: state.status,
                level: state.soundLevel,
                height: compact ? 26 : 34,
              ),
              if (state.liveTranscript.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    state.liveTranscript,
                    maxLines: 3,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AssistantTheme.cyan,
                      fontStyle: FontStyle.italic,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              if (state.errorMessage != null)
                MessageBar(
                  message: state.errorMessage!,
                  onRetry: () =>
                      bloc.add(const AssistantRetryRequested()),
                ),
              const SizedBox(height: 12),
              _InputBar(
                state: state,
                controller: controller,
                onSubmit: onSubmit,
                compact: compact,
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar({
    required this.state,
    required this.controller,
    required this.onSubmit,
    required this.compact,
  });

  final AssistantState state;
  final TextEditingController controller;
  final VoidCallback onSubmit;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AssistantBloc>();
    return Row(
      children: [
        Expanded(
          child: TextField(
            enabled: !state.isBusy,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => onSubmit(),
            controller: controller,
            decoration: const InputDecoration(
              hintText: 'Ask about a repair…',
              prefixIcon: Icon(Icons.chat_bubble_outline_rounded),
            ),
          ),
        ),
        const SizedBox(width: 8),
        FloatingActionButton(
          heroTag: 'assistant-mic',
          mini: true,
          onPressed: state.isBusy
              ? null
              : () => bloc.add(
                  state.isListening
                      ? const AssistantStopListening()
                      : const AssistantStartListening(),
                ),
          backgroundColor: state.isListening
              ? AssistantTheme.danger
              : AssistantTheme.violet,
          child: Icon(
            state.isListening ? Icons.stop_rounded : Icons.mic_rounded,
          ),
        ),
        if (!compact) const SizedBox(width: 6),
        if (!compact)
          FloatingActionButton(
            heroTag: 'assistant-send',
            mini: true,
            onPressed: state.isBusy ? null : onSubmit,
            backgroundColor: AssistantTheme.indigo,
            child: const Icon(Icons.send_rounded),
          ),
        if (state.isBusy)
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: FloatingActionButton(
              heroTag: 'assistant-stop',
              mini: true,
              onPressed: () => bloc.add(const AssistantStopRequested()),
              backgroundColor: AssistantTheme.danger,
              child: const Icon(Icons.close_rounded),
            ),
          ),
      ],
    );
  }

}

class _ConversationPanel extends StatelessWidget {
  const _ConversationPanel({required this.state});

  final AssistantState state;

  @override
  Widget build(BuildContext context) {
    final hasPartial = state.partialResponse.isNotEmpty;
    return DecoratedBox(
      decoration: const BoxDecoration(color: Color(0x0A0B12)),
      child: ListView.builder(
        reverse: true,
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
        itemCount: state.messages.length + (hasPartial ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == 0 && hasPartial) {
            return _PartialBubble(text: state.partialResponse);
          }
          final messageIndex = index - (hasPartial ? 1 : 0);
          return MessageBubble(
            message: state.messages[state.messages.length - 1 - messageIndex],
          );
        },
      ),
    );
  }
}

class _PartialBubble extends StatelessWidget {
  const _PartialBubble({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: AssistantTheme.cyan.withValues(alpha: 0.12),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
            bottomRight: Radius.circular(20),
            bottomLeft: Radius.circular(6),
          ),
          border: Border.all(color: AssistantTheme.cyan.withValues(alpha: 0.25)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 13,
              height: 13,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                text,
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MessageBar extends StatelessWidget {
  const MessageBar({required this.message, this.onRetry, super.key});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AssistantTheme.danger.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AssistantTheme.danger.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: AssistantTheme.danger, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Colors.white, fontSize: 11.5),
            ),
          ),
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
        ],
      ),
    );
  }
}
