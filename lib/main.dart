import 'package:feature_discovery/feature_discovery.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:varadvani/core/constants/app_constants.dart';
import 'package:varadvani/core/extensions/extension.dart';
import 'package:varadvani/core/service/app_info.dart';
import 'package:varadvani/l10n/app_localizations.dart';
import 'package:varadvani/localization/locale_manager.dart';
import 'package:varadvani/core/routes/app_routes.dart';
import 'package:varadvani/presentation/providers/network/internet_provider.dart';
import 'package:varadvani/theme/app_theme.dart';
import 'package:varadvani/theme/color_code.dart';
import 'package:varadvani/theme/theme_provider.dart';

GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
final LocaleManager localeManager = LocaleManager();
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await Hive.openBox(AppConstants.authBox);
  await Hive.openBox(AppConstants.settingsBox);
  await AppInfo.load();

  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.santkavidasganu.varadvani.channel.audio',
    androidNotificationChannelName: 'Audio playback',
    androidNotificationOngoing: true,
    androidNotificationIcon: 'drawable/ic_notification',
  );

  runApp(ProviderScope(child: const MyApp()));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  @override
  void initState() {
    localeManager.addListener(localeListener);
    super.initState();
  }

  @override
  void dispose() {
    localeManager.removeListener(localeListener);
    super.dispose();
  }

  void localeListener() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);

    return FeatureDiscovery(
      child: MaterialApp(
        title: 'Varadvani',
        debugShowCheckedModeBanner: false,
        themeMode: themeMode,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        locale: localeManager.locale,
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        onGenerateRoute: AppRoutes.generateRoute,
        initialRoute: AppRoutes.splashScreen,
        navigatorKey: navigatorKey,
        builder: (context, child) {
          return Consumer(
            builder: (context, ref, _) {
              final online = ref.watch(internetProvider).value ?? true;
              return Column(
                children: [
                  Expanded(child: child!),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    child: online
                        ? const SizedBox(width: double.infinity)
                        : Material(
                            color: Color(ColorCode.pink),
                            child: SafeArea(
                              top: false,
                              child: Padding(
                                padding: EdgeInsets.only(bottom: 5, top: 10),
                                child: Center(
                                  child: Text(
                                    context.l10n.no_internet_connection,
                                    style: TextStyle(
                                      color: Color(ColorCode.black),
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
