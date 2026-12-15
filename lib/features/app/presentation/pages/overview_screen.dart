import 'package:vehicle_repair_service/features/app/domain/entities/item_model.dart';
import 'package:vehicle_repair_service/shared/widgets/custom_helper.dart';

import 'package:material_ui/material_ui.dart';

import 'package:vehicle_repair_service/core/routes/app_routes.dart';

class OverViewScreen extends StatefulWidget {
  const OverViewScreen({super.key});

  @override
  State<OverViewScreen> createState() => _OverViewScreenState();
}

class _OverViewScreenState extends State<OverViewScreen>
    with TickerProviderStateMixin, CustomHelperMixin {
  late PageController _pageController;
  late AnimationController _controller;

  List<ItemModel> list = [];
  int currentIndex = 0;

  @override
  void initState() {
    // TODO: implement initState
    list = [
      ItemModel(
        id: '1',
        name: 'Car Service',
        imgUrl: carServiceIcon,
        description: 'Mechanical inspection, fluid replacement, and system calibration for optimal performance.',
      ),
      ItemModel(
        id: '2',
        name: 'Battery Diagnostics',

        imgUrl: batteryIcon,
        description: 'Voltage, CCA, and charging-system diagnostics to evaluate battery condition.',
      ),
      ItemModel(
        id: '3',
        name: 'Car Wash Service',
        imgUrl: carWashIcon,
        description: 'Exterior wash process including pre-rinse, foam application, and surface treatment.',
      ),
    ];
    _pageController = PageController(initialPage: currentIndex);
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 2),
    );

    _controller.addStatusListener((status) {
      switch (status) {
        case AnimationStatus.completed:
          if (currentIndex < list.length - 1) {
            currentIndex++;
            _pageController.animateToPage(
              currentIndex,
              duration: Duration(seconds: 1),
              curve: Curves.fastOutSlowIn,
            );
            _controller
              ..reset()
              ..forward();
          } else {
            context.go(AppRoute.login);
          }
          break;

        default:
          break;
      }
    });

    _controller.forward();
    super.initState();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    _pageController.dispose();
    list.clear();
    _controller.removeListener(() {});
    _controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView.builder(
        itemCount: list.length,
        controller: _pageController,
        itemBuilder: (context, index) {
          final item = list[index];
          return Stack(
            children: [
              Positioned.fill(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      item.imgUrl,
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.high,
                    ),
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black54],
                          stops: [0.55, 1.0],
                        ),
                      ),
                    ),
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black54],
                          stops: [0.55, 1.0],
                        ),
                      ),
                    ),
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black54],
                          stops: [0.55, 1.0],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 700),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(5),
                              child: Text(
                                item.name,
                                style: const TextStyle(
                                  fontSize: 28,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(5),
                              child: Text(
                                item.description,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                  height: 1.4,
                                ),
                                textAlign: TextAlign.left,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
