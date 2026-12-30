import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vehicle_repair_service/app/theme/assistant_theme.dart';
import 'package:vehicle_repair_service/core/routes/app_routes.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_connection_snapshot.dart';
import 'package:vehicle_repair_service/features/voice_assistant/presentation/state/connection_status_bloc.dart';
import 'package:vehicle_repair_service/features/voice_assistant/presentation/state/connection_status_event.dart';
import 'package:vehicle_repair_service/features/voice_assistant/presentation/state/connection_status_state.dart';

class ConnectionStatusScreen extends StatefulWidget {
  const ConnectionStatusScreen({super.key});

  @override
  State<ConnectionStatusScreen> createState() => _ConnectionStatusScreenState();
}

class _ConnectionStatusScreenState extends State<ConnectionStatusScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ConnectionStatusBloc>().add(
      const ConnectionStatusStarted(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AssistantTheme.darkThemeOf(context),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('API & Connection Status'),
          actions: [
            IconButton(
              tooltip: 'Refresh',
              icon: const Icon(Icons.refresh_rounded),
              onPressed: () => context.read<ConnectionStatusBloc>().add(
                const ConnectionStatusRefreshed(),
              ),
            ),
          ],
        ),
        body: BlocBuilder<ConnectionStatusBloc, ConnectionStatusState>(
          builder: (context, state) {
            if (state.isLoading && state.snapshot == null) {
              return const Center(child: CircularProgressIndicator());
            }
            final snapshot = state.snapshot;
            if (snapshot == null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    state.errorMessage ?? 'Connection state is unavailable.',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }

            final health = snapshot.health;
            final color = switch (health) {
              ConnectionHealth.healthy => AssistantTheme.mint,
              ConnectionHealth.degraded => AssistantTheme.amber,
              ConnectionHealth.failed => AssistantTheme.danger,
              ConnectionHealth.unknown => AssistantTheme.cyan,
            };

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
                  children: [
                    _HeroCard(snapshot: snapshot, color: color),
                    if (state.errorMessage != null)
                      _IssueCard(message: state.errorMessage!),
                    _StatusGrid(snapshot: snapshot),
                    const SizedBox(height: 10),
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.lock_outline_rounded),
                        title: const Text('Credential handling'),
                        subtitle: const Text(
                          'No API keys, App Check tokens, or credentials are '
                          'stored or displayed by this app.',
                        ),
                        trailing: TextButton(
                          onPressed: () => context.go(AppRoute.assistantSettings),
                          child: const Text('Settings'),
                        ),
                      ),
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

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.snapshot, required this.color});

  final AssistantConnectionSnapshot snapshot;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 12),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'AI transport: ${snapshot.health.label}',
                  style: TextStyle(color: color, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              snapshot.aiBackend,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Model ${snapshot.modelName} · Project ${snapshot.firebaseProjectId}',
              style: const TextStyle(color: Colors.white60, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _IssueCard extends StatelessWidget {
  const _IssueCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AssistantTheme.danger.withValues(alpha: 0.12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.warning_amber_rounded,
                color: AssistantTheme.danger),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }
}

class _StatusGrid extends StatelessWidget {
  const _StatusGrid({required this.snapshot});

  final AssistantConnectionSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final items = <_StatusItem>[
      _StatusItem(
        icon: Icons.cloud_done_rounded,
        label: 'Firebase',
        value: snapshot.firebaseInitialized ? 'Initialized' : 'Not initialized',
        healthy: snapshot.firebaseInitialized,
      ),
      _StatusItem(
        icon: Icons.verified_user_rounded,
        label: 'AI Ready',
        value: snapshot.usesBaseFirebaseConfig ? 'Ready' : 'Config issue',
        healthy: snapshot.usesBaseFirebaseConfig,
      ),
      _StatusItem(
        icon: Icons.android_rounded,
        label: 'Android provider',
        value: snapshot.androidProvider,
        healthy: snapshot.androidProvider != 'none',
      ),
      _StatusItem(
        icon: Icons.apple_rounded,
        label: 'iOS provider',
        value: snapshot.appleProvider,
        healthy: snapshot.appleProvider != 'none',
      ),
      _StatusItem(
        icon: Icons.mic_rounded,
        label: 'Microphone',
        value: snapshot.microphoneGranted ? 'Granted' : 'Not granted',
        healthy: snapshot.microphoneGranted,
      ),
      _StatusItem(
        icon: Icons.record_voice_over_rounded,
        label: 'Speech recognition',
        value: snapshot.speechAvailable ? 'Available' : 'Unavailable',
        healthy: snapshot.speechAvailable,
      ),
      _StatusItem(
        icon: Icons.volume_up_rounded,
        label: 'Speech output',
        value: snapshot.ttsAvailable ? 'Available' : 'Unavailable',
        healthy: snapshot.ttsAvailable,
      ),
      _StatusItem(
        icon: Icons.local_florist_rounded,
        label: 'Build flavor',
        value: snapshot.flavor,
        healthy: snapshot.configurationIssue == null,
      ),
      _StatusItem(
        icon: Icons.settings_applications_rounded,
        label: 'Firebase config',
        value: snapshot.usesBaseFirebaseConfig
            ? 'Base registration'
            : 'Flavor registration',
        healthy: !snapshot.usesBaseFirebaseConfig,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 640 ? 2 : 1;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: columns == 2 ? 4.2 : 5.2,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) => _StatusTile(item: items[index]),
        );
      },
    );
  }
}

class _StatusItem {
  const _StatusItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.healthy,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool healthy;
}

class _StatusTile extends StatelessWidget {
  const _StatusTile({required this.item});

  final _StatusItem item;

  @override
  Widget build(BuildContext context) {
    final color = item.healthy ? AssistantTheme.mint : AssistantTheme.amber;
    return Card(
      child: ListTile(
        leading: Icon(item.icon, color: color),
        title: Text(item.label, style: const TextStyle(fontSize: 12)),
        subtitle: Text(
          item.value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: color, fontSize: 12),
        ),
      ),
    );
  }
}
