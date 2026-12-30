import 'dart:async';
import 'dart:developer';
import 'dart:math' as math;

import 'package:shorebird_code_push/shorebird_code_push.dart';

import 'package:vehicle_repair_service/core/routes/app_routes.dart';
import 'package:vehicle_repair_service/shared/widgets/custom_helper.dart';
import 'package:vehicle_repair_service/shared/widgets/storage.dart';

import 'package:material_ui/material_ui.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin, CustomHelperMixin {
  late AnimationController _controller, _opacityController;
  late Animation<double> _animation, _opacityAnimation;

  Future<void> fetchUser() async {
    String? id = await Storage.instance.getUID();
    String? token = await Storage.instance.getToken();
    log("User id=>$id Token=>$token");
    if (!mounted) return;
    if (id == null) {
      context.go(AppRoute.overView);
    } else {
      context.go(AppRoute.dashboard);
    }
  }

  final ShorebirdUpdater _updater = ShorebirdUpdater();
  Patch? _currentPatch;
  bool _updateAvailable = false;

  @override
  void initState() {
    // TODO: implement initState
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 3),
    );
    _opacityController = AnimationController(
      vsync: this,
      duration: Duration(microseconds: 1000),
    );
    _animation = Tween(
      begin: -2 * math.pi,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _opacityAnimation = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _opacityController, curve: Curves.easeInOut),
    );
    _controller.forward();
    _opacityController.forward();

    _controller.addStatusListener((status) {
      switch (status) {
        case AnimationStatus.completed:
          log("message=>$status");
          fetchUser();
        default:
          break;
      }
    });
    _updater.readCurrentPatch().then((patch) {
      if (!mounted) return;
      setState(() => _currentPatch = patch);
      log('Current Shorebird patch=>${_currentPatch?.number}');
    });

    _updater.checkForUpdate().then((status) {
      if (!mounted) return;
      setState(() => _updateAvailable = status == UpdateStatus.outdated);
      log('Shorebird update available=>$_updateAvailable');
    });
    super.initState();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    _controller.removeListener(() {});
    _controller.dispose();
    _opacityController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: customImage(
        path: splashIcon,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        child: Stack(
          children: [
            Align(
              alignment: .center,
              child: RotationTransition(
                turns: _animation,
                child: Card(
                  color: Colors.white,
                  shape: CircleBorder(),
                  child: Padding(
                    padding: EdgeInsets.all(3),
                    child: customImage(
                      path: logoIcon,
                      width: 160,
                      height: 160,
                      fit: BoxFit.cover,
                      radius: 10,
                    ),
                  ),
                ),
              ),
            ),

            Align(
              alignment: const Alignment(0, 0.45),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: FadeTransition(
                  opacity: _opacityAnimation,
                  child: Text(
                    appName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
