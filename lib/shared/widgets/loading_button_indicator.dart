import 'package:material_ui/material_ui.dart';

import 'package:vehicle_repair_service/shared/widgets/translate_text.dart';

class LoadingButtonIndicator extends StatelessWidget {
  final String label;
  final Color color;

  const LoadingButtonIndicator({
    super.key,
    this.label = "Please Wait ...",
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(color: color, strokeWidth: 2),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: TranslateText(
            label,
            style: TextStyle(color: color, fontWeight: .bold, fontSize: 16),
          ),
        ),
      ],
    );
  }
}
