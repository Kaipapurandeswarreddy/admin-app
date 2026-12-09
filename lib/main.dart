import 'dart:convert';

import 'package:admin/core/calling/call_coordinator.dart';
import 'package:admin/pages/auth/login/page.dart';
import 'package:admin/pages/home/controller.dart';
import 'package:admin/pages/home/page.dart';
import 'package:admin/pages/hospital_md/pending/controller.dart';
import 'package:admin/pages/hospital_md/pending/page.dart';
import 'package:admin/utils/utils.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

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

String? _getRoleFromToken(String token) {
  try {
    final parts = token.split(".");
    if (parts.length != 3) return null;
    String body = parts[1].replaceAll('-', '+').replaceAll('_', '/');
    switch (body.length % 4) {
      case 2:
        body += '==';
        break;
      case 3:
        body += '=';
        break;
    }
    final payload = utf8.decode(base64.decode(body));
    final data = jsonDecode(payload);
    return data["role"]?.toString();
  } catch (_) {
    return null;
  }
}

Future<String?> getStoredRole() async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString("access_token");
  if (token == null) return null;
  return _getRoleFromToken(token);
}

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final type = message.data['type']?.toString() ?? '';
  if (type == 'CALL_INVITE' || type == 'CALL_CANCELLED' || type == 'CALL_ENDED') {
    await CallCoordinator.handleRemoteCallMessage(
      Map<String, dynamic>.from(message.data),
      isBackground: true,
    );
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await CallCoordinator.instance.init();
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  // Stopped-vehicle emergency overlay: foreground pushes render as a blocking
  // dialog (background/killed apps surface the server-sent tray notification).
  FirebaseMessaging.onMessage.listen(handleStoppedEmergencyMessage);
  FirebaseMessaging.onMessageOpenedApp.listen(handleStoppedEmergencyMessage);
  FirebaseMessaging.instance.onTokenRefresh.listen((_) => updateFcmToken());
  final loggedIn = await checkLogIn();
  final role = await getStoredRole();
  // Cold-start resume for in-review MD applications: signup issues no tokens,
  // so without this a killed app always falls back to Login. The pending
  // screen re-checks live status on init (approved → auto-routes to login).
  String? pendingMobile;
  if (!loggedIn) {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(pendingMDMobileKey);
      if (saved != null && saved.isNotEmpty) pendingMobile = saved;
    } catch (_) {}
  }
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]).then((value) {
    runApp(MyApp(loggedIn: loggedIn, role: role, pendingMobile: pendingMobile));
    // A banner tap that launched a killed app delivers its payload only through
    // getInitialMessage, and the dialog needs a navigator to exist first.
    if (loggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final message = await FirebaseMessaging.instance.getInitialMessage();
        if (message != null) await handleStoppedEmergencyMessage(message);
      });
    }
  });
}

class MyApp extends StatelessWidget {  const MyApp({super.key, required this.loggedIn, this.role, this.pendingMobile});

  final bool loggedIn;
  final String? role;
  final String? pendingMobile;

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
          home: loggedIn
              ? HomePage()
              : (pendingMobile != null ? HospitalMDPendingScreen(mobile: pendingMobile!) : LoginScreen()),
        ),
      ),
    );
  }
}

/// Foreground handler for the stopped-vehicle emergency push: blocking
/// overlay dialog with everything the admin needs to act — who, in what,
/// which trip, where — plus one-tap call to the driver.
Future<void> handleStoppedEmergencyMessage(RemoteMessage message) async {
  try {
    final type = message.data['type']?.toString() ?? '';
    if (type == 'CALL_INVITE' || type == 'CALL_CANCELLED' || type == 'CALL_ENDED') {
      await CallCoordinator.handleRemoteCallMessage(
        Map<String, dynamic>.from(message.data),
        isBackground: false,
      );
      return;
    }
    if (type != "STOPPED_EMERGENCY") return;
    final d = message.data;
    final driverLine = [d["driver_name"], d["driver_mobile"]].where((s) => s != null && s.toString().isNotEmpty).join(' • ');
    final amb = (d["amb_type_name"] ?? '').toString();
    final mins = (d["stopped_minutes"] ?? '?').toString();
    final ref = (d["ride_ref"] ?? '').toString();
    final mobile = (d["driver_mobile"] ?? '').toString();
    await Get.dialog(
      AlertDialog(
        title: const Text('Stopped vehicle emergency'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (amb.isNotEmpty) Text(amb, style: const TextStyle(fontWeight: FontWeight.bold)),
              if (driverLine.isNotEmpty) Text(driverLine),
              Text('Stopped $mins min • Trip #$ref'),
              Text('Lat ${d["lat"] ?? '-'}, Lng ${d["lng"] ?? '-'}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
        ),
        actions: [
          if ((d["driver_id"] ?? '').toString().isNotEmpty)
            TextButton(
              onPressed: () {
                Get.back();
                CallCoordinator.instance.startSosCall(
                  calleeId: d["driver_id"].toString(),
                  rideId: d["ride_id"]?.toString(),
                );
              },
              child: const Text('VOICE CALL DRIVER'),
            ),
          if (mobile.isNotEmpty)
            TextButton(
              onPressed: () async {
                try {
                  final uri = Uri.parse('tel:$mobile');
                  if (await canLaunchUrl(uri)) await launchUrl(uri);
                } catch (_) {}
              },
              child: const Text('CALL DRIVER'),
            ),
          TextButton(
            onPressed: () {
              try {
                Get.back();
              } catch (_) {}
            },
            child: const Text('DISMISS'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  } catch (e) {
    safePrint(e);
  }
}
