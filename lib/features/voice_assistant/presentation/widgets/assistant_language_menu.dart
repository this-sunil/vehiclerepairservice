import 'package:material_ui/material_ui.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_language.dart';

class AssistantLanguageMenu extends StatelessWidget {
  const AssistantLanguageMenu({
    required this.current,
    required this.onChanged,
    super.key,
  });

  final AssistantLanguage current;
  final ValueChanged<AssistantLanguage> onChanged;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<AssistantLanguage>(
      initialValue: current,
      onSelected: onChanged,
      icon: const Icon(Icons.language),
      tooltip: 'Conversation language',
      itemBuilder: (context) => [
        for (final language in AssistantLanguage.values)
          PopupMenuItem<AssistantLanguage>(
            value: language,
            child: Row(
              children: [
                Icon(
                  language == current
                      ? Icons.check_circle
                      : Icons.circle_outlined,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Text(language.label),
              ],
            ),
          ),
      ],
    );
  }
}
