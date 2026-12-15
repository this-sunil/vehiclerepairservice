import 'package:material_ui/material_ui.dart';
import 'package:vehicle_repair_service/shared/widgets/translate_text.dart';

class InfoScreen extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const InfoScreen({super.key, required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: TranslateText(title), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}
