import 'dart:collection';
import 'dart:developer';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:vehicle_repair_service/features/category/presentation/state/category_bloc.dart';
import 'package:vehicle_repair_service/core/routes/app_routes.dart';
import 'package:vehicle_repair_service/shared/widgets/custom_image.dart';
import 'package:vehicle_repair_service/shared/widgets/translate_text.dart';

class VehicleCategory extends StatefulWidget {
  final String serviceId;
  final String serviceName;

  const VehicleCategory({
    super.key,
    required this.serviceId,
    required this.serviceName,
  });

  @override
  State<VehicleCategory> createState() => _VehicleCategoryState();
}

class _VehicleCategoryState extends State<VehicleCategory> {
  HashSet<String> selectedItem = HashSet<String>();

  void multiSelect(String catId, String title) {
    log("message=>$title");
    selectedItem.clear();
    selectedItem.add(title);

    setState(() {});
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        context.push(
          AppRoute.booking,
          extra: (
            type: title,
            serviceId: widget.serviceId,
            serviceName: widget.serviceName,
          ),
        );
      }
    });
  }

  @override
  void initState() {
    context.read<CategoryBloc>().add(FetchCatEvent());
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: TranslateText("Choose Vehicle")),
      body: BlocBuilder<CategoryBloc, CategoryState>(
        builder: (context, state) {
          switch (state.status) {
            case CatStatus.loading:
              return const Center(child: CircularProgressIndicator());
            case CatStatus.error:
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(state.msg ?? 'Something went wrong'),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () =>
                            context.read<CategoryBloc>().add(FetchCatEvent()),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            case CatStatus.completed:
              final items = state.result ?? const [];
              if (items.isEmpty) {
                return const Center(child: Text('No vehicle categories found'));
              }
              return LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final crossAxisCount = width >= 1100
                      ? 6
                      : width >= 800
                      ? 5
                      : width >= 600
                      ? 4
                      : 3;
                  return GridView.builder(
                    padding: const EdgeInsets.all(8),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      crossAxisCount: crossAxisCount,
                      childAspectRatio: 0.82,
                    ),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final isSelected = selectedItem.contains('${item.title}');
                      return GestureDetector(
                        onTap: () {
                          multiSelect(item.cid.toString(), item.title ?? '');
                        },
                        child: Column(
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(5),
                                child: Card(
                                  elevation: 4,
                                  shape: const CircleBorder(),
                                  child: Padding(
                                    padding: const EdgeInsets.all(3.0),
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        Center(
                                          child: AnimatedOpacity(
                                            duration: const Duration(
                                              milliseconds: 300,
                                            ),
                                            opacity: isSelected ? 0.75 : 1.0,
                                            child: AspectRatio(
                                              aspectRatio: 1,
                                              child: CustomImage(
                                                radius: 60,
                                                imgPath:
                                                    '${dotenv.env['BASE_URL']}/upload/${item.photo}',
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                          ),
                                        ),
                                        if (isSelected)
                                          const Center(
                                            child: CircleAvatar(
                                              backgroundColor: Colors.white,
                                              child: Icon(
                                                Icons.check,
                                                color: Colors.black,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(2),
                              child: TranslateText(
                                '${item.title}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              );
            default:
              return const SizedBox.shrink();
          }
        },
      ),
    );
  }
}
