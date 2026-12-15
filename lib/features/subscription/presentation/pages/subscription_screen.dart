import 'dart:collection';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart' hide LoadingIndicator;
import 'package:vehicle_repair_service/features/authentication/presentation/state/auth_bloc.dart';
import 'package:vehicle_repair_service/features/subscription/presentation/state/subscription_bloc.dart';
import 'package:vehicle_repair_service/shared/widgets/loading_indicator.dart';
import 'package:vehicle_repair_service/shared/widgets/no_data_found_screen.dart';
import 'package:vehicle_repair_service/shared/widgets/translate_text.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  final HashSet<String> selectItem = HashSet<String>();
  String? phone;

  void selectCard(String item) {
    selectItem
      ..clear()
      ..add(item);
    setState(() {});
  }

  Future<void> startTransaction(
    String title,
    String planType,
    String planPrice,
    String phone,
  ) async {
    await showToast(
      'Payment for $title ($planType) of $planPrice for $phone is not available yet.',
    );
  }

  Future<void> showToast(String val) async {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(val)));
  }

  @override
  void initState() {
    super.initState();
    context.read<SubscriptionBloc>().add(FetchSubscriptionEvent());
    context.read<AuthBloc>().add(FetchProfileEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: TranslateText('Subscription Plan')),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state.status == AuthStatus.fetchProfile) {
            phone = state.result?.result?.phone ?? '';
          }
        },
        child: BlocBuilder<SubscriptionBloc, SubscriptionState>(
          builder: (context, state) {
            switch (state.status) {
              case SubscriptionStatus.loading:
                return const Center(child: LoadingIndicator());
              case SubscriptionStatus.error:
                return NoDataFoundScreen(
                  message: state.msg.toString(),
                  buttonText: 'Retry',
                  onRetry: () {
                    context.read<SubscriptionBloc>().add(
                      FetchSubscriptionEvent(),
                    );
                  },
                );
              case SubscriptionStatus.completed:
                final model = state.model?.result ?? [];
                if (model.isEmpty) {
                  return NoDataFoundScreen(
                    message: 'No subscription plans found',
                    buttonText: 'Retry',
                    onRetry: () {
                      context.read<SubscriptionBloc>().add(
                        FetchSubscriptionEvent(),
                      );
                    },
                  );
                }
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 700),
                    child: ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: model.length,
                      itemBuilder: (context, index) {
                        final item = model[index];
                        final isSelected = selectItem.contains(
                          item.pid.toString(),
                        );
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          color: isSelected ? Colors.deepPurple.shade700 : null,
                          child: ListTile(
                            onTap: () {
                              selectCard(item.pid.toString());
                              startTransaction(
                                item.planTitle.toString(),
                                item.planType.toString(),
                                item.planPrice.toString(),
                                phone.toString(),
                              );
                            },
                            leading: Icon(
                              isSelected
                                  ? Icons.radio_button_checked
                                  : Icons.circle_outlined,
                              size: 30,
                              color: isSelected ? Colors.white : null,
                            ),
                            title: TranslateText(
                              item.planTitle.toString(),
                              style: TextStyle(
                                color: isSelected ? Colors.white : null,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: TranslateText(
                              item.planType.toString(),
                              style: TextStyle(
                                color: isSelected ? Colors.white : null,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            trailing: TranslateText(
                              '\u{20b9} ${item.planPrice.toString()}',
                              style: TextStyle(
                                color: isSelected ? Colors.white : null,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
              default:
                return const SizedBox.shrink();
            }
          },
        ),
      ),
    );
  }
}
