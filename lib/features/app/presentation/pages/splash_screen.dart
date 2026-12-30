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

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _opacityController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _animation = Tween(
      begin: -2 * math.pi,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _opacityAnimation = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _opacityController, curve: Curves.easeInOut),
    );

    _controller.addStatusListener(_handleAnimationStatus);
    _controller.forward();
    _opacityController.forward();

    unawaited(_checkForUpdates());
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      unawaited(fetchUser());
    }
  }

  Future<void> _checkForUpdates() async {
    try {
      final patch = await _updater.readCurrentPatch();
      if (!mounted) return;
      log('Current Shorebird patch=>${patch?.number}');
    } catch (e, stackTrace) {
      log('Shorebird patch read failed: $e', stackTrace: stackTrace);
    }

    try {
      final status = await _updater.checkForUpdate();
      if (!mounted) return;
      final updateAvailable = status == UpdateStatus.outdated;
      log('Shorebird update available=>$updateAvailable');
    } catch (e, stackTrace) {
      log('Shorebird update check failed: $e', stackTrace: stackTrace);
    }
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_handleAnimationStatus);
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
