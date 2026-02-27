//
// import 'dart:async';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/material.dart';
//
// class GenericAuthProvider extends ChangeNotifier {
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//   final FirebaseMessaging _fcm = FirebaseMessaging.instance;
//
//   // --- State Variables ---
//   bool isLoading = false;
//   String? selectedRole;
//   Map<String, dynamic>? userData;
//   User? _currentUser;
//
//   // --- Dashboard Stats ---
//   int totalDonations = 0;
//   int totalReceived = 0;
//   int totalDeliveries = 0;
//   int pendingCount = 0;
//   int totalPosts = 0;
//   int notificationCount = 0;
//
//   // --- Listeners ---
//   StreamSubscription? _notificationSubscription;
//   StreamSubscription? _postSubscription;
//   StreamSubscription? _requestSubscription;
//
//   User? get user => _currentUser ?? _auth.currentUser;
//
//   GenericAuthProvider() {
//     _auth.authStateChanges().listen((user) async {
//       _currentUser = user;
//       if (user != null) {
//         await fetchUserData();
//         _initRealTimeListeners();
//         saveDeviceToken();
//       } else {
//         _clearData();
//       }
//       notifyListeners();
//     });
//   }
//
//   // ================= 1. Real-time Listeners (Donor, Receiver & Volunteer) =================
//
//   void _initRealTimeListeners() {
//     _cancelAllSubscriptions();
//     if (user == null || selectedRole == null) return;
//
//     final uid = user!.uid;
//
//     // 1. Notification Listener (Based on Role)
//     if (selectedRole == 'donor') {
//       _notificationSubscription = _firestore
//           .collection('requests')
//           .where('donorId', isEqualTo: uid)
//           .where('status', isEqualTo: 'pending')
//           .snapshots().listen((snap) {
//         notificationCount = snap.docs.length;
//         notifyListeners();
//       });
//     } else if (selectedRole == 'receiver') {
//       _notificationSubscription = _firestore
//           .collection('requests')
//           .where('receiverId', isEqualTo: uid)
//           .where('status', whereIn: ['approved', 'received', 'delivered', 'rejected'])
//           .snapshots().listen((snap) {
//         notificationCount = snap.docs.length;
//         notifyListeners();
//       });
//     } else if (selectedRole == 'volunteer') {
//       _notificationSubscription = _firestore
//           .collection('requests')
//           .where('status', isEqualTo: 'approved')
//           .snapshots().listen((snap) {
//         // "Available" logic: status is approved and no volunteer is assigned yet
//         notificationCount = snap.docs.where((d) {
//           final data = d.data();
//           return data['volunteerId'] == null || data['volunteerId'] == "";
//         }).length;
//         notifyListeners();
//       });
//     }
//
//     // 2. Real-time Stats Listener
//     _requestSubscription = _firestore
//         .collection('requests')
//         .snapshots().listen((snap) {
//       _calculateStatsLocally(snap.docs, uid);
//     });
//
//     if (selectedRole == 'donor') {
//       _postSubscription = _firestore
//           .collection('posts')
//           .where('donorId', isEqualTo: uid)
//           .snapshots().listen((snap) {
//         totalPosts = snap.docs.length;
//         notifyListeners();
//       });
//     }
//   }
//
//   void _calculateStatsLocally(List<QueryDocumentSnapshot> docs, String uid) {
//     if (selectedRole == 'donor') {
//       totalDonations = docs.where((d) => d['donorId'] == uid && d['status'] == 'delivered').length;
//     } else if (selectedRole == 'receiver') {
//       pendingCount = docs.where((d) => d['receiverId'] == uid && d['status'] == 'pending').length;
//       totalReceived = docs.where((d) => d['receiverId'] == uid && ['approved', 'received', 'delivered'].contains(d['status'])).length;
//     } else if (selectedRole == 'volunteer') {
//       totalDeliveries = docs.where((d) => d['volunteerId'] == uid && d['status'] == 'delivered').length;
//       pendingCount = docs.where((d) => d['volunteerId'] == uid && d['status'] == 'received').length;
//     }
//     notifyListeners();
//   }
//
//   void _cancelAllSubscriptions() {
//     _notificationSubscription?.cancel();
//     _postSubscription?.cancel();
//     _requestSubscription?.cancel();
//   }
//
//   // ================= 2. Auth Operations =================
//
//   Future<String?> signup(String email, String password) async {
//     try {
//       _setLoading(true);
//       await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password.trim());
//       return null;
//     } on FirebaseAuthException catch (e) {
//       return e.message;
//     } finally {
//       _setLoading(false);
//     }
//   }
//
//   Future<String?> login(String email, String password) async {
//     try {
//       _setLoading(true);
//       await _auth.signInWithEmailAndPassword(email: email.trim(), password: password.trim());
//       await fetchUserData();
//       _initRealTimeListeners();
//       return null;
//     } on FirebaseAuthException catch (e) {
//       return e.message;
//     } finally {
//       _setLoading(false);
//     }
//   }
//
//   // ================= 3. User & Profile Management =================
//
//   Future<void> fetchUserData() async {
//     if (user == null) return;
//     try {
//       final doc = await _firestore.collection('accounts').doc(user!.uid).get();
//       if (doc.exists) {
//         userData = doc.data();
//         selectedRole = userData?['role']?.toString().toLowerCase();
//         await countUserStats();
//       }
//     } catch (e) {
//       debugPrint("Fetch Data Error: $e");
//     }
//   }
//
//   Future<void> countUserStats() async {
//     if (user == null || selectedRole == null) return;
//     try {
//       final querySnapshot = await _firestore.collection('requests').get();
//       _calculateStatsLocally(querySnapshot.docs, user!.uid);
//       if (selectedRole == 'donor') {
//         final postSnap = await _firestore.collection('posts').where('donorId', isEqualTo: user!.uid).get();
//         totalPosts = postSnap.docs.length;
//       }
//       notifyListeners();
//     } catch (e) {
//       debugPrint("Stats Calculation Error: $e");
//     }
//   }
//
//   Future<void> saveUserProfile(Map<String, dynamic> profileData) async {
//     if (user == null) return;
//     try {
//       _setLoading(true);
//       String? currentRole = selectedRole ?? userData?['role'];
//
//       await _firestore.collection('accounts').doc(user!.uid).set({
//         "role": currentRole,
//         "profile": { ...profileData, "completed": true },
//         "updatedAt": FieldValue.serverTimestamp(),
//       }, SetOptions(merge: true));
//
//       await fetchUserData();
//     } catch (e) {
//       rethrow;
//     } finally {
//       _setLoading(false);
//     }
//   }
//
//   Future<bool> isProfileCompleted() async {
//     if (user == null) return false;
//     try {
//       final doc = await _firestore.collection('accounts').doc(user!.uid).get();
//       if (doc.exists && doc.data() != null) {
//         final data = doc.data()!;
//         return data['profile'] != null && data['profile']['completed'] == true;
//       }
//       return false;
//     } catch (e) {
//       return false;
//     }
//   }
//
//   Future<void> saveUserRole(String role) async {
//     if (user == null) return;
//     try {
//       _setLoading(true);
//       String roleFormatted = role.trim().toLowerCase();
//       await _firestore.collection('accounts').doc(user!.uid).set({
//         "uid": user!.uid,
//         "email": user!.email,
//         "role": roleFormatted,
//         "updatedAt": FieldValue.serverTimestamp(),
//       }, SetOptions(merge: true));
//       selectedRole = roleFormatted;
//       _initRealTimeListeners();
//       notifyListeners();
//     } catch (e) {
//       debugPrint("Save Role Error: $e");
//     } finally {
//       _setLoading(false);
//     }
//   }
//
//   // ================= 4. Helpers & Cleanup =================
//
//   void resetNotificationCount() {
//     notificationCount = 0;
//     notifyListeners();
//   }
//
//   void _setLoading(bool value) {
//     isLoading = value;
//     notifyListeners();
//   }
//
//   void _clearData() {
//     userData = null;
//     selectedRole = null;
//     totalDonations = totalReceived = totalDeliveries = pendingCount = totalPosts = notificationCount = 0;
//     _cancelAllSubscriptions();
//     notifyListeners();
//   }
//
//   Future<void> logout() async {
//     _clearData();
//     await _auth.signOut();
//   }
//
//   Future<void> saveDeviceToken() async {
//     if (user == null) return;
//     try {
//       String? token = await _fcm.getToken();
//       if (token != null) {
//         await _firestore.collection('accounts').doc(user!.uid).set({'fcmToken': token}, SetOptions(merge: true));
//       }
//     } catch (_) {}
//   }
// }









import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

class GenericAuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  // --- State Variables ---
  bool isLoading = false;
  String? selectedRole;
  Map<String, dynamic>? userData;
  User? _currentUser;

  // Stats
  int contributionCount = 0;
  int points = 0;
  int notificationCount = 0;

  // Subscription management
  StreamSubscription? _notifSub;
  StreamSubscription? _userDocSub;

  User? get user => _currentUser ?? _auth.currentUser;

  GenericAuthProvider() {
    _auth.authStateChanges().listen((user) async {
      _currentUser = user;
      if (user != null) {
        await fetchUserData();
        await saveDeviceToken();
        _initRealTimeListeners();
        _updateOnlineStatus(true);
      } else {
        _clearData();
      }
      notifyListeners();
    });
  }

  // ================= 1. Auth Operations =================

  Future<String?> login(String email, String password) async {
    try {
      _setLoading(true);
      UserCredential credential = await _auth.signInWithEmailAndPassword(
          email: email.trim(),
          password: password.trim()
      );

      if (credential.user != null) {
        await fetchUserData();
        await saveDeviceToken();
        _initRealTimeListeners();
        _updateOnlineStatus(true);
        return null; // Success
      }
      return "User not found";
    } on FirebaseAuthException catch (e) {
      return e.message ?? "Authentication failed";
    } catch (e) {
      return "Something went wrong. Please try again.";
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> signup(String email, String password) async {
    try {
      _setLoading(true);
      await _auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password.trim()
      );
      return null; // Success
    } on FirebaseAuthException catch (e) {
      return e.message;
    } finally {
      _setLoading(false);
    }
  }

  // ================= 2. User & Profile Management =================

  Future<void> fetchUserData() async {
    if (user == null) return;
    try {
      final doc = await _firestore.collection('users').doc(user!.uid).get();
      if (doc.exists) {
        userData = doc.data();
        _syncLocalVariables();
      }
    } catch (e) {
      debugPrint("Fetch Data Error: $e");
    }
  }

  void _syncLocalVariables() {
    if (userData != null) {
      selectedRole = userData!['role']?.toString().toLowerCase();
      contributionCount = _toInt(userData!['contributionCount']);
      points = _toInt(userData!['points']);
      notifyListeners();
    }
  }

  // প্রোফাইল সেভ (Flat Database Structure)
  Future<void> saveUserProfile(Map<String, dynamic> profileData) async {
    if (user == null) return;
    try {
      _setLoading(true);
      final dataToSave = {
        ...profileData,
        "uid": user!.uid,
        "email": user!.email,
        "updatedAt": FieldValue.serverTimestamp(),
        "completed": true,
        "isOnline": true,
      };
      await _firestore.collection('users').doc(user!.uid).set(dataToSave, SetOptions(merge: true));
      await fetchUserData();
    } catch (e) {
      debugPrint("Save Profile Error: $e");
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // রোল সেভ মেথড
  Future<void> saveUserRole(String role) async {
    if (user == null) return;
    try {
      _setLoading(true);
      String roleFormatted = role.trim().toLowerCase();

      await _firestore.collection('users').doc(user!.uid).set({
        "uid": user!.uid,
        "email": user!.email,
        "role": roleFormatted,
        "updatedAt": FieldValue.serverTimestamp(),
        "completed": false,
      }, SetOptions(merge: true));

      selectedRole = roleFormatted;
      await fetchUserData();
      _initRealTimeListeners();
    } catch (e) {
      debugPrint("Save Role Error: $e");
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> isProfileCompleted() async {
    if (user == null) return false;
    try {
      // লেটেস্ট ডাটা নিশ্চিত করতে আবার ফেচ করা
      final doc = await _firestore.collection('users').doc(user!.uid).get();
      if (doc.exists) {
        return doc.data()?['completed'] == true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // ================= 3. FCM & Presence =================

  Future<void> saveDeviceToken() async {
    if (user == null) return;
    try {
      NotificationSettings settings = await _fcm.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        String? token = await _fcm.getToken();
        if (token != null) {
          await _firestore.collection('users').doc(user!.uid).set({
            'fcmToken': token,
            'lastTokenUpdate': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        }
      }
    } catch (e) {
      debugPrint("FCM Error: $e");
    }
  }

  void _updateOnlineStatus(bool status) {
    if (user == null) return;
    _firestore.collection('users').doc(user!.uid).update({
      "isOnline": status,
      "lastSeen": FieldValue.serverTimestamp(),
    }).catchError((e) => debugPrint("Status Update Error: $e"));
  }

  // ================= 4. Real-time Listeners =================

  void _initRealTimeListeners() {
    _cancelSubscriptions();
    if (user == null) return;

    _userDocSub = _firestore.collection('users').doc(user!.uid).snapshots().listen((snap) {
      if (snap.exists) {
        userData = snap.data();
        _syncLocalVariables();
      }
    });

    _setupNotificationListener();
  }

  void _setupNotificationListener() {
    if (selectedRole == null || user == null) return;
    _notifSub?.cancel();

    if (selectedRole == 'donor') {
      _notifSub = _firestore.collection('requests')
          .where('donorId', isEqualTo: user!.uid)
          .where('status', isEqualTo: 'pending')
          .snapshots().listen((snap) {
        notificationCount = snap.docs.length;
        notifyListeners();
      });
    } else if (selectedRole == 'receiver') {
      _notifSub = _firestore.collection('requests')
          .where('receiverId', isEqualTo: user!.uid)
          .where('status', isEqualTo: 'approved')
          .snapshots().listen((snap) {
        notificationCount = snap.docs.length;
        notifyListeners();
      });
    } else if (selectedRole == 'volunteer') {
      _notifSub = _firestore.collection('requests')
          .where('status', isEqualTo: 'approved')
          .snapshots().listen((snap) {
        notificationCount = snap.docs.where((d) => d['volunteerId'] == null || d['volunteerId'] == "").length;
        notifyListeners();
      });
    }
  }

  // ================= 5. Helpers & Cleanup =================

  int _toInt(dynamic val) {
    if (val == null) return 0;
    if (val is int) return val;
    return int.tryParse(val.toString()) ?? 0;
  }

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  void _cancelSubscriptions() {
    _notifSub?.cancel();
    _userDocSub?.cancel();
  }

  void _clearData() {
    _cancelSubscriptions();
    userData = null;
    selectedRole = null;
    contributionCount = points = notificationCount = 0;
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      if (user != null) {
        await _firestore.collection('users').doc(user!.uid).update({"isOnline": false});
      }
      _clearData();
      await _auth.signOut();
    } catch (e) {
      debugPrint("Logout Error: $e");
    }
  }
}