import 'dart:developer';

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:vehicle_repair_service/shared/widgets/translate_text.dart';

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  Future<void> _callNumber(String number) async {
    log("message=> $number");
    final Uri launchUri = Uri(scheme: 'tel', path: number);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri, mode: LaunchMode.inAppWebView);
    } else {
      log("Something Went Wrong !!!");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: TranslateText("Emergency Contacts")),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Card(
                child: ListTile(
                  leading: const Icon(Icons.local_police),
                  title: TranslateText("Police (India)"),
                  subtitle: TranslateText("100"),
                  trailing: const Icon(Icons.call),
                  onTap: () => _callNumber("100"),
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.health_and_safety),
                  title: TranslateText("Ambulance"),
                  subtitle: TranslateText("102"),
                  trailing: const Icon(Icons.call),
                  onTap: () => _callNumber("102"),
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.directions_boat_filled),
                  title: TranslateText("Highway Helpline"),
                  subtitle: TranslateText("1033"),
                  trailing: const Icon(Icons.call),
                  onTap: () => _callNumber("1033"),
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.build),
                  title: TranslateText("Vehicle Towing (India)"),
                  subtitle: TranslateText("+919289482828"),
                  trailing: const Icon(Icons.call),
                  onTap: () => _callNumber("+919289482828"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
