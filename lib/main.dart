import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'firebase_options.dart';

import 'theme.dart';
import 'package:admin/utils/utils.dart';
import 'package:admin/pages/auth/login/page.dart';
import 'package:admin/pages/home/page.dart';

// import 'package:driver/pages/onBoarding/page.dart';

Future<void> injectLogin() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString("token", "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VyX2lkIjoiNjdmNTFhMzkwNjk4MTk2ZDVmNDY5OWI2IiwidXNlcl9yb2xlIjoiYWRtaW4iLCJleHBpcmVzIjoxNzQ3MTE2ODgyLjIyNTgyMDh9.nhfE9T-TEiwxtWfT8pYPukEQH48qHSJkC7MRx6S_LmA");
}

Future<bool> checkLogIn() async {
  bool loggedIn = false;
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString("token");
  if (token != null) loggedIn = true;
  return loggedIn;
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  final fcmToken = await FirebaseMessaging.instance.getToken();
  safePrint("FCM Token: $fcmToken");
  if (kDebugMode) await injectLogin();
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
          title: 'Flutter Demo',
          theme: themeData,
          // home: HomePage(),
          home: loggedIn ? HomePage() : LoginScreen(),
        ),
      ),
    );
  }
}
