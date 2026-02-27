// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:firebase_messaging/firebase_messaging.dart';
// // import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// // import 'package:flutter/material.dart';
// //
// // class NotificationService {
// //   static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
// //   static final FlutterLocalNotificationsPlugin _localNotificationsPlugin = FlutterLocalNotificationsPlugin();
// //
// //   static Future<void> initialize() async {
// //     const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
// //     const DarwinInitializationSettings iosSettings = DarwinInitializationSettings();
// //
// //     const InitializationSettings settings = InitializationSettings(
// //       android: androidSettings,
// //       iOS: iosSettings,
// //     );
// //
// //     await _localNotificationsPlugin.initialize(settings);
// //   }
// //
// //   // সরাসরি স্ট্রিং দিয়ে পপ-আপ দেখানোর জন্য (Internal Use)
// //   static void showLocalNotification(String title, String body) async {
// //     final id = DateTime.now().millisecondsSinceEpoch ~/ 1000;
// //     const notificationDetails = NotificationDetails(
// //       android: AndroidNotificationDetails(
// //           "food_mgmt_channel",
// //           "Food Management",
// //           importance: Importance.max,
// //           priority: Priority.high
// //       ),
// //       iOS: DarwinNotificationDetails(),
// //     );
// //     await _localNotificationsPlugin.show(id, title, body, notificationDetails);
// //   }
// //
// //   // FCM থেকে আসা RemoteMessage হ্যান্ডেল করার জন্য
// //   static void displayPopup(RemoteMessage message) {
// //     String? title = message.notification?.title ?? message.data['title'];
// //     String? body = message.notification?.body ?? message.data['body'];
// //
// //     if (title != null && body != null) {
// //       showLocalNotification(title, body);
// //     }
// //   }
// //
// //   static Future<void> _saveAndNotify({
// //     required String targetId,
// //     required String title,
// //     required String message,
// //     required String type,
// //     required String postId,
// //   }) async {
// //     try {
// //       await _firestore.collection('notifications').add({
// //         'targetId': targetId,
// //         'title': title,
// //         'message': message,
// //         'type': type,
// //         'status': "unread",
// //         'postId': postId,
// //         'createdAt': FieldValue.serverTimestamp(),
// //       });
// //       // নিজের অ্যাপে সাথে সাথে পপ-আপ দেখাবে
// //       showLocalNotification(title, message);
// //     } catch (e) {
// //       debugPrint("Notification Error: $e");
// //     }
// //   }
// //
// //   // ১. যখন রিকোয়েস্ট অ্যাপ্রুভ হয় (Receiver পাবে)
// //   static Future<void> sendApprovalNotification({required String requesterId, required String foodName, required String postId}) async {
// //     await _saveAndNotify(
// //         targetId: requesterId,
// //         title: "Request Approved ✅",
// //         message: "Your request for '$foodName' was approved.",
// //         type: "approval",
// //         postId: postId
// //     );
// //   }
// //
// //   // ২. যখন রিকোয়েস্ট রিজেক্ট হয় (Receiver পাবে)
// //   static Future<void> sendRejectionNotification({required String requesterId, required String foodName, required String postId}) async {
// //     await _saveAndNotify(
// //         targetId: requesterId,
// //         title: "Request Declined ❌",
// //         message: "Your request for '$foodName' was not accepted.",
// //         type: "rejection",
// //         postId: postId
// //     );
// //   }
// //
// //   // ✅ ৩. নতুন রিকোয়েস্ট আসলে (Donor পাবে) - নতুন যুক্ত করা হয়েছে
// //   static Future<void> sendNewRequestNotification({required String donorId, required String foodName, required String postId}) async {
// //     await _saveAndNotify(
// //         targetId: donorId,
// //         title: "New Food Request 🍏",
// //         message: "Someone has requested your donated food: '$foodName'.",
// //         type: "request",
// //         postId: postId
// //     );
// //   }
// //
// //   // ✅ ৪. ডেলিভারি সম্পন্ন হলে (Receiver পাবে) - নতুন যুক্ত করা হয়েছে
// //   static Future<void> sendDeliveryCompleteNotification({required String requesterId, required String foodName, required String postId}) async {
// //     await _saveAndNotify(
// //         targetId: requesterId,
// //         title: "Delivery Complete 🚚",
// //         message: "The delivery of '$foodName' is finished. Enjoy your meal!",
// //         type: "delivery_complete",
// //         postId: postId
// //     );
// //   }
// //
// //   // ৫. নতুন ডোনেশন পোস্ট হলে (সবাইকে জানানোর জন্য)
// //   static Future<void> sendGlobalDonationNotification({
// //     required String foodName,
// //     String? address,
// //     required String postId
// //   }) async {
// //     // এখানে targetId "all" বা খালি রাখা যেতে পারে যাতে রিসিভাররা তাদের ফিডে দেখতে পায়
// //     await _saveAndNotify(
// //         targetId: "all_receivers",
// //         title: "New Food Available! 🍲",
// //         message: "Fresh '$foodName' is available near $address. Check it out!",
// //         type: "new_donation",
// //         postId: postId
// //     );
// //   }
// // }
//
//
//
//
//
// //
// //
// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:firebase_messaging/firebase_messaging.dart';
// // import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// // import 'package:flutter/material.dart';
// //
// // class NotificationService {
// //   static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
// //   static final FlutterLocalNotificationsPlugin _localNotificationsPlugin = FlutterLocalNotificationsPlugin();
// //
// //   // অ্যান্ড্রয়েডের জন্য হাই-প্রায়োরিটি চ্যানেল (পপ-আপ এর জন্য মাস্ট)
// //   static const AndroidNotificationChannel channel = AndroidNotificationChannel(
// //     'food_mgmt_high_channel', // unique id
// //     'Food Management Notifications', // title
// //     description: 'This channel is used for important food request updates.',
// //     importance: Importance.max,
// //     playSound: true,
// //     enableVibration: true,
// //     showBadge: true,
// //   );
// //
// //   static Future<void> initialize() async {
// //     // ১. অ্যান্ড্রয়েড চ্যানেল তৈরি
// //     await _localNotificationsPlugin
// //         .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
// //         ?.createNotificationChannel(channel);
// //
// //     const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
// //     const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
// //       defaultPresentAlert: true,
// //       defaultPresentBadge: true,
// //       defaultPresentSound: true,
// //     );
// //
// //     const InitializationSettings settings = InitializationSettings(
// //       android: androidSettings,
// //       iOS: iosSettings,
// //     );
// //
// //     await _localNotificationsPlugin.initialize(
// //       settings,
// //       onDidReceiveNotificationResponse: (NotificationResponse response) {
// //         // নোটিফিকেশনে ক্লিক করলে এখানে কিছু করতে পারেন
// //       },
// //     );
// //
// //     // ২. ফোরগ্রাউন্ড প্রেজেন্টেশন অপশন (অ্যাপ চলাকালীন পপ-আপ দেখানোর জন্য)
// //     await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
// //       alert: true,
// //       badge: true,
// //       sound: true,
// //     );
// //   }
// //
// //   // পপ-আপ শো করার মেইন ফাংশন
// //   static void showLocalNotification(String title, String body) async {
// //     final id = DateTime.now().millisecondsSinceEpoch ~/ 1000;
// //
// //     NotificationDetails notificationDetails = NotificationDetails(
// //       android: AndroidNotificationDetails(
// //         channel.id,
// //         channel.name,
// //         channelDescription: channel.description,
// //         importance: Importance.max,
// //         priority: Priority.high,
// //         playSound: true,
// //         enableVibration: true,
// //         icon: '@mipmap/ic_launcher',
// //       ),
// //       iOS: const DarwinNotificationDetails(
// //         presentAlert: true,
// //         presentBadge: true,
// //         presentSound: true,
// //       ),
// //     );
// //
// //     await _localNotificationsPlugin.show(id, title, body, notificationDetails);
// //   }
// //
// //   // FCM থেকে আসা মেসেজ হ্যান্ডেল করা
// //   static void displayPopup(RemoteMessage message) {
// //     String? title = message.notification?.title ?? message.data['title'];
// //     String? body = message.notification?.body ?? message.data['body'];
// //
// //     if (title != null && body != null) {
// //       showLocalNotification(title, body);
// //     }
// //   }
// //
// //   // ডাটাবেসে সেভ এবং পপ-আপ দেখানো
// //   static Future<void> _saveAndNotify({
// //     required String targetId,
// //     required String title,
// //     required String message,
// //     required String type,
// //     required String postId,
// //   }) async {
// //     try {
// //       await _firestore.collection('notifications').add({
// //         'targetId': targetId,
// //         'title': title,
// //         'message': message,
// //         'type': type,
// //         'status': "unread",
// //         'postId': postId,
// //         'createdAt': FieldValue.serverTimestamp(),
// //       });
// //
// //       // নিজের ফোনে সাথে সাথে পপ-আপ এবং সাউন্ড প্লে করবে
// //       showLocalNotification(title, message);
// //     } catch (e) {
// //       debugPrint("Notification Error: $e");
// //     }
// //   }
// //
// //   // ১. যখন রিকোয়েস্ট অ্যাপ্রুভ হয় (Receiver পাবে)
// //   static Future<void> sendApprovalNotification({required String requesterId, required String foodName, required String postId}) async {
// //     await _saveAndNotify(
// //         targetId: requesterId,
// //         title: "Request Approved ✅",
// //         message: "Your request for '$foodName' was approved.",
// //         type: "approval",
// //         postId: postId
// //     );
// //   }
// //
// //   // ২. যখন রিকোয়েস্ট রিজেক্ট হয় (Receiver পাবে)
// //   static Future<void> sendRejectionNotification({required String requesterId, required String foodName, required String postId}) async {
// //     await _saveAndNotify(
// //         targetId: requesterId,
// //         title: "Request Declined ❌",
// //         message: "Your request for '$foodName' was not accepted.",
// //         type: "rejection",
// //         postId: postId
// //     );
// //   }
// //
// //   // ৩. নতুন রিকোয়েস্ট আসলে (Donor পাবে)
// //   static Future<void> sendNewRequestNotification({required String donorId, required String foodName, required String postId}) async {
// //     await _saveAndNotify(
// //         targetId: donorId,
// //         title: "New Food Request 🍏",
// //         message: "Someone has requested your donated food: '$foodName'.",
// //         type: "request",
// //         postId: postId
// //     );
// //   }
// //
// //   // ৪. ডেলিভারি সম্পন্ন হলে (Receiver পাবে)
// //   static Future<void> sendDeliveryCompleteNotification({required String requesterId, required String foodName, required String postId}) async {
// //     await _saveAndNotify(
// //         targetId: requesterId,
// //         title: "Delivery Complete 🚚",
// //         message: "The delivery of '$foodName' is finished. Enjoy your meal!",
// //         type: "delivery_complete",
// //         postId: postId
// //     );
// //   }
// //
// //   // ৫. গ্লোবাল নোটিফিকেশন
// //   static Future<void> sendGlobalDonationNotification({required String foodName, String? address, required String postId}) async {
// //     await _saveAndNotify(
// //         targetId: "all_receivers",
// //         title: "New Food Available! 🍲",
// //         message: "Fresh '$foodName' is available near $address. Check it out!",
// //         type: "new_donation",
// //         postId: postId
// //     );
// //   }
// //
// //   // ৬. যখন রিকোয়েস্ট অ্যাপ্রুভ হয় তখন ভলান্টিয়ারদের জানানো (Volunteer পাবে)
// //   static Future<void> sendVolunteerPickupNotification({required String foodName, required String address, required String postId}) async {
// //     await _saveAndNotify(
// //         targetId: "all_volunteers", // ভলান্টিয়াররা এই টাইপ ফিল্টার করে দেখবে
// //         title: "Pickup Needed! 🚲",
// //         message: "New donation '$foodName' ready for pickup at $address.",
// //         type: "pickup_available",
// //         postId: postId
// //     );
// //   }
// //
// // }
//
//
//
//
//
//
//
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_messaging/firebase_messaging.dart'; // এই ইমপোর্টটি মাস্ট
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:flutter/material.dart';
//
// class NotificationService {
//   static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//   static final FlutterLocalNotificationsPlugin _localNotificationsPlugin = FlutterLocalNotificationsPlugin();
//
//   // অ্যান্ড্রয়েড চ্যানেল কনফিগারেশন
//   static const AndroidNotificationChannel channel = AndroidNotificationChannel(
//     'food_mgmt_high_channel',
//     'Food Management Notifications',
//     description: 'This channel is used for important food request updates.',
//     importance: Importance.max,
//     playSound: true,
//     enableVibration: true,
//     showBadge: true,
//   );
//
//   static Future<void> initialize() async {
//     // অ্যান্ড্রয়েড চ্যানেল তৈরি
//     await _localNotificationsPlugin
//         .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
//         ?.createNotificationChannel(channel);
//
//     const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
//     const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
//       defaultPresentAlert: true,
//       defaultPresentBadge: true,
//       defaultPresentSound: true,
//     );
//
//     const InitializationSettings settings = InitializationSettings(
//       android: androidSettings,
//       iOS: iosSettings,
//     );
//
//     await _localNotificationsPlugin.initialize(settings);
//
//     // ফোরগ্রাউন্ড সেটআপ
//     await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
//       alert: true,
//       badge: true,
//       sound: true,
//     );
//   }
//
//   // পপ-আপ দেখানোর মূল মেথড
//   static void showLocalNotification(String title, String body) async {
//     final id = DateTime.now().millisecondsSinceEpoch ~/ 1000;
//
//     NotificationDetails notificationDetails = NotificationDetails(
//       android: AndroidNotificationDetails(
//         channel.id,
//         channel.name,
//         channelDescription: channel.description,
//         importance: Importance.max,
//         priority: Priority.high,
//         playSound: true,
//         enableVibration: true,
//         icon: '@mipmap/ic_launcher',
//       ),
//       iOS: const DarwinNotificationDetails(
//         presentAlert: true,
//         presentBadge: true,
//         presentSound: true,
//       ),
//     );
//
//     await _localNotificationsPlugin.show(id, title, body, notificationDetails);
//   }
//
//   // ✅ main.dart এর জন্য displayPopup মেথড (Error Fix)
//   static void displayPopup(RemoteMessage message) {
//     try {
//       String? title = message.notification?.title ?? message.data['title'];
//       String? body = message.notification?.body ?? message.data['body'];
//
//       if (title != null && body != null) {
//         showLocalNotification(title, body);
//       }
//     } catch (e) {
//       debugPrint("Error in displayPopup: $e");
//     }
//   }
//
//   // ডাটাবেসে সেভ এবং পপ-আপ ট্রিগার
//   static Future<void> _saveAndNotify({
//     required String targetId,
//     required String title,
//     required String message,
//     required String type,
//     required String postId,
//   }) async {
//     try {
//       await _firestore.collection('notifications').add({
//         'targetId': targetId,
//         'title': title,
//         'message': message,
//         'type': type,
//         'status': "unread",
//         'postId': postId,
//         'createdAt': FieldValue.serverTimestamp(),
//       });
//
//       // পপ-আপ দেখাবে
//       showLocalNotification(title, message);
//     } catch (e) {
//       debugPrint("Notification Error: $e");
//     }
//   }
//
//   // --- সব ফাংশনালিটি মেথড নিচে দেওয়া হলো ---
//
//   // ১. রিকোয়েস্ট অ্যাপ্রুভ (Receiver পাবে)
//   static Future<void> sendApprovalNotification({required String requesterId, required String foodName, required String postId}) async {
//     await _saveAndNotify(
//         targetId: requesterId,
//         title: "Request Approved ✅",
//         message: "Your request for '$foodName' was approved.",
//         type: "approval",
//         postId: postId
//     );
//   }
//
//   // ২. রিকোয়েস্ট রিজেক্ট (Receiver পাবে)
//   static Future<void> sendRejectionNotification({required String requesterId, required String foodName, required String postId}) async {
//     await _saveAndNotify(
//         targetId: requesterId,
//         title: "Request Declined ❌",
//         message: "Your request for '$foodName' was not accepted.",
//         type: "rejection",
//         postId: postId
//     );
//   }
//
//   // ৩. নতুন রিকোয়েস্ট আসলে (Donor পাবে)
//   static Future<void> sendNewRequestNotification({required String donorId, required String foodName, required String postId}) async {
//     await _saveAndNotify(
//         targetId: donorId,
//         title: "New Food Request 🍏",
//         message: "Someone has requested your donated food: '$foodName'.",
//         type: "request",
//         postId: postId
//     );
//   }
//
//   // ৪. ডেলিভারি সম্পন্ন (Receiver পাবে)
//   static Future<void> sendDeliveryCompleteNotification({required String requesterId, required String foodName, required String postId}) async {
//     await _saveAndNotify(
//         targetId: requesterId,
//         title: "Delivery Complete 🚚",
//         message: "The delivery of '$foodName' is finished. Enjoy your meal!",
//         type: "delivery_complete",
//         postId: postId
//     );
//   }
//
//   // ৫. ভলান্টিয়ার রিকোয়েস্ট (Donor পাবে)
//   static Future<void> sendNewVolunteerRequestNotification({
//     required String donorId,
//     required String volunteerName,
//     required String foodName,
//     required String postId
//   }) async {
//     await _saveAndNotify(
//         targetId: donorId,
//         title: "Volunteer Interested! 🙋‍♂️",
//         message: "$volunteerName wants to deliver '$foodName'.",
//         type: "volunteer_request",
//         postId: postId
//     );
//   }
//
//   // ৬. ভলান্টিয়ারদের জন্য পিকআপ অ্যালার্ট
//   static Future<void> sendVolunteerPickupNotification({required String foodName, required String address, required String postId}) async {
//     await _saveAndNotify(
//         targetId: "all_volunteers",
//         title: "Pickup Needed! 🚲",
//         message: "New donation '$foodName' ready for pickup at $address.",
//         type: "pickup_available",
//         postId: postId
//     );
//   }
// }




import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';

class NotificationService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FlutterLocalNotificationsPlugin _localNotificationsPlugin = FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'food_mgmt_high_channel',
    'Food Management Notifications',
    description: 'This channel is used for important food request updates.',
    importance: Importance.max,
    playSound: true,
    enableVibration: true,
    showBadge: true,
  );

  static Future<void> initialize() async {
    await _localNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
      defaultPresentAlert: true,
      defaultPresentBadge: true,
      defaultPresentSound: true,
    );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotificationsPlugin.initialize(settings);

    await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  static void showLocalNotification(String title, String body) async {
    final id = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    NotificationDetails notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        channel.id,
        channel.name,
        channelDescription: channel.description,
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: const DarwinNotificationDetails(presentAlert: true, presentSound: true),
    );
    await _localNotificationsPlugin.show(id, title, body, notificationDetails);
  }

  static void displayPopup(RemoteMessage message) {
    try {
      String? title = message.notification?.title ?? message.data['title'];
      String? body = message.notification?.body ?? message.data['body'];

      if (title != null && body != null) {
        showLocalNotification(title, body);
      }
    } catch (e) {
      debugPrint("Error in displayPopup: $e");
    }
  }

  static Future<void> _saveAndNotify({
    required String targetId,
    required String title,
    required String message,
    required String type,
    required String postId,
  }) async {
    try {
      await _firestore.collection('notifications').add({
        'targetId': targetId,
        'title': title,
        'message': message,
        'type': type,
        'status': "unread",
        'postId': postId,
        'createdAt': FieldValue.serverTimestamp(),
      });
      showLocalNotification(title, message);
    } catch (e) {
      debugPrint("Notification Error: $e");
    }
  }

  // ১. নতুন ডোনেশন এভেলেবেল হলে সব রিসিভারদের জানানো (Global)
  static Future<void> sendGlobalDonationNotification({
    required String foodName,
    String? address,
    required String postId
  }) async {
    await _saveAndNotify(
        targetId: "all_receivers",
        title: "New Food Available! 🍲",
        message: "Fresh '$foodName' is available near ${address ?? 'your area'}. Grab it now!",
        type: "new_donation",
        postId: postId
    );
  }

  // ২. রিকোয়েস্ট অ্যাপ্রুভ (Receiver পাবে)
  static Future<void> sendApprovalNotification({required String requesterId, required String foodName, required String postId}) async {
    await _saveAndNotify(targetId: requesterId, title: "Request Approved ✅", message: "Your request for '$foodName' was approved.", type: "approval", postId: postId);
  }

  // ৩. রিকোয়েস্ট রিজেক্ট (Receiver পাবে)
  static Future<void> sendRejectionNotification({required String requesterId, required String foodName, required String postId}) async {
    await _saveAndNotify(targetId: requesterId, title: "Request Declined ❌", message: "Your request for '$foodName' was not accepted.", type: "rejection", postId: postId);
  }

  // ৪. নতুন রিকোয়েস্ট আসলে (Donor পাবে)
  static Future<void> sendNewRequestNotification({required String donorId, required String foodName, required String postId}) async {
    await _saveAndNotify(targetId: donorId, title: "New Food Request 🍏", message: "Someone has requested your donated food: '$foodName'.", type: "request", postId: postId);
  }

  // ৫. ডেলিভারি সম্পন্ন (Receiver পাবে)
  static Future<void> sendDeliveryCompleteNotification({required String requesterId, required String foodName, required String postId}) async {
    await _saveAndNotify(targetId: requesterId, title: "Delivery Complete 🚚", message: "The delivery of '$foodName' is finished. Enjoy your meal!", type: "delivery_complete", postId: postId);
  }

  // ৬. ভলান্টিয়ার রিকোয়েস্ট (Donor পাবে)
  static Future<void> sendNewVolunteerRequestNotification({required String donorId, required String volunteerName, required String foodName, required String postId}) async {
    await _saveAndNotify(targetId: donorId, title: "Volunteer Interested! 🙋‍♂️", message: "$volunteerName wants to deliver '$foodName'.", type: "volunteer_request", postId: postId);
  }

  // ৭. ভলান্টিয়ারদের জন্য পিকআপ অ্যালার্ট
  static Future<void> sendVolunteerPickupNotification({required String foodName, required String address, required String postId}) async {
    await _saveAndNotify(targetId: "all_volunteers", title: "Pickup Needed! 🚲", message: "New donation '$foodName' ready for pickup at $address.", type: "pickup_available", postId: postId);
  }
}