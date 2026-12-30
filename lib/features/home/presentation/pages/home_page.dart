import 'dart:async';

import 'package:heroicons/heroicons.dart';
import 'package:vehicle_repair_service/shared/widgets/no_data_found_screen.dart';

import 'package:vehicle_repair_service/features/category/presentation/state/category_bloc.dart';
import 'package:vehicle_repair_service/features/service/presentation/state/service_bloc.dart';
import 'package:vehicle_repair_service/core/routes/app_routes.dart';
import 'package:vehicle_repair_service/core/services/api_utils.dart';
import 'package:vehicle_repair_service/shared/widgets/custom_helper.dart';
import 'package:vehicle_repair_service/shared/widgets/custom_input_text.dart';

import 'package:material_ui/material_ui.dart' hide LoadingIndicator;
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:vehicle_repair_service/shared/widgets/loading_indicator.dart';
import 'package:vehicle_repair_service/shared/widgets/translate_text.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with TickerProviderStateMixin, CustomHelperMixin {
  late AnimationController _controller;
  late Animation<Offset> _animation;
  String hintText = 'Search Service';

  late int page;
  late ScrollController scrollController;
  TextEditingController searchController = TextEditingController();

  Timer? _debounce;

  void onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      page = 1;
      final search = query.trim().toLowerCase();
      if (search.isEmpty) {
        context.read<ServiceBloc>().add(FetchServiceEvent(page: page));
      } else {
        context.read<ServiceBloc>().add(
          SearchEvent(searchText: search, page: page),
        );
      }
    });
  }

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
    context.read<CategoryBloc>().add(FetchCatEvent());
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
    super.initState();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    searchController.dispose();
    _controller.dispose();
    scrollController.removeListener(_onScroll);
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        controller: scrollController,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(4),
                  child: Card(
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: CustomInputText(
                      controller: searchController,
                      primaryColor: Colors.white,
                      onChanged: (v) => onSearchChanged(v),
                      prefixIcon: HeroIcon(
                        HeroIcons.magnifyingGlass,
                        color: Colors.black,
                      ),
                      hintText: 'Search Service',
                      inputFormatter: [],
                    ),
                  ),
                ),

                BlocBuilder<ServiceBloc, ServiceState>(
                  builder: (context, state) {
                    switch (state.status) {
                      case ServiceStatus.completed:
                        return Padding(
                          padding: EdgeInsets.all(8),
                          child: Row(
                            mainAxisAlignment: .spaceBetween,
                            children: [
                              TranslateText(
                                'Vehicle Services',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  context.push(AppRoute.servicePage);
                                },
                                child: TranslateText(
                                  'See All',
                                  style: TextStyle(),
                                ),
                              ),
                            ],
                          ),
                        );
                      default:
                        return SizedBox();
                    }
                  },
                ),

                BlocBuilder<ServiceBloc, ServiceState>(
                  builder: (context, state) {
                    switch (state.status) {
                      case ServiceStatus.loading:
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 48),
                          child: LoadingIndicator(),
                        );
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
                            return GridView.builder(
                              padding: const EdgeInsets.all(8),
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  const SliverGridDelegateWithMaxCrossAxisExtent(
                                    maxCrossAxisExtent: 220,
                                    mainAxisSpacing: 8,
                                    crossAxisSpacing: 8,
                                    childAspectRatio: 0.95,
                                  ),
                              itemCount: productItem.length,
                              scrollDirection: Axis.vertical,
                              itemBuilder: (context, index) {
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
                                                fontWeight: FontWeight.w900,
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
