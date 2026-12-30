import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart' hide LoadingIndicator;

import 'package:vehicle_repair_service/features/service/presentation/state/service_bloc.dart';
import 'package:vehicle_repair_service/core/routes/app_routes.dart';
import 'package:vehicle_repair_service/core/services/api_utils.dart';
import 'package:vehicle_repair_service/shared/widgets/custom_helper.dart';
import 'package:vehicle_repair_service/shared/widgets/loading_indicator.dart';
import 'package:vehicle_repair_service/shared/widgets/no_data_found_screen.dart';
import 'package:vehicle_repair_service/shared/widgets/translate_text.dart';

class ServicePageFeature extends StatefulWidget {
  const ServicePageFeature({super.key});

  @override
  State<ServicePageFeature> createState() => _ServicePageFeatureState();
}

class _ServicePageFeatureState extends State<ServicePageFeature>
    with SingleTickerProviderStateMixin, CustomHelperMixin {
  late AnimationController _controller;
  late Animation<Offset> _animation;
  late int page;
  late ScrollController scrollController;

  void _onScroll() {
    if (!scrollController.hasClients) return;
    final position = scrollController.position;
    if (position.pixels < position.maxScrollExtent - 200) return;

    final state = context.read<ServiceBloc>().state;
    if (state.status != ServiceStatus.completed || state.hasMore != true) {
      return;
    }

    page++;
    context.read<ServiceBloc>().add(FetchServiceEvent(page: page));
  }

  @override
  void initState() {
    super.initState();
    page = 1;
    context.read<ServiceBloc>().add(FetchServiceEvent(page: page));

    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 2),
    );
    _animation = Tween<Offset>(begin: Offset(0.0, 1.0), end: .zero).animate(
      CurvedAnimation(parent: _controller, curve: Curves.fastOutSlowIn),
    );
    _controller.forward();
    scrollController = ScrollController();
    scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _controller.dispose();
    scrollController.removeListener(_onScroll);
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: TranslateText('Vehicle Service')),
      body: BlocBuilder<ServiceBloc, ServiceState>(
        builder: (context, state) {
          switch (state.status) {
            case ServiceStatus.loading:
              return LoadingIndicator();
            case ServiceStatus.completed:
              final productItem = state.result ?? [];
              if (productItem.isEmpty) {
                return NoDataFoundScreen(
                  message: 'No services found',
                  buttonText: 'Retry',
                  onRetry: () {
                    page = 1;
                    context.read<ServiceBloc>().add(
                      FetchServiceEvent(page: page),
                    );
                  },
                );
              }
              return AnimatedBuilder(
                animation: _animation,
                builder: (context, child) {
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      final crossAxisCount = width >= 1100
                          ? 5
                          : width >= 800
                          ? 4
                          : width >= 600
                          ? 3
                          : 2;
                      return GridView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.all(8),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          childAspectRatio: 0.9,
                        ),
                        itemCount:
                            productItem.length +
                            (state.hasMore == true ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index >= productItem.length) {
                            return const Padding(
                              padding: EdgeInsets.all(12),
                              child: LoadingIndicator(),
                            );
                          }

                          final items = productItem[index];
                          final photoUrl = imageUrl(items.photo);
                          return GestureDetector(
                            onTap: () {
                              context.push(
                                AppRoute.vehicleCategory,
                                extra: (
                                  serviceId: items.id?.toString() ?? '',
                                  serviceName: items.title ?? '',
                                ),
                              );
                            },
                            child: AnimatedSlide(
                              duration: Duration(seconds: index),
                              offset: Offset(
                                _animation.value.dx,
                                _animation.value.dy,
                              ),
                              child: Card(
                                child: Column(
                                  mainAxisAlignment: .spaceAround,
                                  crossAxisAlignment: .center,
                                  children: [
                                    CircleAvatar(
                                      maxRadius: 60,
                                      backgroundColor: Colors.amber,
                                      backgroundImage: photoUrl == null
                                          ? AssetImage(splashIcon)
                                          : NetworkImage(photoUrl),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.all(8),
                                      child: TranslateText(
                                        items.title.toString(),
                                        textAlign: .center,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: .w900,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              );
            case ServiceStatus.error:
              return NoDataFoundScreen(
                message: '${state.msg}',
                buttonText: 'Retry',
                onRetry: () {
                  page = 1;
                  context.read<ServiceBloc>().add(
                    FetchServiceEvent(page: page),
                  );
                },
              );
            default:
              return SizedBox();
          }
        },
      ),
    );
  }
}
