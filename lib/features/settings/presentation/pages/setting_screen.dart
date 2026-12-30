import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:heroicons/heroicons.dart';
import 'package:material_ui/material_ui.dart' hide LoadingIndicator;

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
  final List<Map<String, String>> languages = [
    {'code': TranslateLanguage.english.bcpCode, 'label': 'English'},
    {'code': TranslateLanguage.hindi.bcpCode, 'label': 'Hindi'},
    {'code': TranslateLanguage.marathi.bcpCode, 'label': 'Marathi'},
    {'code': TranslateLanguage.gujarati.bcpCode, 'label': 'Gujarati'},
    {'code': TranslateLanguage.bengali.bcpCode, 'label': 'Bengali'},
    {'code': TranslateLanguage.telugu.bcpCode, 'label': 'Telugu'},
    {'code': TranslateLanguage.tamil.bcpCode, 'label': 'Tamil'},
  ];

  String selectedCode = TranslateLanguage.english.bcpCode;

  late Future<void> _languageLoadFuture;

  @override
  void initState() {
    super.initState();

    _languageLoadFuture = _loadLanguage();

    context.read<AuthBloc>().add(FetchProfileEvent());
    context.read<SettingBloc>().add(FetchSetting());
  }

  // Load saved language safely.
  Future<void> _loadLanguage() async {
    try {
      final code = await Storage.instance.getLanguage();

      if (!mounted) return;

      final isSupported = languages.any((language) => language['code'] == code);

      setState(() {
        selectedCode = isSupported ? code! : TranslateLanguage.english.bcpCode;
      });
    } catch (error) {
      debugPrint('Language loading error: $error');
    }
  }

  // Open language dialog after language initialization.
  Future<void> _openLanguageDialog() async {
    await _languageLoadFuture;

    if (!mounted) return;

    _showLanguageDialog();
  }

  void _showLanguageDialog() {
    String dialogSelectedCode = selectedCode;
    bool isSaving = false;

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              insetPadding: const EdgeInsets.symmetric(horizontal: 20),
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
              title: const TranslateText('Change App Language'),
              content: RadioGroup<String>(
                groupValue: dialogSelectedCode,
                onChanged: (value) async {
                  if (value == null || value.isEmpty || isSaving) {
                    return;
                  }

                  setDialogState(() {
                    dialogSelectedCode = value;
                    isSaving = true;
                  });

                  try {
                    await Storage.instance.setLanguage(value);

                    if (!mounted || !dialogContext.mounted) return;

                    setState(() {
                      selectedCode = value;
                    });

                    Navigator.of(dialogContext).pop();

                    // Rebuild dashboard with the selected language.
                    this.context.go(AppRoute.dashboard);
                  } catch (error) {
                    debugPrint('Language update error: $error');

                    if (!dialogContext.mounted) return;

                    setDialogState(() {
                      isSaving = false;
                      dialogSelectedCode = selectedCode;
                    });

                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Unable to change language. Please try again.',
                        ),
                      ),
                    );
                  }
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: languages.map((language) {
                    final code = language['code']!;
                    final label = language['label']!;

                    return RadioListTile<String>(
                      value: code,
                      title: TranslateText(label),
                    );
                  }).toList(),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: const TranslateText('Cancel'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Profile section.
  Widget _buildProfile(AuthState state) {
    switch (state.status) {
      case AuthStatus.loading:
        return const SizedBox(height: 150, child: LoadingIndicator());

      case AuthStatus.fetchProfile:
        final item = state.result?.result;
        final photoUrl = imageUrl(item?.photo);

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Card(
                elevation: 2,
                shape: CircleBorder(
                  side: BorderSide(color: Colors.grey.shade300),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: CircleAvatar(
                    radius: 80,
                    backgroundImage: photoUrl == null
                        ? AssetImage(splashIcon)
                        : null,
                    child: photoUrl == null
                        ? null
                        : ClipOval(
                            child: Image.network(
                              photoUrl,
                              width: 160,
                              height: 160,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Image.asset(
                                  splashIcon,
                                  width: 160,
                                  height: 160,
                                  fit: BoxFit.cover,
                                );
                              },
                            ),
                          ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              item?.name ?? '',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              item?.phone ?? '',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        );

      default:
        return const SizedBox.shrink();
    }
  }

  // Reusable settings tile.
  Widget _buildSettingTile({
    required Widget leading,
    required String title,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 3,
      child: ListTile(
        leading: leading,
        title: TranslateText(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.flag
          ? AppBar(title: const TranslateText('Setting'))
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
                    return _buildProfile(state);
                  },
                ),

                _buildSettingTile(
                  leading: const HeroIcon(HeroIcons.pencilSquare),
                  title: 'Update Profile',
                  onTap: () {
                    context.push(AppRoute.updateProfile);
                  },
                ),

                _buildSettingTile(
                  leading: const HeroIcon(HeroIcons.language),
                  title: 'App Language',
                  onTap: _openLanguageDialog,
                ),

                _buildSettingTile(
                  leading: const Icon(Icons.brightness_4),
                  title: 'Change Theme',
                  onTap: () {
                    context.read<ThemeBloc>().add(ToggleThemeEvent());
                  },
                ),

                _buildSettingTile(
                  leading: const Icon(Icons.message),
                  title: 'Chat with Admin',
                  onTap: () {
                    context.push(AppRoute.chatAdmin);
                  },
                ),

                _buildSettingTile(
                  leading: const Icon(Icons.currency_rupee_rounded),
                  title: 'Subscription Plan',
                  onTap: () {
                    context.push(AppRoute.subscription);
                  },
                ),

                _buildSettingTile(
                  leading: const HeroIcon(HeroIcons.shieldCheck),
                  title: 'Privacy Policy',
                  onTap: () {
                    context.push(AppRoute.privacy);
                  },
                ),

                _buildSettingTile(
                  leading: const HeroIcon(HeroIcons.documentCheck),
                  title: 'Terms & Condition',
                  onTap: () {
                    context.push(AppRoute.terms);
                  },
                ),

                _buildSettingTile(
                  leading: const HeroIcon(HeroIcons.shieldExclamation),
                  title: 'Emergency Contact',
                  onTap: () {
                    context.push(AppRoute.emergency);
                  },
                ),

                _buildSettingTile(
                  leading: const HeroIcon(HeroIcons.informationCircle),
                  title: 'About Us',
                  onTap: () {
                    context.push(AppRoute.about);
                  },
                ),

                _buildSettingTile(
                  leading: const HeroIcon(HeroIcons.arrowRightStartOnRectangle),
                  title: 'Log Out',
                  onTap: () {
                    logout(context);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
