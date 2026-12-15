import 'dart:developer';

import 'package:material_ui/material_ui.dart' hide LoadingIndicator;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:vehicle_repair_service/shared/widgets/no_data_found_screen.dart';

import 'package:vehicle_repair_service/features/notification/presentation/state/notification_bloc.dart';
import 'package:vehicle_repair_service/core/services/api_utils.dart';
import 'package:vehicle_repair_service/shared/widgets/custom_helper.dart';
import 'package:vehicle_repair_service/shared/widgets/loading_indicator.dart';
import 'package:vehicle_repair_service/shared/widgets/translate_text.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen>
    with CustomHelperMixin {
  final ScrollController _scrollController = ScrollController();
  final DateFormat _dateFormat = DateFormat('dd MMM yyyy, hh:mm a');

  int _currentPage = 1;
  bool _requestInFlight = false;

  void _scrollListener() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels < position.maxScrollExtent - 200) return;

    final state = context.read<NotificationBloc>().state;
    if (_requestInFlight ||
        state.status != NotificationStatus.completed ||
        !state.hasMore) {
      return;
    }

    _requestInFlight = true;
    _currentPage++;
    log('Page=>$_currentPage');
    context.read<NotificationBloc>().add(
      FetchNotificationEvent(page: _currentPage),
    );
  }

  @override
  void initState() {
    super.initState();
    _requestInFlight = true;
    context.read<NotificationBloc>().add(
      FetchNotificationEvent(page: _currentPage),
    );
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: TranslateText("Notification")),
      body: BlocConsumer<NotificationBloc, NotificationState>(
        listener: (context, state) {
          if (state.status == NotificationStatus.completed ||
              state.status == NotificationStatus.error) {
            _requestInFlight = false;
          }
        },
        builder: (context, state) {
          switch (state.status) {
            case NotificationStatus.completed:
              final model = state.model ?? [];
              if (model.isEmpty) {
                return NoDataFoundScreen(
                  message: 'No notifications found',
                  buttonText: 'Retry',
                  onRetry: () {
                    _requestInFlight = true;
                    _currentPage = 1;
                    context.read<NotificationBloc>().add(
                      FetchNotificationEvent(page: _currentPage),
                    );
                  },
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  _currentPage = 1;
                  _requestInFlight = true;
                  context.read<NotificationBloc>().add(
                    FetchNotificationEvent(page: _currentPage),
                  );
                },
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(12),
                      itemCount: model.length + (state.hasMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index >= model.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: LoadingIndicator(),
                          );
                        }

                        final item = model[index];
                        final photoUrl = imageUrl(item.photo);
                        return Card(
                          clipBehavior: Clip.antiAlias,
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (photoUrl != null)
                                AspectRatio(
                                  aspectRatio: 16 / 9,
                                  child: Image.network(
                                    photoUrl,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    errorBuilder: (
                                      context,
                                      error,
                                      stackTrace,
                                    ) => const SizedBox.shrink(),
                                  ),
                                ),
                              Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title ?? '',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      item.description ?? '',
                                      style: const TextStyle(fontSize: 13),
                                      textAlign: TextAlign.start,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      item.createdAt == null
                                          ? ''
                                          : _dateFormat.format(item.createdAt!),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              );
            case NotificationStatus.loading:
              return LoadingIndicator();
            case NotificationStatus.error:
              return NoDataFoundScreen(
                message: '${state.msg}',
                buttonText: 'Retry',
                onRetry: () {
                  _requestInFlight = true;
                  context.read<NotificationBloc>().add(
                    FetchNotificationEvent(page: _currentPage),
                  );
                },
              );
            default:
              return SizedBox.shrink();
          }
        },
      ),
    );
  }
}
