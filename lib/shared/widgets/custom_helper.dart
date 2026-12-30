import 'package:material_ui/material_ui.dart';
import 'package:heroicons/heroicons.dart';

import 'package:vehicle_repair_service/core/routes/app_routes.dart';

import 'package:vehicle_repair_service/shared/widgets/storage.dart';

import 'package:vehicle_repair_service/shared/widgets/translate_text.dart';

mixin CustomHelperMixin {
  //TODO : Set Picture
  static const basePic = 'assets/icons';
  String appName = 'Vehicle Repair Service';
  String logoIcon = '$basePic/logo.png';
  String splashIcon = '$basePic/splash.webp';
  static String noInternetIcon = '$basePic/no-internet.gif';

  String carServiceIcon = '$basePic/car-service.webp';
  String carWashIcon = '$basePic/car-wash.webp';
  String oilIcon = '$basePic/oil.webp';
  String tyreIcon = '$basePic/tyres.webp';
  String brakeIcon = '$basePic/brake-service.webp';
  String batteryIcon = '$basePic/battery-service.webp';
  String transmissionIcon = '$basePic/transmission-service.webp';

  void showAppSnackBar(
    BuildContext context, {
    required String message,
    bool isError = true,
  }) {
    final color = isError ? const Color(0xFFD83A56) : const Color(0xFF2E9B6B);
    final icon = isError
        ? Icons.error_rounded
        : Icons.check_circle_rounded;
    final title = isError ? 'Something went wrong' : 'Success';

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.transparent,
          elevation: 0,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          duration: const Duration(seconds: 3),
          content: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(icon, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        message,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
  }

  Widget customImage({
    required String path,
    double? width,
    double? height,
    BoxFit? fit,
    double? radius,
    Widget? child,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius ?? 0.0),
        image: DecorationImage(
          fit: fit ?? BoxFit.contain,
          image: AssetImage(path),
        ),
      ),
      child: child,
    );
  }

  Future<void> logout(BuildContext context) async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          insetPadding: .zero,
          contentPadding: .all(10),
          content: Column(
            crossAxisAlignment: .center,
            mainAxisAlignment: .center,
            mainAxisSize: .min,
            children: [
              SizedBox(height: 10),
              Padding(
                padding: EdgeInsetsGeometry.all(12),
                child: CircleAvatar(
                  maxRadius: 50,
                  backgroundColor: Colors.pinkAccent.shade100,
                  child: HeroIcon(HeroIcons.arrowLeftEndOnRectangle, size: 50),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TranslateText(
                  "Do you want to logout?",
                  style: TextStyle(fontWeight: .bold, fontSize: 18),
                ),
              ),
              Padding(
                padding: .symmetric(horizontal: 10, vertical: 8),
                child: Row(
                  mainAxisAlignment: .spaceAround,
                  children: [
                    Expanded(
                      flex: 4,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {
                          context.pop();
                        },
                        child: TranslateText(
                          "Cancel",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: .bold,
                          ),
                        ),
                      ),
                    ),
                    Spacer(),
                    Expanded(
                      flex: 4,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () async {
                          await Storage.instance.resetToken();
                          if (!context.mounted) return;
                          context.go(AppRoute.login);
                        },
                        child: TranslateText(
                          "Ok",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: .bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

extension MediaQueryExtension on BuildContext {
  Size get size => MediaQuery.of(this).size;

  double get width => size.width;

  double get height => size.height;
}
