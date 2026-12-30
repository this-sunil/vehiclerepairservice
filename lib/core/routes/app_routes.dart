import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vehicle_repair_service/features/app/presentation/pages/overview_screen.dart';
import 'package:vehicle_repair_service/features/app/presentation/pages/splash_screen.dart';
import 'package:vehicle_repair_service/features/authentication/presentation/pages/forgot_pass_screen.dart';
import 'package:vehicle_repair_service/features/authentication/presentation/pages/sign_in_screen.dart';
import 'package:vehicle_repair_service/features/authentication/presentation/pages/sign_up_screen.dart';
import 'package:vehicle_repair_service/features/booking/presentation/pages/booking_screen.dart';
import 'package:vehicle_repair_service/features/booking/presentation/pages/history_view.dart';
import 'package:vehicle_repair_service/features/category/presentation/pages/vehicle_category.dart';
import 'package:vehicle_repair_service/features/home/presentation/pages/dashboard_screen.dart';
import 'package:vehicle_repair_service/features/location/presentation/pages/tracker_screen.dart';
import 'package:vehicle_repair_service/features/notification/presentation/pages/notification_screen.dart';
import 'package:vehicle_repair_service/features/profile/presentation/pages/update_profile_screen.dart';
import 'package:vehicle_repair_service/features/service/presentation/pages/service_page_feature.dart';
import 'package:vehicle_repair_service/features/settings/presentation/pages/about_screen.dart';
import 'package:vehicle_repair_service/features/settings/presentation/pages/chat_admin_screen.dart';
import 'package:vehicle_repair_service/features/settings/presentation/pages/emergency_screen.dart';
import 'package:vehicle_repair_service/features/settings/presentation/pages/language_screen.dart';
import 'package:vehicle_repair_service/features/settings/presentation/pages/privacy_screen.dart';
import 'package:vehicle_repair_service/features/settings/presentation/pages/setting_screen.dart';
import 'package:vehicle_repair_service/features/settings/presentation/pages/terms_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vehicle_repair_service/features/subscription/presentation/pages/subscription_screen.dart';
import 'package:vehicle_repair_service/features/conversation_history/presentation/screens/conversation_history_screen.dart';
import 'package:vehicle_repair_service/features/conversation_history/presentation/state/conversation_history_bloc.dart';
import 'package:vehicle_repair_service/features/settings/presentation/pages/assistant_settings_screen.dart';
import 'package:vehicle_repair_service/features/voice_assistant/data/assistant_dependencies.dart';
import 'package:vehicle_repair_service/features/voice_assistant/data/repositories/connection_probe_impl.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/usecases/clear_conversation.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/usecases/delete_assistant_message.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/usecases/load_conversation.dart';
import 'package:vehicle_repair_service/features/voice_assistant/presentation/screens/assistant_screen.dart';
import 'package:vehicle_repair_service/features/voice_assistant/presentation/screens/connection_status_screen.dart';
import 'package:vehicle_repair_service/features/voice_assistant/presentation/state/connection_status_bloc.dart';

export 'package:go_router/go_router.dart';

typedef VehicleCategoryArgs = ({String serviceId, String serviceName});
typedef BookingArgs = ({String type, String serviceId, String serviceName});
typedef HistoryViewArgs = ({
  int bookId,
  String vehicleName,
  String registrationNo,
  String vehiclePhoto,
  String vehicleType,
  String slotDate,
  String slotTime,
  String serviceName,
});
typedef TrackerArgs = ({
  String title,
  String phone,
  String city,
  String shopTime,
  LatLng destination,
});

CustomTransitionPage<void> _fadePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}

class AppRoute {
  AppRoute._();

  static const String initialRoute = '/';
  static const String dashboard = '/dashboard';
  static const String register = '/register';
  static const String login = '/login';
  static const String overView = '/overview';
  static const String emergency = '/emergency';
  static const String appLanguage = '/appLanguage';
  static const String info = '/info';
  static const String subscription = '/subscription';
  static const String notification = '/notification';
  static const String settings = '/settings';
  static const String updateProfile = '/update-profile';
  static const String vehicleCategory = '/vehicle-category';
  static const String booking = '/booking';
  static const String forgotPass = '/forgotPass';
  static const String servicePage = '/service-page';
  static const String trackerScreen = '/tracker';
  static const String privacy = '/privacy';
  static const String terms = '/terms';
  static const String about = '/about';
  static const String historyViews = '/history-views';
  static const String verifyOtp = '/verifyOtp';
  static const String generatePdf = '/generatePdf';
  static const String chatAdmin = '/chatAdmin';
  static const String aiAssistant = '/ai-assistant';
  static const String assistantHistory = '/ai-assistant/history';
  static const String assistantSettings = '/ai-assistant/settings';
  static const String assistantStatus = '/ai-assistant/status';
  static const String player = '/player';
}

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoute.initialRoute,
  routes: <RouteBase>[
    GoRoute(
      path: AppRoute.initialRoute,
      pageBuilder: (context, state) => _fadePage(state, const SplashScreen()),
    ),
    GoRoute(
      path: AppRoute.dashboard,
      pageBuilder: (context, state) =>
          _fadePage(state, const DashboardScreen()),
    ),
    GoRoute(
      path: AppRoute.login,
      pageBuilder: (context, state) => _fadePage(state, const SignInScreen()),
    ),
    GoRoute(
      path: AppRoute.register,
      pageBuilder: (context, state) => _fadePage(state, const SignUpScreen()),
    ),
    GoRoute(
      path: AppRoute.overView,
      pageBuilder: (context, state) => _fadePage(state, const OverViewScreen()),
    ),
    GoRoute(
      path: AppRoute.forgotPass,
      pageBuilder: (context, state) =>
          _fadePage(state, const ForgotPassScreen()),
    ),
    GoRoute(
      path: AppRoute.notification,
      pageBuilder: (context, state) =>
          _fadePage(state, const NotificationScreen()),
    ),
    GoRoute(
      path: AppRoute.settings,
      pageBuilder: (context, state) =>
          _fadePage(state, const SettingScreen(flag: true)),
    ),
    GoRoute(
      path: AppRoute.updateProfile,
      pageBuilder: (context, state) =>
          _fadePage(state, const UpdateProfileScreen()),
    ),
    GoRoute(
      path: AppRoute.vehicleCategory,
      pageBuilder: (context, state) {
        final args = state.extra as VehicleCategoryArgs;
        return _fadePage(
          state,
          VehicleCategory(
            serviceId: args.serviceId,
            serviceName: args.serviceName,
          ),
        );
      },
    ),
    GoRoute(
      path: AppRoute.booking,
      pageBuilder: (context, state) {
        final args = state.extra as BookingArgs;
        return _fadePage(
          state,
          BookingScreen(
            type: args.type,
            serviceId: args.serviceId,
            serviceName: args.serviceName,
          ),
        );
      },
    ),
    GoRoute(
      path: AppRoute.servicePage,
      pageBuilder: (context, state) =>
          _fadePage(state, const ServicePageFeature()),
    ),
    GoRoute(
      path: AppRoute.subscription,
      pageBuilder: (context, state) =>
          _fadePage(state, const SubscriptionScreen()),
    ),
    GoRoute(
      path: AppRoute.privacy,
      pageBuilder: (context, state) =>
          _fadePage(state, const PrivacyPolicyScreen()),
    ),
    GoRoute(
      path: AppRoute.terms,
      pageBuilder: (context, state) =>
          _fadePage(state, const TermsConditionsScreen()),
    ),
    GoRoute(
      path: AppRoute.about,
      pageBuilder: (context, state) => _fadePage(state, const AboutUsScreen()),
    ),
    GoRoute(
      path: AppRoute.emergency,
      pageBuilder: (context, state) =>
          _fadePage(state, const EmergencyScreen()),
    ),
    GoRoute(
      path: AppRoute.appLanguage,
      pageBuilder: (context, state) => _fadePage(state, const LanguageScreen()),
    ),
    GoRoute(
      path: AppRoute.chatAdmin,
      pageBuilder: (context, state) =>
          _fadePage(state, const ChatAdminScreen()),
    ),
    GoRoute(
      path: AppRoute.historyViews,
      pageBuilder: (context, state) {
        final args = state.extra as HistoryViewArgs;

        return _fadePage(
          state,
          HistoryView(
            bookId: args.bookId,
            vehicleName: args.vehicleName,
            registrationNo: args.registrationNo,
            vehiclePhoto: args.vehiclePhoto,
            vehicleType: args.vehicleType,
            slotDate: args.slotDate,
            slotTime: args.slotTime,
            serviceName: args.serviceName,
          ),
        );
      },
    ),
    GoRoute(
      path: AppRoute.trackerScreen,
      pageBuilder: (context, state) {
        final args = state.extra as TrackerArgs;
        return _fadePage(
          state,
          TrackerScreen(
            title: args.title,
            phone: args.phone,
            city: args.city,
            shopTime: args.shopTime,
            destination: args.destination,
          ),
        );
      },
    ),
    GoRoute(
      path: AppRoute.aiAssistant,
      pageBuilder: (context, state) {
        final prompt = state.extra is String ? state.extra as String : null;
        return _fadePage(state, AssistantScreen(initialPrompt: prompt));
      },
    ),
    GoRoute(
      path: AppRoute.assistantHistory,
      pageBuilder: (context, state) {
        final dependencies = AssistantDependencies.instance;
        return _fadePage(
          state,
          BlocProvider<ConversationHistoryBloc>(
            create: (_) => ConversationHistoryBloc(
              loadConversation: LoadConversation(
                dependencies.conversationRepository,
              ),
              deleteMessage: DeleteAssistantMessage(
                dependencies.conversationRepository,
              ),
              clearConversation: ClearConversation(
                dependencies.conversationRepository,
              ),
            ),
            child: const ConversationHistoryScreen(),
          ),
        );
      },
    ),
    GoRoute(
      path: AppRoute.assistantSettings,
      pageBuilder: (context, state) =>
          _fadePage(state, const AssistantSettingsScreen()),
    ),
    GoRoute(
      path: AppRoute.assistantStatus,
      pageBuilder: (context, state) {
        final dependencies = AssistantDependencies.instance;
        return _fadePage(
          state,
          BlocProvider<ConnectionStatusBloc>(
            create: (_) => ConnectionStatusBloc(
              ConnectionProbeImpl(
                speech: dependencies.speechDataSource,
                modelName: dependencies.modelName,
              ),
            ),
            child: const ConnectionStatusScreen(),
          ),
        );
      },
    ),
  ],
  errorBuilder: (context, state) =>
      const Scaffold(body: Center(child: Text('No Routes Found !!!....'))),
);
