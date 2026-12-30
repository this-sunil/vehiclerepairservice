import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:vehicle_repair_service/app/theme/assistant_theme.dart';
import 'package:vehicle_repair_service/core/routes/app_routes.dart';
import 'package:vehicle_repair_service/features/conversation_history/presentation/state/conversation_history_bloc.dart';
import 'package:vehicle_repair_service/features/conversation_history/presentation/state/conversation_history_event.dart';
import 'package:vehicle_repair_service/features/conversation_history/presentation/state/conversation_history_state.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_message.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_role.dart';

class ConversationHistoryScreen extends StatefulWidget {
  const ConversationHistoryScreen({super.key});

  @override
  State<ConversationHistoryScreen> createState() =>
      _ConversationHistoryScreenState();
}

class _ConversationHistoryScreenState extends State<ConversationHistoryScreen> {
  final TextEditingController _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<ConversationHistoryBloc>().add(
      const ConversationHistoryStarted(),
    );
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AssistantTheme.darkThemeOf(context),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Conversation History'),
          actions: [
            IconButton(
              tooltip: 'Assistant',
              icon: const Icon(Icons.auto_awesome_rounded),
              onPressed: () => context.go(AppRoute.aiAssistant),
            ),
          ],
        ),
        body: BlocBuilder<ConversationHistoryBloc, ConversationHistoryState>(
          builder: (context, state) {
            final messages = state.filteredMessages;
            return LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 700;
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1040),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _search,
                                  onChanged: (value) => context
                                      .read<ConversationHistoryBloc>()
                                      .add(
                                        ConversationHistoryQueryChanged(value),
                                      ),
                                  decoration: const InputDecoration(
                                    hintText: 'Search conversations',
                                    prefixIcon: Icon(Icons.search_rounded),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton.filledTonal(
                                tooltip: 'Clear all',
                                icon: const Icon(Icons.delete_sweep_rounded),
                                onPressed: messages.isEmpty
                                    ? null
                                    : () => context
                                        .read<ConversationHistoryBloc>()
                                        .add(const ConversationHistoryCleared()),
                              ),
                            ],
                          ),
                        ),
                        if (state.errorMessage != null)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              state.errorMessage!,
                              style: const TextStyle(color: AssistantTheme.danger),
                            ),
                          ),
                        if (state.isLoading)
                          const Expanded(
                            child: Center(
                              child: CircularProgressIndicator(),
                            ),
                          )
                        else if (messages.isEmpty)
                          Expanded(
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.forum_outlined,
                                    size: 48,
                                    color: AssistantTheme.violet
                                        .withValues(alpha: 0.6),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    state.query.isEmpty
                                        ? 'No conversations yet'
                                        : 'No matches for “${state.query}”',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          Expanded(
                            child: wide
                                ? GridView.builder(
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      8,
                                      16,
                                      20,
                                    ),
                                    gridDelegate:
                                        const SliverGridDelegateWithMaxCrossAxisExtent(
                                      maxCrossAxisExtent: 420,
                                      mainAxisSpacing: 12,
                                      crossAxisSpacing: 12,
                                      childAspectRatio: 3.1,
                                    ),
                                    itemCount: messages.length,
                                    itemBuilder: (context, index) =>
                                        _HistoryCard(message: messages[index]),
                                  )
                                : ListView.builder(
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      8,
                                      16,
                                      20,
                                    ),
                                    itemCount: messages.length,
                                    itemBuilder: (context, index) =>
                                        _HistoryCard(message: messages[index]),
                                  ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.message});

  final AssistantMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == AssistantRole.user;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 5),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: (isUser ? AssistantTheme.violet : AssistantTheme.cyan)
              .withValues(alpha: 0.2),
          child: Icon(
            isUser ? Icons.person_rounded : Icons.auto_awesome_rounded,
            size: 18,
          ),
        ),
        title: Text(
          message.content,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          DateFormat.yMMMd().add_Hm().format(message.createdAt.toLocal()),
          style: const TextStyle(fontSize: 11),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Continue from here',
              icon: const Icon(Icons.replay_rounded),
              onPressed: () =>
                  context.go(AppRoute.aiAssistant, extra: message.content),
            ),
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () => context.read<ConversationHistoryBloc>().add(
                ConversationHistoryMessageDeleted(message),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
