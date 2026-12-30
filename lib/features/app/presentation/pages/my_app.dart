import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:vehicle_repair_service/features/authentication/presentation/state/auth_bloc.dart';
import 'package:vehicle_repair_service/features/authentication/presentation/state/forgot_pass_bloc.dart';
import 'package:vehicle_repair_service/features/authentication/data/repositories/auth_repository.dart';

import 'package:vehicle_repair_service/features/booking/presentation/state/book_bloc.dart';
import 'package:vehicle_repair_service/features/booking/data/repositories/book_repository.dart';
import 'package:vehicle_repair_service/features/category/presentation/state/category_bloc.dart';
import 'package:vehicle_repair_service/features/category/data/repositories/category_repository.dart';

import 'package:vehicle_repair_service/features/location/presentation/state/location_bloc.dart';
import 'package:vehicle_repair_service/features/location/presentation/state/location_route_bloc.dart';
import 'package:vehicle_repair_service/features/notification/presentation/state/notification_bloc.dart';
import 'package:vehicle_repair_service/features/service/presentation/state/service_bloc.dart';
import 'package:vehicle_repair_service/features/settings/presentation/state/setting_bloc.dart';
import 'package:vehicle_repair_service/features/shop/presentation/state/shop_bloc.dart';
import 'package:vehicle_repair_service/features/subscription/presentation/state/subscription_bloc.dart';
import 'package:vehicle_repair_service/core/bloc/theme/theme_bloc.dart';
import 'package:vehicle_repair_service/core/routes/app_routes.dart';
import 'package:vehicle_repair_service/features/location/data/repositories/location_repository.dart';
import 'package:vehicle_repair_service/features/location/data/repositories/location_route_repository.dart';
import 'package:vehicle_repair_service/features/notification/data/repositories/notification_repository.dart';
import 'package:vehicle_repair_service/features/shop/data/repositories/search_shop_repository.dart';
import 'package:vehicle_repair_service/features/service/data/repositories/service_repository.dart';
import 'package:vehicle_repair_service/features/settings/data/repositories/setting_repository.dart';
import 'package:vehicle_repair_service/features/subscription/data/repositories/subscription_repository.dart';
import 'package:vehicle_repair_service/features/voice_assistant/data/assistant_dependencies.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/usecases/clear_conversation.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/usecases/load_conversation.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/usecases/save_assistant_message.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/usecases/send_assistant_message.dart';
import 'package:vehicle_repair_service/features/voice_assistant/presentation/state/assistant_bloc.dart';
import 'package:vehicle_repair_service/flavors.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => ThemeBloc()..add(LoadThemeEvent())),
        BlocProvider(create: (context) => AuthBloc(AuthRepository())),
        BlocProvider(create: (context) => CategoryBloc(CategoryRepository())),
        BlocProvider(create: (context) => ServiceBloc(ServiceRepository())),
        BlocProvider(create: (context) => SettingBloc(SettingRepository())),
        BlocProvider(create: (context) => ForgotPassBloc()),
        BlocProvider(create: (context) => BookBloc(BookRepository())),
        //BlocProvider(create: (context)=>PhoneAuthBloc(PhoneAuthRepo())),
        BlocProvider(
          create: (context) =>
              LocationBloc(LocationRepository())..add(FetchLocationEvent()),
        ),
        BlocProvider(create: (context) => ShopBloc(SearchShopRepo())),

        BlocProvider(
          create: (context) => LocationRouteBloc(LocationRouteRepo()),
        ),

        BlocProvider(create: (context) => SubscriptionBloc(SubscriptionRepo())),
        BlocProvider(
          create: (context) => NotificationBloc(NotificationRepository()),
        ),
        BlocProvider(
          create: (context) {
            final dependencies = AssistantDependencies.instance;
            return AssistantBloc(
              sendMessage: SendAssistantMessage(
                dependencies.assistantRepository,
              ),
              loadConversation: LoadConversation(
                dependencies.conversationRepository,
              ),
              saveMessage: SaveAssistantMessage(
                dependencies.conversationRepository,
              ),
              clearConversation: ClearConversation(
                dependencies.conversationRepository,
              ),
              speech: dependencies.speechDataSource,
              preferencesRepository: dependencies.preferencesRepository,
            );
          },
        ),
      ],
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, state) {
          return MaterialApp.router(
            title: F.title,
            debugShowCheckedModeBanner: false,

            theme: state.themeData,
            routerConfig: appRouter,
            builder: (context, child) {
              final ms = MediaQuery.of(context);
              final app = MediaQuery(
                data: ms.copyWith(
                  textScaler: ms.textScaler.clamp(
                    minScaleFactor: 1.0,
                    maxScaleFactor: 1.3,
                  ),
                ),
                child: child!,
              );
              return Banner(
                message: F.name,
                location: BannerLocation.topEnd,
                color: F.appFlavor == Flavor.development
                    ? Colors.red
                    : Colors.orange,
                child: app,
              );
            },
          );
        },
      ),
    );
  }
}
