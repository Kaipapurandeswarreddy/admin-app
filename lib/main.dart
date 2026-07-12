import 'package:admin/pages/auth/login/page.dart';
import 'package:admin/pages/home/page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';
import 'theme.dart';
import 'utils/translations.dart';

Future<void> injectLogin() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString("access_token",
      "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VyX2lkIjoiNjdmNTFhMzkwNjk4MTk2ZDVmNDY5OWI2IiwiZXhwaXJlcyI6MTc3OTAxMzYyMC40MTM2NzAzfQ.I-zP_qW49BDyPIWEeDwiDr7clh93yVcoXU5BmqCoyWA");
}

Future<bool> checkLogIn() async {
  bool loggedIn = false;
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString("access_token");
  if (token != null) loggedIn = true;
  return loggedIn;
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  final loggedIn = await checkLogIn();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]).then((value) => runApp(MyApp(loggedIn: loggedIn)));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.loggedIn});

  final bool loggedIn;

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(1080, 2400),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (ctx, _) => GlobalLoaderOverlay(
        overlayWidgetBuilder: (_) {
          return Center(
            child: SpinKitFadingCube(
              color: colorScheme.primary,
              size: 50.0,
            ),
          );
        },
        child: GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en', 'US'),
          fallbackLocale: const Locale('en', 'US'),
          navigatorKey: Get.key,
          title: 'Flutter Demo',
          theme: themeData,
          // home: AmbulanceAddScreen(),
          home: loggedIn ? HomePage() : LoginScreen(),
        ),
      ),
    );
  }
}
