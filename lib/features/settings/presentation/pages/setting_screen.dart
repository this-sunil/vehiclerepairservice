//import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:material_ui/material_ui.dart' hide LoadingIndicator;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:heroicons/heroicons.dart';
import 'package:vehicle_repair_service/shared/widgets/storage.dart';

import 'package:vehicle_repair_service/features/authentication/presentation/state/auth_bloc.dart';

import 'package:vehicle_repair_service/features/settings/presentation/state/setting_bloc.dart';
import 'package:vehicle_repair_service/core/bloc/theme/theme_bloc.dart';
import 'package:vehicle_repair_service/core/routes/app_routes.dart';
import 'package:vehicle_repair_service/core/services/api_utils.dart';
import 'package:vehicle_repair_service/shared/widgets/custom_helper.dart';
import 'package:vehicle_repair_service/shared/widgets/loading_indicator.dart';
import 'package:vehicle_repair_service/shared/widgets/translate_text.dart';

class SettingScreen extends StatefulWidget {
  final bool flag;

  const SettingScreen({super.key, required this.flag});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> with CustomHelperMixin {
  final languages = [
    {'code': TranslateLanguage.english.bcpCode, 'label': 'English'},
    {'code': TranslateLanguage.hindi.bcpCode, 'label': 'Hindi'},
    {'code': TranslateLanguage.marathi.bcpCode, 'label': 'Marathi'},
    {'code': TranslateLanguage.gujarati.bcpCode, 'label': 'Gujarati'},
    {'code': TranslateLanguage.bengali.bcpCode, 'label': 'Bengali'},
    {'code': TranslateLanguage.telugu.bcpCode, 'label': 'Telugu'},
    {'code': TranslateLanguage.tamil.bcpCode, 'label': 'Tamil'},
  ];
  String? selectedCode;

  Future<String?> fetchData() async {
    selectedCode =
        await Storage.instance.getLanguage() ??
        TranslateLanguage.english.bcpCode;
    return selectedCode;
  }

  @override
  void initState() {
    // TODO: implement initState
    fetchData();
    context.read<AuthBloc>().add(FetchProfileEvent());
    context.read<SettingBloc>().add(FetchSetting());

    super.initState();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }

  void showLanguageDialog() async {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              insetPadding: .zero,
              contentPadding: .zero,
              title: TranslateText("Change App Language"),
              content: RadioGroup<String>(
                groupValue: selectedCode,
                onChanged: (value) async {
                  setState(() {
                    selectedCode = value;
                  });
                  await Storage.instance.setLanguage(selectedCode.toString());
                  if (!context.mounted) return;
                  context.go(AppRoute.dashboard);
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: languages.map((lang) {
                    return RadioListTile<String>(
                      value: lang['code'].toString(),
                      title: TranslateText(lang['label'].toString()),
                    );
                  }).toList(),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.flag == true
          ? AppBar(title: TranslateText("Setting"))
          : null,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Column(
              children: [
                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    switch (state.status) {
                      case AuthStatus.loading:
                        return SizedBox(height: 150, child: LoadingIndicator());
                      case AuthStatus.fetchProfile:
                        final item = state.result?.result;
                        final photoUrl = imageUrl(item?.photo);
                        return Column(
                          mainAxisSize: .min,
                          children: [
                            Center(
                              child: Card(
                                elevation: 2,
                                shape: CircleBorder(
                                  side: BorderSide(color: Colors.grey.shade300),
                                ),
                                child: Padding(
                                  padding: .all(4),
                                  child: CircleAvatar(
                                    maxRadius: 80,
                                    backgroundImage: photoUrl == null
                                        ? AssetImage(splashIcon)
                                        : NetworkImage(photoUrl),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 10),
                            Text(
                              "${state.result?.result?.name}",
                              style: TextStyle(fontWeight: .bold),
                            ),
                            Text(
                              "${state.result?.result?.phone}",
                              style: TextStyle(fontWeight: .bold),
                            ),
                          ],
                        );
                      default:
                        return Container();
                    }
                  },
                ),

                Card(
                  elevation: 5,
                  child: ListTile(
                    onTap: () {
                      context.push(AppRoute.updateProfile);
                    },
                    leading: HeroIcon(HeroIcons.pencilSquare),
                    title: TranslateText(
                      "Update Profile",
                      style: TextStyle(fontSize: 16, fontWeight: .bold),
                    ),
                  ),
                ),
                Card(
                  elevation: 5,
                  child: ListTile(
                    onTap: () => showLanguageDialog(),
                    leading: HeroIcon(HeroIcons.language),
                    title: TranslateText(
                      "App Language",
                      style: TextStyle(fontSize: 16, fontWeight: .bold),
                    ),
                  ),
                ),
                Card(
                  elevation: 5,
                  child: ListTile(
                    leading: Icon(Icons.brightness_4),
                    title: TranslateText(
                      "Change Theme",
                      style: TextStyle(fontSize: 16, fontWeight: .bold),
                    ),
                    onTap: () {
                      context.read<ThemeBloc>().add(ToggleThemeEvent());
                    },
                  ),
                ),
                Card(
                  elevation: 5,
                  child: ListTile(
                    onTap: () {
                      context.push(AppRoute.chatAdmin);
                    },
                    leading: Icon(Icons.message),
                    title: TranslateText(
                      "Chat with Admin",
                      style: TextStyle(fontSize: 16, fontWeight: .bold),
                    ),
                  ),
                ),
                Card(
                  elevation: 5,
                  child: ListTile(
                    leading: Icon(Icons.currency_rupee_rounded),
                    title: TranslateText(
                      "Subscription Plan",
                      style: TextStyle(fontSize: 16, fontWeight: .bold),
                    ),
                    onTap: () {
                      context.push(AppRoute.subscription);
                    },
                  ),
                ),
                BlocBuilder<SettingBloc, SettingState>(
                  builder: (context, state) {
                    return Card(
                      elevation: 5,
                      child: ListTile(
                        onTap: () async {
                          context.push(AppRoute.privacy);
                        },
                        leading: HeroIcon(HeroIcons.shieldCheck),
                        title: TranslateText(
                          "Privacy Policy",
                          style: TextStyle(fontSize: 16, fontWeight: .bold),
                        ),
                      ),
                    );
                  },
                ),
                Card(
                  elevation: 5,
                  child: ListTile(
                    onTap: () {
                      context.push(AppRoute.terms);
                    },
                    leading: HeroIcon(HeroIcons.documentCheck),
                    title: TranslateText(
                      "Terms & Condition",
                      style: TextStyle(fontSize: 16, fontWeight: .bold),
                    ),
                  ),
                ),
                Card(
                  elevation: 5,
                  child: ListTile(
                    onTap: () {
                      context.push(AppRoute.emergency);
                    },
                    leading: HeroIcon(HeroIcons.shieldExclamation),
                    title: TranslateText(
                      "Emergency Contact",
                      style: TextStyle(fontSize: 16, fontWeight: .bold),
                    ),
                  ),
                ),
                Card(
                  elevation: 5,
                  child: ListTile(
                    onTap: () {
                      context.push(AppRoute.about);
                    },
                    leading: HeroIcon(HeroIcons.informationCircle),
                    title: TranslateText(
                      "About Us",
                      style: TextStyle(fontSize: 16, fontWeight: .bold),
                    ),
                  ),
                ),
                Card(
                  elevation: 5,
                  child: ListTile(
                    onTap: () {
                      logout(context);
                    },
                    leading: HeroIcon(HeroIcons.arrowRightStartOnRectangle),
                    title: TranslateText(
                      "Log Out",
                      style: TextStyle(fontSize: 16, fontWeight: .bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
