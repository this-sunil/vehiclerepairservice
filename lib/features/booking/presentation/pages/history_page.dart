import 'dart:developer';

import 'package:vehicle_repair_service/shared/widgets/no_data_found_screen.dart';

import 'package:vehicle_repair_service/features/booking/presentation/state/book_bloc.dart';
import 'package:vehicle_repair_service/core/routes/app_routes.dart';
import 'package:vehicle_repair_service/core/services/api_utils.dart';
import 'package:vehicle_repair_service/shared/widgets/custom_helper.dart';

import 'package:material_ui/material_ui.dart' hide LoadingIndicator;
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:vehicle_repair_service/shared/widgets/loading_indicator.dart';
import 'package:vehicle_repair_service/shared/widgets/translate_text.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> with CustomHelperMixin {
  late ScrollController _scrollController;
  late int page;

  void _onScroll() {
    final bloc = context.read<BookBloc>();
    final state = bloc.state;

    if (_scrollController.position.pixels ==
            _scrollController.position.maxScrollExtent &&
        state.hasMore == true) {
      page++;
      log('Pagination Page => $page');
      bloc.add(FetchSlotHistoryEvent(page: page));
    }
  }

  @override
  void initState() {
    page = 1;
    log("Pages=>$page");
    context.read<BookBloc>().add(FetchSlotHistoryEvent(page: page));
    _scrollController = ScrollController();
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    // TODO: implement dispose
    page = 0;
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<BookBloc, BookState>(
        builder: (context, state) {
          switch (state.status) {
            case BookStatus.loading:
              return LoadingIndicator();
            case BookStatus.error:
              return NoDataFoundScreen(
                message: "${state.msg}",
                onRetry: () {
                  context.read<BookBloc>().add(
                    FetchSlotHistoryEvent(page: page),
                  );
                },
                buttonText: "Retry",
              );
            case BookStatus.completed:
              final items = state.model ?? [];
              if (items.isEmpty) {
                return NoDataFoundScreen(
                  message: 'No booking history found',
                  onRetry: () {
                    page = 1;
                    context.read<BookBloc>().add(
                      FetchSlotHistoryEvent(page: page),
                    );
                  },
                  buttonText: "Retry",
                );
              }
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(12),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final photoUrl = imageUrl(item.vehiclePhoto);
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          onTap: () {
                            context.push(
                              AppRoute.historyViews,
                              extra: (
                                bookId: item.bookId ?? 0,
                                vehicleName: item.vehicleName ?? '',
                                registrationNo: item.registrationNo ?? '',
                                vehiclePhoto: item.vehiclePhoto ?? '',
                                vehicleType: item.vehicleType ?? '',
                                slotDate: item.slotDate ?? '',
                                slotTime: item.slotTime ?? '',
                                serviceName: item.serviceName ?? '',
                              ),
                            );
                          },
                          leading: Hero(
                            tag: item.bookId.toString(),
                            child: CircleAvatar(
                              maxRadius: 28,
                              backgroundImage: photoUrl == null
                                  ? AssetImage(splashIcon)
                                  : NetworkImage(photoUrl),
                            ),
                          ),
                          title: TranslateText(item.vehicleName ?? ''),
                          subtitle: Text(
                            '${item.slotDate ?? ''}, ${item.slotTime ?? ''}',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                        ),
                      );
                    },
                  ),
                ),
              );
            default:
              return Container();
          }
        },
      ),
    );
  }
}
