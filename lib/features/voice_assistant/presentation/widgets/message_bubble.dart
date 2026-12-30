import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:vehicle_repair_service/app/theme/assistant_theme.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_message.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_role.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({required this.message, super.key});

  final AssistantMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == AssistantRole.user;
    final accent = isUser ? AssistantTheme.violet : AssistantTheme.cyan;
    final maxWidth = MediaQuery.sizeOf(context).width < 600
        ? 0.86
        : 0.72;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * maxWidth),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.fromLTRB(14, 11, 14, 9),
          decoration: BoxDecoration(
            color: isUser
                ? AssistantTheme.violet.withValues(alpha: 0.18)
                : Colors.white.withValues(alpha: 0.055),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(20),
              topRight: const Radius.circular(20),
              bottomLeft: Radius.circular(isUser ? 20 : 6),
              bottomRight: Radius.circular(isUser ? 6 : 20),
            ),
            border: Border.all(
              color: accent.withValues(alpha: isUser ? 0.35 : 0.16),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isUser ? Icons.person_rounded : Icons.auto_awesome_rounded,
                    size: 14,
                    color: accent,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isUser ? 'You' : 'Aura',
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 1.1,
                      color: accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              SelectableText(
                message.content,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14.5,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.bottomRight,
                child: Text(
                  DateFormat.Hm().format(message.createdAt.toLocal()),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.4),
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
