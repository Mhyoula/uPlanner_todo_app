import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:todo/dao/tache_dao.dart';
import 'package:todo/database.dart';
import 'package:todo/database/data.dart';
import 'package:todo/screens/home_screen.dart';
import 'package:todo/screens/inscription_page.dart';
import 'package:todo/screens/login_page.dart';
import 'package:todo/screens/splash_screen.dart';
import 'package:todo/screens/setting_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  initDb();
  final settingsController = SettingsController();
  await settingsController.load();
  Get.put(settingsController, permanent: true);
  runApp(MainApp(settingsController: settingsController));
}

class MainApp extends StatelessWidget {
  final SettingsController settingsController;

  MainApp({super.key, SettingsController? settingsController})
    : settingsController = settingsController ?? Get.find<SettingsController>();

  @override
  Widget build(BuildContext context) {
    final lightTheme = ThemeData(
      primarySwatch: Colors.blue,
      scaffoldBackgroundColor: Colors.white,
      brightness: Brightness.light,
      textTheme: ThemeData.light().textTheme,
    );
    final darkTheme = ThemeData(
      primarySwatch: Colors.blue,
      brightness: Brightness.dark,
    );

    return AnimatedBuilder(
      animation: settingsController,
      builder: (context, _) {
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          navigatorKey: Get.key,
          localizationsDelegates: const [
            FormBuilderLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en'), Locale('fr')],
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: settingsController.isDarkMode
              ? ThemeMode.dark
              : ThemeMode.light,
          builder: (context, child) {
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(
                textScaler: TextScaler.linear(settingsController.textScale),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: const SplashScreen(),
        );
      },
    );
  }
}
