// import 'dart:async';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_crashlytics/firebase_crashlytics.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:waste_food_management/services/notification_service.dart'; // আপনার পাথ
//
// import 'app/app.dart';
// import 'firebase_options.dart';
// import 'features/auth/provider/generic_auth_provider.dart';
// import 'features/auth/provider/theme_notifier.dart';
// import 'features/home/presentation/screens/donor/presentation/provider/donor_provider.dart';
// import 'features/home/presentation/screens/receiver/presentation/provider/receiver_provider.dart';
// import 'features/home/presentation/screens/volunteer/presentation/provider/volunteer_provider.dart';
//
// @pragma('vm:entry-point')
// Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
//   // ব্যাকগ্রাউন্ডে পপ-আপ সিস্টেম অটোমেটিক কাজ করে যদি notification অবজেক্ট থাকে
// }
//
// void main() async {
//   runZonedGuarded(() async {
//     WidgetsFlutterBinding.ensureInitialized();
//
//     await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
//
//     // ১. নোটিফিকেশন সার্ভিস ইনিশিয়ালাইজ (পপ-আপ এর জন্য)
//     await NotificationService.initialize();
//
//     // ২. ব্যাকগ্রাউন্ড লিসেনার
//     FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
//
//     FirebaseMessaging messaging = FirebaseMessaging.instance;
//
//     // ৩. পারমিশন রিকোয়েস্ট
//     await messaging.requestPermission(alert: true, badge: true, sound: true);
//
//     // ৪. ফোরগ্রাউন্ড (Foreground) মেসেজ লিসেনার
//     // অ্যাপ খোলা থাকা অবস্থায় মেসেজ আসলে এই লজিক পপ-আপ দেখাবে
//     FirebaseMessaging.onMessage.listen((RemoteMessage message) {
//       debugPrint("Foreground message received!");
//       NotificationService.displayPopup(message);
//     });
//
//     // ৫. টার্মিনেটেড স্টেট বা ব্যাকগ্রাউন্ডে ক্লিক করলে যা হবে
//     FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
//       debugPrint("Notification clicked!");
//     });
//
//     // ক্র্যাশলিটিক্স
//     FlutterError.onError = (details) {
//       FirebaseCrashlytics.instance.recordFlutterFatalError(details);
//     };
//
//     runApp(
//       MultiProvider(
//         providers: [
//           ChangeNotifierProvider(create: (_) => ThemeNotifier()),
//           ChangeNotifierProvider(create: (_) => GenericAuthProvider()),
//           ChangeNotifierProvider(create: (_) => DonorProvider()),
//           ChangeNotifierProvider(create: (_) => ReceiverProvider()),
//           ChangeNotifierProvider(create: (_) => VolunteerProvider()),
//         ],
//         child: const WasteFoodManagementApp(),
//       ),
//     );
//   }, (error, stack) {
//     FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
//   });
// }




import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:waste_food_management/services/notification_service.dart';

import 'app/app.dart';
import 'firebase_options.dart';
import 'features/auth/provider/generic_auth_provider.dart';
import 'features/auth/provider/theme_notifier.dart';
import 'features/home/presentation/screens/donor/presentation/provider/donor_provider.dart';
import 'features/home/presentation/screens/receiver/presentation/provider/receiver_provider.dart';
import 'features/home/presentation/screens/volunteer/presentation/provider/volunteer_provider.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // ব্যাকগ্রাউন্ডে ডাটা মেসেজ আসলে এখানে হ্যান্ডেল করা যায়
}

void main() async {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

    // ১. নোটিফিকেশন সার্ভিস এবং চ্যানেল ইনিশিয়ালাইজ
    await NotificationService.initialize();

    // ২. রানটাইম পারমিশন রিকোয়েস্ট (Android 13+ এর জন্য জরুরি)
    FirebaseMessaging messaging = FirebaseMessaging.instance;
    await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // ৩. ফোরগ্রাউন্ড মেসেজ লিসেনার
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint("Foreground message received!");
      NotificationService.displayPopup(message);
    });

    // ৪. ব্যাকগ্রাউন্ড লিসেনার
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // ৫. নোটিফিকেশন ক্লিক লিসেনার
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint("Notification clicked and app opened!");
    });

    // ক্র্যাশলিটিক্স
    FlutterError.onError = (details) {
      FirebaseCrashlytics.instance.recordFlutterFatalError(details);
    };

    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeNotifier()),
          ChangeNotifierProvider(create: (_) => GenericAuthProvider()),
          ChangeNotifierProvider(create: (_) => DonorProvider()),
          ChangeNotifierProvider(create: (_) => ReceiverProvider()),
          ChangeNotifierProvider(create: (_) => VolunteerProvider()),
        ],
        child: const WasteFoodManagementApp(),
      ),
    );
  }, (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
  });
}