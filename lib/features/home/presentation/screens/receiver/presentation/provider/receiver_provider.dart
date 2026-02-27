// // // //
// // // //
// // // // import 'dart:async';
// // // // import 'package:cloud_firestore/cloud_firestore.dart';
// // // // import 'package:flutter/material.dart';
// // // // import 'package:firebase_auth/firebase_auth.dart';
// // // // import '../../../../../../auth/data/model/post_model.dart';
// // // //
// // // // class ReceiverProvider extends ChangeNotifier {
// // // //   final FirebaseFirestore _db = FirebaseFirestore.instance;
// // // //   final FirebaseAuth _auth = FirebaseAuth.instance;
// // // //
// // // //   bool _isLoading = false;
// // // //   bool get isLoading => _isLoading;
// // // //
// // // //   List<PostModel> _allPosts = [];
// // // //   Map<String, Map<String, dynamic>> _requestInfoMap = {};
// // // //   Map<String, bool> isRequesting = {};
// // // //
// // // //   StreamSubscription? _postsSub;
// // // //   StreamSubscription? _requestsSub;
// // // //
// // // //   Set<String> get myRequestIds => _requestInfoMap.keys.toSet();
// // // //
// // // //   // --- ট্যাব ফিল্টারিং লজিক ---
// // // //
// // // //   List<PostModel> get pendingPosts {
// // // //     final filtered = _allPosts
// // // //         .where((p) => _requestInfoMap[p.postId]?['status'] == 'pending')
// // // //         .map((p) => _injectRequestData(p))
// // // //         .toList();
// // // //     filtered.sort((a, b) => _compareDates(a.postId, b.postId));
// // // //     return filtered;
// // // //   }
// // // //
// // // //   List<PostModel> get approvedPosts {
// // // //     final filtered = _allPosts
// // // //         .where((p) {
// // // //       final s = _requestInfoMap[p.postId]?['status'];
// // // //       return s == 'approved' || s == 'delivered' || s == 'ongoing' || s == 'completed';
// // // //     })
// // // //         .map((p) => _injectRequestData(p))
// // // //         .toList();
// // // //     filtered.sort((a, b) => _compareDates(a.postId, b.postId));
// // // //     return filtered;
// // // //   }
// // // //
// // // //   List<PostModel> get rejectedPosts {
// // // //     final filtered = _allPosts
// // // //         .where((p) => _requestInfoMap[p.postId]?['status'] == 'rejected')
// // // //         .map((p) => _injectRequestData(p))
// // // //         .toList();
// // // //     filtered.sort((a, b) => _compareDates(a.postId, b.postId));
// // // //     return filtered;
// // // //   }
// // // //
// // // //   List<PostModel> get availablePostsForMe {
// // // //     return _allPosts.where((post) {
// // // //       final int remaining = int.tryParse(post.remainingPersons) ?? 0;
// // // //       // লজিক: স্ট্যাটাস 'available' হতে হবে এবং খাবার সংখ্যা ০ এর বেশি হতে হবে।
// // // //       // Partial এলাউড হলে ইউজার বার বার রিকোয়েস্ট করতে পারবে যতক্ষণ খাবার বাকি থাকে।
// // // //       final bool isAvailable = post.status == 'available' && remaining > 0;
// // // //       return isAvailable;
// // // //     }).toList();
// // // //   }
// // // //
// // // //   int _compareDates(String idA, String idB) {
// // // //     final timeA = _requestInfoMap[idA]?['createdAt'] as Timestamp?;
// // // //     final timeB = _requestInfoMap[idB]?['createdAt'] as Timestamp?;
// // // //     if (timeA == null) return 1;
// // // //     if (timeB == null) return -1;
// // // //     return timeB.compareTo(timeA);
// // // //   }
// // // //
// // // //   PostModel _injectRequestData(PostModel p) {
// // // //     final info = _requestInfoMap[p.postId];
// // // //     if (info != null) {
// // // //       p.status = info['status'] ?? p.status;
// // // //       p.deliveryStatus = info['deliverystatus'] ?? 'pending';
// // // //     }
// // // //     return p;
// // // //   }
// // // //
// // // //   void fetchAllPosts() {
// // // //     final uid = _auth.currentUser?.uid;
// // // //     if (uid == null) return;
// // // //
// // // //     _isLoading = true;
// // // //     notifyListeners();
// // // //
// // // //     _requestsSub?.cancel();
// // // //     _requestsSub = _db.collection('requests')
// // // //         .where('receiverId', isEqualTo: uid)
// // // //         .snapshots().listen((snapshot) {
// // // //       _requestInfoMap.clear();
// // // //       for (var doc in snapshot.docs) {
// // // //         final data = doc.data();
// // // //         _requestInfoMap[data['postId']] = {
// // // //           'requestId': doc.id,
// // // //           'status': data['status'] ?? 'pending',
// // // //           'deliverystatus': data['deliverystatus'] ?? 'pending',
// // // //           'createdAt': data['createdAt'] ?? Timestamp.now(),
// // // //           'requestedQuantity': data['requestedQuantity'] ?? 1,
// // // //         };
// // // //       }
// // // //       notifyListeners();
// // // //     });
// // // //
// // // //     _postsSub?.cancel();
// // // //     _postsSub = _db.collection('posts')
// // // //         .orderBy('createdAt', descending: true)
// // // //         .snapshots().listen((snapshot) {
// // // //       _allPosts = snapshot.docs.map((doc) => PostModel.fromSnapshot(doc)).toList();
// // // //       _isLoading = false;
// // // //       notifyListeners();
// // // //     }, onError: (e) {
// // // //       _isLoading = false;
// // // //       notifyListeners();
// // // //     });
// // // //   }
// // // //
// // // //   // 🔥 প্রফেশনাল রিকোয়েস্ট লজিক (Stock & Validation Enhanced)
// // // //   Future<bool> sendRequest(String postId, String donorId, {required int requestedQuantity}) async {
// // // //     final uid = _auth.currentUser?.uid;
// // // //     if (uid == null) return false;
// // // //
// // // //     // ১. ইনপুট ভ্যালিডেশন: ০ বা মাইনাস সংখ্যা রিকোয়েস্ট করা যাবে না।
// // // //     if (requestedQuantity <= 0) {
// // // //       debugPrint("Validation Error: Quantity must be greater than 0");
// // // //       return false;
// // // //     }
// // // //
// // // //     setRequesting(postId, true);
// // // //
// // // //     try {
// // // //       // ২. ডাটাবেস থেকে বর্তমান সংখ্যা এবং স্ট্যাটাস চেক করা (যাতে ওভার-অর্ডার না হয়)
// // // //       final postDoc = await _db.collection('posts').doc(postId).get();
// // // //       if (!postDoc.exists) return false;
// // // //
// // // //       final data = postDoc.data()!;
// // // //       int currentRemaining = int.tryParse(data['remainingPersons']?.toString() ?? '0') ?? 0;
// // // //       String status = data['status'] ?? 'available';
// // // //
// // // //       // ৩. স্টক ও স্ট্যাটাস ভ্যালিডেশন
// // // //       if (status != 'available' || currentRemaining <= 0) {
// // // //         debugPrint("Error: Food is no longer available.");
// // // //         return false;
// // // //       }
// // // //
// // // //       if (requestedQuantity > currentRemaining) {
// // // //         debugPrint("Error: Cannot request more than available stock.");
// // // //         return false;
// // // //       }
// // // //
// // // //       WriteBatch batch = _db.batch();
// // // //       DocumentReference reqRef = _db.collection('requests').doc();
// // // //
// // // //       // ৪. রিকোয়েস্ট কালেকশনে ডাটা সেভ
// // // //       batch.set(reqRef, {
// // // //         "requestId": reqRef.id,
// // // //         "postId": postId,
// // // //         "donorId": donorId,
// // // //         "receiverId": uid,
// // // //         "status": "pending",
// // // //         "deliverystatus": "pending",
// // // //         "requestedQuantity": requestedQuantity,
// // // //         "createdAt": FieldValue.serverTimestamp(),
// // // //       });
// // // //
// // // //       // ৫. পোস্টে রিকোয়েস্টারের আইডি যোগ করা
// // // //       batch.update(_db.collection('posts').doc(postId), {
// // // //         "requestedBy": FieldValue.arrayUnion([uid])
// // // //       });
// // // //
// // // //       await batch.commit();
// // // //       return true; // রিকোয়েস্ট সফল
// // // //     } catch (e) {
// // // //       debugPrint("Critical Error in sendRequest: $e");
// // // //       return false;
// // // //     } finally {
// // // //       setRequesting(postId, false);
// // // //     }
// // // //   }
// // // //
// // // //   void setRequesting(String postId, bool v) {
// // // //     isRequesting[postId] = v;
// // // //     notifyListeners();
// // // //   }
// // // //
// // // //   @override
// // // //   void dispose() {
// // // //     _postsSub?.cancel();
// // // //     _requestsSub?.cancel();
// // // //     super.dispose();
// // // //   }
// // // // }
// // //
// // //
// // // //
// // // // import 'dart:async';
// // // // import 'package:cloud_firestore/cloud_firestore.dart';
// // // // import 'package:flutter/material.dart';
// // // // import 'package:firebase_auth/firebase_auth.dart';
// // // // import '../../../../../../auth/data/model/post_model.dart';
// // // //
// // // // class ReceiverProvider extends ChangeNotifier {
// // // //   final FirebaseFirestore _db = FirebaseFirestore.instance;
// // // //   final FirebaseAuth _auth = FirebaseAuth.instance;
// // // //
// // // //   bool _isLoading = false;
// // // //   bool get isLoading => _isLoading;
// // // //
// // // //   List<PostModel> _allPosts = [];
// // // //   Map<String, Map<String, dynamic>> _requestInfoMap = {};
// // // //   Map<String, bool> isRequesting = {};
// // // //
// // // //   StreamSubscription? _postsSub;
// // // //   StreamSubscription? _requestsSub;
// // // //
// // // //   // --- Filter Logic ---
// // // //   List<PostModel> get availablePostsForMe {
// // // //     return _allPosts.where((post) {
// // // //       final int remaining = int.tryParse(post.remainingPersons) ?? 0;
// // // //       // খাবার লিস্টে দেখাবে যদি:
// // // //       // ১. স্ট্যাটাস 'available' হয়
// // // //       // ২. অবশিষ্ট খাবার ০ এর বেশি থাকে
// // // //       return post.status == 'available' && remaining > 0;
// // // //     }).toList();
// // // //   }
// // // //
// // // //   // ট্যাব ফিল্টারিং লজিক (Pending/Approved/Rejected)
// // // //   List<PostModel> get pendingPosts => _getFilteredPosts('pending');
// // // //   List<PostModel> get approvedPosts {
// // // //     final statuses = ['approved', 'delivered', 'ongoing', 'completed'];
// // // //     final filtered = _allPosts
// // // //         .where((p) => statuses.contains(_requestInfoMap[p.postId]?['status']))
// // // //         .map((p) => _injectRequestData(p))
// // // //         .toList();
// // // //     filtered.sort((a, b) => _compareDates(a.postId, b.postId));
// // // //     return filtered;
// // // //   }
// // // //   List<PostModel> get rejectedPosts => _getFilteredPosts('rejected');
// // // //
// // // //   List<PostModel> _getFilteredPosts(String status) {
// // // //     final filtered = _allPosts
// // // //         .where((p) => _requestInfoMap[p.postId]?['status'] == status)
// // // //         .map((p) => _injectRequestData(p))
// // // //         .toList();
// // // //     filtered.sort((a, b) => _compareDates(a.postId, b.postId));
// // // //     return filtered;
// // // //   }
// // // //
// // // //   int _compareDates(String idA, String idB) {
// // // //     final timeA = _requestInfoMap[idA]?['createdAt'] as Timestamp?;
// // // //     final timeB = _requestInfoMap[idB]?['createdAt'] as Timestamp?;
// // // //     if (timeA == null) return 1;
// // // //     if (timeB == null) return -1;
// // // //     return timeB.compareTo(timeA);
// // // //   }
// // // //
// // // //   PostModel _injectRequestData(PostModel p) {
// // // //     final info = _requestInfoMap[p.postId];
// // // //     if (info != null) {
// // // //       p.status = info['status'] ?? p.status;
// // // //       p.deliveryStatus = info['deliverystatus'] ?? 'pending';
// // // //     }
// // // //     return p;
// // // //   }
// // // //
// // // //   void fetchAllPosts() {
// // // //     final uid = _auth.currentUser?.uid;
// // // //     if (uid == null) return;
// // // //     _isLoading = true;
// // // //     notifyListeners();
// // // //
// // // //     _requestsSub?.cancel();
// // // //     _requestsSub = _db.collection('requests')
// // // //         .where('receiverId', isEqualTo: uid)
// // // //         .snapshots().listen((snapshot) {
// // // //       _requestInfoMap.clear();
// // // //       for (var doc in snapshot.docs) {
// // // //         final data = doc.data();
// // // //         _requestInfoMap[data['postId']] = {
// // // //           'status': data['status'] ?? 'pending',
// // // //           'deliverystatus': data['deliverystatus'] ?? 'pending',
// // // //           'createdAt': data['createdAt'] ?? Timestamp.now(),
// // // //         };
// // // //       }
// // // //       notifyListeners();
// // // //     });
// // // //
// // // //     _postsSub?.cancel();
// // // //     _postsSub = _db.collection('posts')
// // // //         .orderBy('createdAt', descending: true)
// // // //         .snapshots().listen((snapshot) {
// // // //       _allPosts = snapshot.docs.map((doc) => PostModel.fromSnapshot(doc)).toList();
// // // //       _isLoading = false;
// // // //       notifyListeners();
// // // //     });
// // // //   }
// // // //
// // // //   // 🔥 রিকোয়েস্ট পাঠানোর প্রো লজিক
// // // //   Future<bool> sendRequest(String postId, String donorId, {required int requestedQuantity}) async {
// // // //     final uid = _auth.currentUser?.uid;
// // // //     if (uid == null || requestedQuantity <= 0) return false;
// // // //
// // // //     setRequesting(postId, true);
// // // //     try {
// // // //       // ১. লেটেস্ট ডাটাবেস চেক (যাতে ওভার-অর্ডারিং না হয়)
// // // //       final postDoc = await _db.collection('posts').doc(postId).get();
// // // //       if (!postDoc.exists) return false;
// // // //
// // // //       int currentRemaining = int.tryParse(postDoc.data()?['remainingPersons']?.toString() ?? '0') ?? 0;
// // // //
// // // //       if (currentRemaining < requestedQuantity) {
// // // //         debugPrint("Not enough food available");
// // // //         return false;
// // // //       }
// // // //
// // // //       WriteBatch batch = _db.batch();
// // // //       DocumentReference reqRef = _db.collection('requests').doc();
// // // //
// // // //       // রিকোয়েস্ট তৈরি
// // // //       batch.set(reqRef, {
// // // //         "requestId": reqRef.id,
// // // //         "postId": postId,
// // // //         "donorId": donorId,
// // // //         "receiverId": uid,
// // // //         "status": "pending",
// // // //         "deliverystatus": "pending",
// // // //         "requestedQuantity": requestedQuantity,
// // // //         "createdAt": FieldValue.serverTimestamp(),
// // // //       });
// // // //
// // // //       // পোস্ট আপডেট (requestedBy লিস্টে নাম তোলা)
// // // //       batch.update(_db.collection('posts').doc(postId), {
// // // //         "requestedBy": FieldValue.arrayUnion([uid])
// // // //       });
// // // //
// // // //       await batch.commit();
// // // //       return true;
// // // //     } catch (e) {
// // // //       return false;
// // // //     } finally {
// // // //       setRequesting(postId, false);
// // // //     }
// // // //   }
// // // //
// // // //   void setRequesting(String postId, bool v) {
// // // //     isRequesting[postId] = v;
// // // //     notifyListeners();
// // // //   }
// // // //
// // // //   @override
// // // //   void dispose() {
// // // //     _postsSub?.cancel();
// // // //     _requestsSub?.cancel();
// // // //     super.dispose();
// // // //   }
// // // // }
// // //
// // //
// // // //
// // // // import 'dart:async';
// // // // import 'package:cloud_firestore/cloud_firestore.dart';
// // // // import 'package:flutter/material.dart';
// // // // import 'package:firebase_auth/firebase_auth.dart';
// // // // import '../../../../../../auth/data/model/post_model.dart';
// // // //
// // // // class ReceiverProvider extends ChangeNotifier {
// // // //   final FirebaseFirestore _db = FirebaseFirestore.instance;
// // // //   final FirebaseAuth _auth = FirebaseAuth.instance;
// // // //
// // // //   bool _isLoading = false;
// // // //   bool get isLoading => _isLoading;
// // // //
// // // //   List<PostModel> _allPosts = [];
// // // //   Map<String, Map<String, dynamic>> _requestInfoMap = {};
// // // //   Map<String, bool> isRequesting = {};
// // // //
// // // //   StreamSubscription? _postsSub;
// // // //   StreamSubscription? _requestsSub;
// // // //
// // // //   List<PostModel> get availablePostsForMe => _allPosts.where((post) {
// // // //     final int remaining = int.tryParse(post.remainingPersons) ?? 0;
// // // //     return post.status == 'available' && remaining > 0;
// // // //   }).toList();
// // // //
// // // //   List<PostModel> get pendingPosts => _getFilteredPosts('pending');
// // // //   List<PostModel> get approvedPosts {
// // // //     final statuses = ['approved', 'delivered', 'ongoing', 'completed'];
// // // //     return _allPosts
// // // //         .where((p) => statuses.contains(_requestInfoMap[p.postId]?['status']))
// // // //         .map((p) => _injectRequestData(p))
// // // //         .toList();
// // // //   }
// // // //   List<PostModel> get rejectedPosts => _getFilteredPosts('rejected');
// // // //
// // // //   List<PostModel> _getFilteredPosts(String status) {
// // // //     return _allPosts
// // // //         .where((p) => _requestInfoMap[p.postId]?['status'] == status)
// // // //         .map((p) => _injectRequestData(p))
// // // //         .toList();
// // // //   }
// // // //
// // // //   PostModel _injectRequestData(PostModel p) {
// // // //     final info = _requestInfoMap[p.postId];
// // // //     if (info != null) {
// // // //       p.status = info['status'] ?? p.status;
// // // //       p.deliveryStatus = info['deliveryStatus'] ?? 'pending';
// // // //     }
// // // //     return p;
// // // //   }
// // // //
// // // //   void fetchAllPosts() {
// // // //     final uid = _auth.currentUser?.uid;
// // // //     if (uid == null) return;
// // // //     _isLoading = true;
// // // //     notifyListeners();
// // // //
// // // //     _requestsSub?.cancel();
// // // //     _requestsSub = _db.collection('requests')
// // // //         .where('receiverId', isEqualTo: uid)
// // // //         .snapshots().listen((snapshot) {
// // // //       _requestInfoMap.clear();
// // // //       for (var doc in snapshot.docs) {
// // // //         final data = doc.data();
// // // //         _requestInfoMap[data['postId']] = {
// // // //           'requestId': doc.id, // রিকোয়েস্ট আইডি সেভ করছি ক্যানসেল করার জন্য
// // // //           'status': data['status'] ?? 'pending',
// // // //           'deliveryStatus': data['deliveryStatus'] ?? 'pending',
// // // //           'createdAt': data['createdAt'] ?? Timestamp.now(),
// // // //         };
// // // //       }
// // // //       notifyListeners();
// // // //     });
// // // //
// // // //     _postsSub?.cancel();
// // // //     _postsSub = _db.collection('posts')
// // // //         .orderBy('createdAt', descending: true)
// // // //         .snapshots().listen((snapshot) {
// // // //       _allPosts = snapshot.docs.map((doc) => PostModel.fromSnapshot(doc)).toList();
// // // //       _isLoading = false;
// // // //       notifyListeners();
// // // //     });
// // // //   }
// // // //
// // // //   // --- নতুন মেথড: রিকোয়েস্ট ক্যানসেল করা ---
// // // //   // Future<bool> cancelRequest(String postId) async {
// // // //   //   final uid = _auth.currentUser?.uid;
// // // //   //   final requestId = _requestInfoMap[postId]?['requestId'];
// // // //   //
// // // //   //   if (uid == null || requestId == null) return false;
// // // //   //
// // // //   //   try {
// // // //   //     WriteBatch batch = _db.batch();
// // // //   //
// // // //   //     // ১. রিকোয়েস্ট ডিলিট করা
// // // //   //     batch.delete(_db.collection('requests').doc(requestId));
// // // //   //
// // // //   //     // ২. পোস্টের requestedBy থেকে নিজের আইডি রিমুভ করা
// // // //   //     batch.update(_db.collection('posts').doc(postId), {
// // // //   //       "requestedBy": FieldValue.arrayRemove([uid])
// // // //   //     });
// // // //   //
// // // //   //     await batch.commit();
// // // //   //     return true;
// // // //   //   } catch (e) {
// // // //   //     debugPrint("Cancel Error: $e");
// // // //   //     return false;
// // // //   //   }
// // // //   // }
// // // //   Future<bool> cancelRequest(String postId) async {
// // // //     try {
// // // //       final uid = _auth.currentUser?.uid;
// // // //       // আপনার প্রোভাইডারে থাকা ম্যাপ থেকে requestId বের করা
// // // //       final String? requestId = _requestInfoMap[postId]?['requestId'];
// // // //
// // // //       if (uid == null || requestId == null) return false;
// // // //
// // // //       WriteBatch batch = _db.batch();
// // // //
// // // //       // ১. রিকোয়েস্ট ডিলিট করা
// // // //       batch.delete(_db.collection('requests').doc(requestId));
// // // //
// // // //       // ২. পোস্টের requestedBy লিস্ট থেকে নিজের নাম সরানো (যাতে আবার রিকোয়েস্ট করা যায়)
// // // //       batch.update(_db.collection('posts').doc(postId), {
// // // //         "requestedBy": FieldValue.arrayRemove([uid])
// // // //       });
// // // //
// // // //       await batch.commit();
// // // //       return true;
// // // //     } catch (e) {
// // // //       debugPrint("Cancel Error: $e");
// // // //       return false;
// // // //     }
// // // //   }
// // // //   Future<bool> sendRequest(String postId, String donorId, {required int requestedQuantity}) async {
// // // //     final uid = _auth.currentUser?.uid;
// // // //     if (uid == null) return false;
// // // //
// // // //     isRequesting[postId] = true;
// // // //     notifyListeners();
// // // //
// // // //     try {
// // // //       WriteBatch batch = _db.batch();
// // // //       DocumentReference reqRef = _db.collection('requests').doc();
// // // //
// // // //       batch.set(reqRef, {
// // // //         "requestId": reqRef.id,
// // // //         "postId": postId,
// // // //         "donorId": donorId,
// // // //         "receiverId": uid,
// // // //         "status": "pending",
// // // //         "deliveryStatus": "pending",
// // // //         "requestedQuantity": requestedQuantity,
// // // //         "createdAt": FieldValue.serverTimestamp(),
// // // //       });
// // // //
// // // //       batch.update(_db.collection('posts').doc(postId), {
// // // //         "requestedBy": FieldValue.arrayUnion([uid])
// // // //       });
// // // //
// // // //       await batch.commit();
// // // //       return true;
// // // //     } catch (e) {
// // // //       return false;
// // // //     } finally {
// // // //       isRequesting[postId] = false;
// // // //       notifyListeners();
// // // //     }
// // // //   }
// // // //
// // // //   @override
// // // //   void dispose() {
// // // //     _postsSub?.cancel();
// // // //     _requestsSub?.cancel();
// // // //     super.dispose();
// // // //   }
// // // // }
// // //
// // //
// // // import 'dart:async';
// // // import 'package:cloud_firestore/cloud_firestore.dart';
// // // import 'package:flutter/material.dart';
// // // import 'package:firebase_auth/firebase_auth.dart';
// // // import '../../../../../../auth/data/model/post_model.dart';
// // //
// // // class ReceiverProvider extends ChangeNotifier {
// // //   final FirebaseFirestore _db = FirebaseFirestore.instance;
// // //   final FirebaseAuth _auth = FirebaseAuth.instance;
// // //
// // //   bool _isLoading = false;
// // //   bool get isLoading => _isLoading;
// // //
// // //   List<PostModel> _allPosts = [];
// // //   Map<String, Map<String, dynamic>> _requestInfoMap = {};
// // //   Map<String, bool> isRequesting = {};
// // //
// // //   StreamSubscription? _postsSub;
// // //   StreamSubscription? _requestsSub;
// // //
// // //   // হেল্পার ফিল্টার: শুধু সেই পোস্টগুলো দেখাবে যেগুলোর জন্য রিকোয়েস্ট ম্যাপে ডাটা আছে
// // //   List<PostModel> _getFilteredPosts(String status) {
// // //     return _allPosts
// // //         .where((p) => _requestInfoMap.containsKey(p.postId))
// // //         .where((p) => _requestInfoMap[p.postId]?['status'] == status)
// // //         .map((p) => _injectRequestData(p))
// // //         .toList();
// // //   }
// // //
// // //   List<PostModel> get pendingPosts => _getFilteredPosts('pending');
// // //
// // //   List<PostModel> get approvedPosts {
// // //     final statuses = ['approved', 'delivered', 'ongoing', 'completed'];
// // //     return _allPosts
// // //         .where((p) => _requestInfoMap.containsKey(p.postId))
// // //         .where((p) => statuses.contains(_requestInfoMap[p.postId]?['status']))
// // //         .map((p) => _injectRequestData(p))
// // //         .toList();
// // //   }
// // //
// // //   List<PostModel> get rejectedPosts => _getFilteredPosts('rejected');
// // //
// // //   PostModel _injectRequestData(PostModel p) {
// // //     final info = _requestInfoMap[p.postId];
// // //     if (info != null) {
// // //       p.status = info['status'] ?? 'pending';
// // //       p.deliveryStatus = info['deliveryStatus'] ?? 'pending';
// // //     }
// // //     return p;
// // //   }
// // //
// // //   void fetchAllPosts() {
// // //     final uid = _auth.currentUser?.uid;
// // //     if (uid == null) return;
// // //     _isLoading = true;
// // //     notifyListeners();
// // //
// // //     _requestsSub?.cancel();
// // //     _requestsSub = _db.collection('requests')
// // //         .where('receiverId', isEqualTo: uid)
// // //         .snapshots().listen((snapshot) {
// // //       _requestInfoMap = {};
// // //       for (var doc in snapshot.docs) {
// // //         final data = doc.data();
// // //         _requestInfoMap[data['postId']] = {
// // //           'requestId': doc.id,
// // //           'status': data['status'] ?? 'pending',
// // //           'deliveryStatus': data['deliveryStatus'] ?? 'pending',
// // //           'createdAt': data['createdAt'] ?? Timestamp.now(),
// // //         };
// // //       }
// // //       notifyListeners();
// // //     });
// // //
// // //     _postsSub?.cancel();
// // //     _postsSub = _db.collection('posts')
// // //         .orderBy('createdAt', descending: true)
// // //         .snapshots().listen((snapshot) {
// // //       _allPosts = snapshot.docs.map((doc) => PostModel.fromSnapshot(doc)).toList();
// // //       _isLoading = false;
// // //       notifyListeners();
// // //     });
// // //   }
// // //
// // //   // 🔥 রিকোয়েস্ট ক্যানসেল লজিক (লোকাল রিমুভাল সহ)
// // //   Future<bool> cancelRequest(String postId) async {
// // //     try {
// // //       final uid = _auth.currentUser?.uid;
// // //       final String? requestId = _requestInfoMap[postId]?['requestId'];
// // //
// // //       if (uid == null || requestId == null) return false;
// // //
// // //       // ১. ডাটাবেস আপডেট হওয়ার আগেই লোকাল ম্যাপ থেকে রিমুভ করা (UI থেকে সাথে সাথে চলে যাবে)
// // //       _requestInfoMap.remove(postId);
// // //       notifyListeners();
// // //
// // //       WriteBatch batch = _db.batch();
// // //
// // //       // ২. রিকোয়েস্ট ডকুমেন্ট ডিলিট করা
// // //       batch.delete(_db.collection('requests').doc(requestId));
// // //
// // //       // ৩. অরিজিনাল পোস্ট থেকে রিকোয়েস্ট আইডির নাম সরানো
// // //       batch.update(_db.collection('posts').doc(postId), {
// // //         "requestedBy": FieldValue.arrayRemove([uid])
// // //       });
// // //
// // //       await batch.commit();
// // //       return true;
// // //     } catch (e) {
// // //       debugPrint("Cancel Error: $e");
// // //       fetchAllPosts(); // এরর হলে ডাটা আবার রিফ্রেশ করা
// // //       return false;
// // //     }
// // //   }
// // //
// // //   Future<bool> sendRequest(String postId, String donorId, {required int requestedQuantity}) async {
// // //     final uid = _auth.currentUser?.uid;
// // //     if (uid == null) return false;
// // //     isRequesting[postId] = true;
// // //     notifyListeners();
// // //     try {
// // //       WriteBatch batch = _db.batch();
// // //       DocumentReference reqRef = _db.collection('requests').doc();
// // //       batch.set(reqRef, {
// // //         "requestId": reqRef.id,
// // //         "postId": postId,
// // //         "donorId": donorId,
// // //         "receiverId": uid,
// // //         "status": "pending",
// // //         "deliveryStatus": "pending",
// // //         "requestedQuantity": requestedQuantity,
// // //         "createdAt": FieldValue.serverTimestamp(),
// // //       });
// // //       batch.update(_db.collection('posts').doc(postId), {
// // //         "requestedBy": FieldValue.arrayUnion([uid])
// // //       });
// // //       await batch.commit();
// // //       return true;
// // //     } catch (e) { return false; }
// // //     finally {
// // //       isRequesting[postId] = false;
// // //       notifyListeners();
// // //     }
// // //   }
// // //
// // //   @override
// // //   void dispose() {
// // //     _postsSub?.cancel();
// // //     _requestsSub?.cancel();
// // //     super.dispose();
// // //   }
// // // }
// // //
// // //
// // // import 'dart:async';
// // // import 'package:cloud_firestore/cloud_firestore.dart';
// // // import 'package:flutter/material.dart';
// // // import 'package:firebase_auth/firebase_auth.dart';
// // // import '../../../../../../auth/data/model/post_model.dart';
// // //
// // // class ReceiverProvider extends ChangeNotifier {
// // //   final FirebaseFirestore _db = FirebaseFirestore.instance;
// // //   final FirebaseAuth _auth = FirebaseAuth.instance;
// // //
// // //   bool _isLoading = false;
// // //   bool get isLoading => _isLoading;
// // //
// // //   List<PostModel> _allPosts = [];
// // //   Map<String, Map<String, dynamic>> _requestInfoMap = {};
// // //   Map<String, bool> isRequesting = {};
// // //
// // //   StreamSubscription? _postsSub;
// // //   StreamSubscription? _requestsSub;
// // //
// // //   // 🔥 ১. availablePostsForMe লজিক ফিক্স:
// // //   // - স্ট্যাটাস 'available' হতে হবে
// // //   // - অবশিষ্ট খাবার থাকতে হবে
// // //   // - ইউজার নিজে অলরেডি রিকোয়েস্ট করেননি এমন হতে হবে
// // //   List<PostModel> get availablePostsForMe {
// // //     final uid = _auth.currentUser?.uid;
// // //     return _allPosts.where((post) {
// // //       final int remaining = int.tryParse(post.remainingPersons.toString()) ?? 0;
// // //
// // //       // চেক ১: খাবার কি এখনো অবশিষ্ট আছে?
// // //       bool isAvailable = post.status == 'available' && remaining > 0;
// // //
// // //       // চেক ২: ইউজার কি অলরেডি এই পোস্টে রিকোয়েস্ট পাঠিয়েছেন?
// // //       // (পোস্টের requestedBy লিস্টে ইউজারের UID আছে কি না চেক)
// // //       bool alreadyRequested = post.requestedBy.contains(uid) || _requestInfoMap.containsKey(post.postId);
// // //
// // //       return isAvailable && !alreadyRequested;
// // //     }).toList();
// // //   }
// // //
// // //   // ট্যাব ফিল্টারিং লজিক (Pending/Approved/Rejected)
// // //   List<PostModel> _getFilteredPosts(String status) {
// // //     return _allPosts
// // //         .where((p) => _requestInfoMap.containsKey(p.postId))
// // //         .where((p) => _requestInfoMap[p.postId]?['status'] == status)
// // //         .map((p) => _injectRequestData(p))
// // //         .toList();
// // //   }
// // //
// // //   List<PostModel> get pendingPosts => _getFilteredPosts('pending');
// // //
// // //   List<PostModel> get approvedPosts {
// // //     final statuses = ['approved', 'delivered', 'ongoing', 'completed'];
// // //     return _allPosts
// // //         .where((p) => _requestInfoMap.containsKey(p.postId))
// // //         .where((p) => statuses.contains(_requestInfoMap[p.postId]?['status']))
// // //         .map((p) => _injectRequestData(p))
// // //         .toList();
// // //   }
// // //
// // //   List<PostModel> get rejectedPosts => _getFilteredPosts('rejected');
// // //
// // //   PostModel _injectRequestData(PostModel p) {
// // //     final info = _requestInfoMap[p.postId];
// // //     if (info != null) {
// // //       p.status = info['status'] ?? 'pending';
// // //       p.deliveryStatus = info['deliveryStatus'] ?? 'pending';
// // //     }
// // //     return p;
// // //   }
// // //
// // //   void fetchAllPosts() {
// // //     final uid = _auth.currentUser?.uid;
// // //     if (uid == null) return;
// // //     _isLoading = true;
// // //     notifyListeners();
// // //
// // //     _requestsSub?.cancel();
// // //     _requestsSub = _db.collection('requests')
// // //         .where('receiverId', isEqualTo: uid)
// // //         .snapshots().listen((snapshot) {
// // //       _requestInfoMap = {};
// // //       for (var doc in snapshot.docs) {
// // //         final data = doc.data();
// // //         _requestInfoMap[data['postId']] = {
// // //           'requestId': doc.id,
// // //           'status': data['status'] ?? 'pending',
// // //           'deliveryStatus': data['deliveryStatus'] ?? 'pending',
// // //           'createdAt': data['createdAt'] ?? Timestamp.now(),
// // //         };
// // //       }
// // //       notifyListeners();
// // //     });
// // //
// // //     _postsSub?.cancel();
// // //     _postsSub = _db.collection('posts')
// // //         .orderBy('createdAt', descending: true)
// // //         .snapshots().listen((snapshot) {
// // //       _allPosts = snapshot.docs.map((doc) => PostModel.fromSnapshot(doc)).toList();
// // //       _isLoading = false;
// // //       notifyListeners();
// // //     });
// // //   }
// // //
// // //   // --- ক্যানসেল রিকোয়েস্ট (নিখুঁত লোকাল আপডেট সহ) ---
// // //   Future<bool> cancelRequest(String postId) async {
// // //     try {
// // //       final uid = _auth.currentUser?.uid;
// // //       final String? requestId = _requestInfoMap[postId]?['requestId'];
// // //
// // //       if (uid == null || requestId == null) return false;
// // //
// // //       // লোকাল থেকে আগে রিমুভ (Optimistic UI)
// // //       _requestInfoMap.remove(postId);
// // //       notifyListeners();
// // //
// // //       WriteBatch batch = _db.batch();
// // //       batch.delete(_db.collection('requests').doc(requestId));
// // //       batch.update(_db.collection('posts').doc(postId), {
// // //         "requestedBy": FieldValue.arrayRemove([uid])
// // //       });
// // //
// // //       await batch.commit();
// // //       return true;
// // //     } catch (e) {
// // //       debugPrint("Cancel Error: $e");
// // //       fetchAllPosts();
// // //       return false;
// // //     }
// // //   }
// // //
// // //   // --- রিকোয়েস্ট পাঠানো ---
// // //   Future<bool> sendRequest(String postId, String donorId, {required int requestedQuantity}) async {
// // //     final uid = _auth.currentUser?.uid;
// // //     if (uid == null) return false;
// // //
// // //     isRequesting[postId] = true;
// // //     notifyListeners();
// // //
// // //     try {
// // //       WriteBatch batch = _db.batch();
// // //       DocumentReference reqRef = _db.collection('requests').doc();
// // //
// // //       batch.set(reqRef, {
// // //         "requestId": reqRef.id,
// // //         "postId": postId,
// // //         "donorId": donorId,
// // //         "receiverId": uid,
// // //         "status": "pending",
// // //         "deliveryStatus": "pending",
// // //         "requestedQuantity": requestedQuantity,
// // //         "createdAt": FieldValue.serverTimestamp(),
// // //       });
// // //
// // //       batch.update(_db.collection('posts').doc(postId), {
// // //         "requestedBy": FieldValue.arrayUnion([uid])
// // //       });
// // //
// // //       await batch.commit();
// // //       return true;
// // //     } catch (e) {
// // //       return false;
// // //     } finally {
// // //       isRequesting[postId] = false;
// // //       notifyListeners();
// // //     }
// // //   }
// // //
// // //   @override
// // //   void dispose() {
// // //     _postsSub?.cancel();
// // //     _requestsSub?.cancel();
// // //     super.dispose();
// // //   }
// // // }
// // //
// // // import 'dart:async';
// // // import 'package:cloud_firestore/cloud_firestore.dart';
// // // import 'package:flutter/material.dart';
// // // import 'package:firebase_auth/firebase_auth.dart';
// // // import '../../../../../../auth/data/model/post_model.dart';
// // //
// // // class ReceiverProvider extends ChangeNotifier {
// // //   final FirebaseFirestore _db = FirebaseFirestore.instance;
// // //   final FirebaseAuth _auth = FirebaseAuth.instance;
// // //
// // //   bool _isLoading = false;
// // //   bool get isLoading => _isLoading;
// // //
// // //   List<PostModel> _allPosts = [];
// // //   Map<String, Map<String, dynamic>> _requestInfoMap = {};
// // //   Map<String, bool> isRequesting = {};
// // //
// // //   StreamSubscription? _postsSub;
// // //   StreamSubscription? _requestsSub;
// // //
// // //   // বর্তমান ইউজারের জন্য এভেইলেবল পোস্ট
// // //   List<PostModel> get availablePostsForMe {
// // //     final uid = _auth.currentUser?.uid;
// // //     if (uid == null) return [];
// // //
// // //     return _allPosts.where((post) {
// // //       final int remaining = int.tryParse(post.remainingPersons.toString()) ?? 0;
// // //
// // //       // খাবার কি অবশিষ্ট আছে?
// // //       bool isAvailable = post.status == 'available' && remaining > 0;
// // //
// // //       // ইউজার কি অলরেডি রিকোয়েস্ট করেছে?
// // //       bool alreadyInRequestedBy = post.requestedBy.contains(uid);
// // //       bool alreadyInRequestMap = _requestInfoMap.containsKey(post.postId);
// // //
// // //       return isAvailable && !alreadyInRequestedBy && !alreadyInRequestMap;
// // //     }).toList();
// // //   }
// // //
// // //   // ট্যাব ফিল্টারিং লজিক (Pending/Approved/Rejected)
// // //   List<PostModel> _getFilteredPosts(String status) {
// // //     return _allPosts
// // //         .where((p) => _requestInfoMap.containsKey(p.postId))
// // //         .where((p) => _requestInfoMap[p.postId]?['status'] == status)
// // //         .map((p) => _injectRequestData(p))
// // //         .toList();
// // //   }
// // //
// // //   List<PostModel> get pendingPosts => _getFilteredPosts('pending');
// // //   List<PostModel> get approvedPosts {
// // //     final statuses = ['approved', 'delivered', 'ongoing', 'completed'];
// // //     return _allPosts
// // //         .where((p) => _requestInfoMap.containsKey(p.postId))
// // //         .where((p) => statuses.contains(_requestInfoMap[p.postId]?['status']))
// // //         .map((p) => _injectRequestData(p))
// // //         .toList();
// // //   }
// // //   List<PostModel> get rejectedPosts => _getFilteredPosts('rejected');
// // //
// // //   PostModel _injectRequestData(PostModel p) {
// // //     final info = _requestInfoMap[p.postId];
// // //     if (info != null) {
// // //       p.status = info['status'] ?? 'pending';
// // //       p.deliveryStatus = info['deliveryStatus'] ?? 'pending';
// // //     }
// // //     return p;
// // //   }
// // //
// // //   void fetchAllPosts() {
// // //     final uid = _auth.currentUser?.uid;
// // //     if (uid == null) return;
// // //
// // //     _isLoading = true;
// // //
// // //     // ১. প্রথমে রিকোয়েস্টগুলো শোনা শুরু করি
// // //     _requestsSub?.cancel();
// // //     _requestsSub = _db.collection('requests')
// // //         .where('receiverId', isEqualTo: uid)
// // //         .snapshots().listen((snapshot) {
// // //       _requestInfoMap = {};
// // //       for (var doc in snapshot.docs) {
// // //         final data = doc.data();
// // //         _requestInfoMap[data['postId']] = {
// // //           'requestId': doc.id,
// // //           'status': data['status'] ?? 'pending',
// // //           'deliveryStatus': data['deliveryStatus'] ?? 'pending',
// // //         };
// // //       }
// // //       notifyListeners();
// // //     });
// // //
// // //     // ২. এবার সব পোস্টগুলো শুনি
// // //     _postsSub?.cancel();
// // //     _postsSub = _db.collection('posts')
// // //         .orderBy('createdAt', descending: true)
// // //         .snapshots().listen((snapshot) {
// // //       _allPosts = snapshot.docs.map((doc) => PostModel.fromSnapshot(doc)).toList();
// // //       _isLoading = false;
// // //       notifyListeners();
// // //     });
// // //   }
// // //
// // //   // রিকোয়েস্ট পাঠানো (Fix: requestedBy Update)
// // //   Future<bool> sendRequest(String postId, String donorId, {required int requestedQuantity}) async {
// // //     final uid = _auth.currentUser?.uid;
// // //     if (uid == null) return false;
// // //
// // //     isRequesting[postId] = true;
// // //     notifyListeners();
// // //
// // //     try {
// // //       WriteBatch batch = _db.batch();
// // //       DocumentReference reqRef = _db.collection('requests').doc();
// // //
// // //       batch.set(reqRef, {
// // //         "requestId": reqRef.id,
// // //         "postId": postId,
// // //         "donorId": donorId,
// // //         "receiverId": uid,
// // //         "status": "pending",
// // //         "deliveryStatus": "pending",
// // //         "requestedQuantity": requestedQuantity,
// // //         "createdAt": FieldValue.serverTimestamp(),
// // //       });
// // //
// // //       batch.update(_db.collection('posts').doc(postId), {
// // //         "requestedBy": FieldValue.arrayUnion([uid])
// // //       });
// // //
// // //       await batch.commit();
// // //       return true;
// // //     } catch (e) {
// // //       return false;
// // //     } finally {
// // //       isRequesting[postId] = false;
// // //       notifyListeners();
// // //     }
// // //   }
// // //   // --- ক্যানসেল রিকোয়েস্ট (Optimistic UI Update সহ) ---
// // //   Future<bool> cancelRequest(String postId) async {
// // //     try {
// // //       final uid = _auth.currentUser?.uid;
// // //       // আমাদের লোকাল ম্যাপ থেকে এই পোস্টের বিপরীতে থাকা রিকোয়েস্ট আইডি খুঁজে বের করা
// // //       final String? requestId = _requestInfoMap[postId]?['requestId'];
// // //
// // //       if (uid == null || requestId == null) {
// // //         debugPrint("Error: Request ID or User ID not found for cancellation");
// // //         return false;
// // //       }
// // //
// // //       // ১. লোকাল থেকে আগে রিমুভ (যাতে UI সাথে সাথে আপডেট হয় - Optimistic UI)
// // //       _requestInfoMap.remove(postId);
// // //       notifyListeners();
// // //
// // //       // ২. ফায়ারবেস থেকে ডিলিট করা (Batch ব্যবহার করা হয়েছে যাতে দুটি কাজ একসাথে হয়)
// // //       WriteBatch batch = _db.batch();
// // //
// // //       // রিকোয়েস্ট কালেকশন থেকে ডিলিট
// // //       batch.delete(_db.collection('requests').doc(requestId));
// // //
// // //       // পোস্ট কালেকশনের 'requestedBy' লিস্ট থেকে ইউজারের আইডি রিমুভ করা
// // //       batch.update(_db.collection('posts').doc(postId), {
// // //         "requestedBy": FieldValue.arrayRemove([uid])
// // //       });
// // //
// // //       await batch.commit();
// // //       return true;
// // //     } catch (e) {
// // //       debugPrint("Cancel Error: $e");
// // //       // যদি ফায়ারবেসে ফেইল হয়, তবে আবার ডেটা রিফ্রেশ করে আগের অবস্থায় ফিরিয়ে আনা
// // //       fetchAllPosts();
// // //       return false;
// // //     }
// // //   }
// // //
// // //   @override
// // //   void dispose() {
// // //     _postsSub?.cancel();
// // //     _requestsSub?.cancel();
// // //     super.dispose();
// // //   }
// // // }
// //
// //
// // import 'dart:async';
// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:flutter/material.dart';
// // import 'package:firebase_auth/firebase_auth.dart';
// // import '../../../../../../auth/data/model/post_model.dart';
// //
// // // class ReceiverProvider extends ChangeNotifier {
// // //   final FirebaseFirestore _db = FirebaseFirestore.instance;
// // //   final FirebaseAuth _auth = FirebaseAuth.instance;
// // //
// // //   bool _isLoading = false;
// // //   bool get isLoading => _isLoading;
// // //
// // //   List<PostModel> _allPosts = [];
// // //   Map<String, Map<String, dynamic>> _requestInfoMap = {};
// // //   Map<String, bool> isRequesting = {};
// // //
// // //   StreamSubscription? _postsSub;
// // //   StreamSubscription? _requestsSub;
// // //
// // //   // বর্তমান ইউজারের জন্য উপলব্ধ পোস্ট (ফিল্টারিং লজিক ফিক্সড)
// // //   List<PostModel> get availablePostsForMe {
// // //     final uid = _auth.currentUser?.uid;
// // //     if (uid == null) return [];
// // //
// // //     return _allPosts.where((post) {
// // //       final int remaining = int.tryParse(post.remainingPersons.toString()) ?? 0;
// // //
// // //       // খাবার অবশিষ্ট আছে এবং স্ট্যাটাস এভেইলএবল
// // //       bool isAvailable = post.status.toLowerCase() == 'available' && remaining > 0;
// // //
// // //       // ইউজার আগে রিকোয়েস্ট করেনি এমন
// // //       bool notRequestedYet = !post.requestedBy.contains(uid) &&
// // //           !_requestInfoMap.containsKey(post.postId);
// // //
// // //       return isAvailable && notRequestedYet;
// // //     }).toList();
// // //   }
// // //
// // //   // ট্যাব ফিল্টারিং লজিক
// // //   List<PostModel> _getFilteredPosts(String status) {
// // //     return _allPosts
// // //         .where((p) => _requestInfoMap.containsKey(p.postId))
// // //         .where((p) => _requestInfoMap[p.postId]?['status'] == status)
// // //         .map((p) => _injectRequestData(p))
// // //         .toList();
// // //   }
// // //
// // //   List<PostModel> get pendingPosts => _getFilteredPosts('pending');
// // //   List<PostModel> get approvedPosts {
// // //     final statuses = ['approved', 'delivered', 'ongoing', 'completed'];
// // //     return _allPosts
// // //         .where((p) => _requestInfoMap.containsKey(p.postId))
// // //         .where((p) => statuses.contains(_requestInfoMap[p.postId]?['status']))
// // //         .map((p) => _injectRequestData(p))
// // //         .toList();
// // //   }
// // //
// // //   PostModel _injectRequestData(PostModel p) {
// // //     final info = _requestInfoMap[p.postId];
// // //     if (info != null) {
// // //       p.status = info['status'] ?? 'pending';
// // //       p.deliveryStatus = info['deliveryStatus'] ?? 'pending';
// // //     }
// // //     return p;
// // //   }
// // //
// // //   void fetchAllPosts() {
// // //     final uid = _auth.currentUser?.uid;
// // //     if (uid == null) return;
// // //
// // //     _isLoading = true;
// // //     notifyListeners();
// // //
// // //     // ১. রিকোয়েস্ট স্ট্রিম
// // //     _requestsSub?.cancel();
// // //     _requestsSub = _db.collection('requests')
// // //         .where('receiverId', isEqualTo: uid)
// // //         .snapshots().listen((snapshot) {
// // //       _requestInfoMap = {};
// // //       for (var doc in snapshot.docs) {
// // //         final data = doc.data();
// // //         _requestInfoMap[data['postId']] = {
// // //           'requestId': doc.id,
// // //           'status': data['status'] ?? 'pending',
// // //           'deliveryStatus': data['deliveryStatus'] ?? 'pending',
// // //         };
// // //       }
// // //       notifyListeners();
// // //     });
// // //
// // //     // ২. পোস্ট স্ট্রিম
// // //     _postsSub?.cancel();
// // //     _postsSub = _db.collection('posts')
// // //         .orderBy('createdAt', descending: true)
// // //         .snapshots().listen((snapshot) {
// // //       _allPosts = snapshot.docs.map((doc) => PostModel.fromSnapshot(doc)).toList();
// // //       _isLoading = false;
// // //       notifyListeners();
// // //     }, onError: (e) {
// // //       _isLoading = false;
// // //       notifyListeners();
// // //     });
// // //   }
// // //
// // //   Future<bool> sendRequest(String postId, String donorId, {required int requestedQuantity}) async {
// // //     final uid = _auth.currentUser?.uid;
// // //     if (uid == null) return false;
// // //     isRequesting[postId] = true;
// // //     notifyListeners();
// // //
// // //     try {
// // //       WriteBatch batch = _db.batch();
// // //       DocumentReference reqRef = _db.collection('requests').doc();
// // //       batch.set(reqRef, {
// // //         "requestId": reqRef.id,
// // //         "postId": postId,
// // //         "donorId": donorId,
// // //         "receiverId": uid,
// // //         "status": "pending",
// // //         "createdAt": FieldValue.serverTimestamp(),
// // //       });
// // //       batch.update(_db.collection('posts').doc(postId), {
// // //         "requestedBy": FieldValue.arrayUnion([uid])
// // //       });
// // //       await batch.commit();
// // //       return true;
// // //     } catch (e) { return false; } finally {
// // //       isRequesting[postId] = false;
// // //       notifyListeners();
// // //     }
// // //   }
// // //
// // //   Future<bool> cancelRequest(String postId) async {
// // //     try {
// // //       final uid = _auth.currentUser?.uid;
// // //       final String? requestId = _requestInfoMap[postId]?['requestId'];
// // //       if (uid == null || requestId == null) return false;
// // //
// // //       _requestInfoMap.remove(postId);
// // //       notifyListeners();
// // //
// // //       WriteBatch batch = _db.batch();
// // //       batch.delete(_db.collection('requests').doc(requestId));
// // //       batch.update(_db.collection('posts').doc(postId), {
// // //         "requestedBy": FieldValue.arrayRemove([uid])
// // //       });
// // //       await batch.commit();
// // //       return true;
// // //     } catch (e) {
// // //       fetchAllPosts();
// // //       return false;
// // //     }
// // //   }
// // //
// // //   @override
// // //   void dispose() {
// // //     _postsSub?.cancel();
// // //     _requestsSub?.cancel();
// // //     super.dispose();
// // //   }
// // // }
// //
// //
// // class ReceiverProvider extends ChangeNotifier {
// //   final FirebaseFirestore _db = FirebaseFirestore.instance;
// //   final FirebaseAuth _auth = FirebaseAuth.instance;
// //
// //   bool _isLoading = false;
// //   bool get isLoading => _isLoading;
// //
// //   List<PostModel> _allPosts = [];
// //   Map<String, Map<String, dynamic>> _requestInfoMap = {};
// //   StreamSubscription? _postsSub;
// //   StreamSubscription? _requestsSub;
// //
// //   List<PostModel> get availablePostsForMe {
// //     final uid = _auth.currentUser?.uid;
// //     if (uid == null) return [];
// //
// //     return _allPosts.where((post) {
// //       final int remaining = int.tryParse(post.remainingPersons.toString()) ?? 0;
// //       bool isAvailable = post.status.toLowerCase() == 'available' && remaining > 0;
// //       // চেক: ইউজার অলরেডি রিকোয়েস্ট পাঠিয়েছে কি না
// //       bool notRequested = !post.requestedBy.contains(uid) && !_requestInfoMap.containsKey(post.postId);
// //       return isAvailable && notRequested;
// //     }).toList();
// //   }
// //
// //   // ট্যাব ফিল্টারিং লজিক (Pending/Approved/Rejected)
// //   List<PostModel> _getFilteredPosts(String status) {
// //     return _allPosts
// //         .where((p) => _requestInfoMap.containsKey(p.postId))
// //         .where((p) => _requestInfoMap[p.postId]?['status'] == status)
// //         .map((p) => _injectRequestData(p))
// //         .toList();
// //   }
// //
// //   List<PostModel> get pendingPosts => _getFilteredPosts('pending');
// //   List<PostModel> get approvedPosts {
// //     final statuses = ['approved', 'delivered', 'ongoing', 'completed'];
// //     return _allPosts
// //         .where((p) => _requestInfoMap.containsKey(p.postId))
// //         .where((p) => statuses.contains(_requestInfoMap[p.postId]?['status']))
// //         .map((p) => _injectRequestData(p))
// //         .toList();
// //   }
// //
// //   PostModel _injectRequestData(PostModel p) {
// //     final info = _requestInfoMap[p.postId];
// //     if (info != null) {
// //       p.status = info['status'] ?? 'pending';
// //       p.deliveryStatus = info['deliveryStatus'] ?? 'pending';
// //     }
// //     return p;
// //   }
// //
// //   void fetchAllPosts() {
// //     final uid = _auth.currentUser?.uid;
// //     if (uid == null) return;
// //     _isLoading = true;
// //     notifyListeners();
// //
// //     _requestsSub?.cancel();
// //     _requestsSub = _db.collection('requests').where('receiverId', isEqualTo: uid).snapshots().listen((snapshot) {
// //       _requestInfoMap = {};
// //       for (var doc in snapshot.docs) {
// //         final data = doc.data();
// //         _requestInfoMap[data['postId']] = {'requestId': doc.id, 'status': data['status'] ?? 'pending'};
// //       }
// //       notifyListeners();
// //     });
// //
// //     _postsSub?.cancel();
// //     _postsSub = _db.collection('posts').orderBy('createdAt', descending: true).snapshots().listen((snapshot) {
// //       _allPosts = snapshot.docs.map((doc) => PostModel.fromSnapshot(doc)).toList();
// //       _isLoading = false;
// //       notifyListeners();
// //     });
// //   }
// //
// //   Future<bool> cancelRequest(String postId) async {
// //     try {
// //       final uid = _auth.currentUser?.uid;
// //       final String? requestId = _requestInfoMap[postId]?['requestId'];
// //       if (uid == null || requestId == null) return false;
// //
// //       _requestInfoMap.remove(postId);
// //       notifyListeners();
// //
// //       WriteBatch batch = _db.batch();
// //       batch.delete(_db.collection('requests').doc(requestId));
// //       batch.update(_db.collection('posts').doc(postId), {"requestedBy": FieldValue.arrayRemove([uid])});
// //       await batch.commit();
// //       return true;
// //     } catch (e) {
// //       fetchAllPosts();
// //       return false;
// //     }
// //   }
// //
// //
// //
// //   @override
// //   void dispose() {
// //     _postsSub?.cancel();
// //     _requestsSub?.cancel();
// //     super.dispose();
// //   }
// // }
//
//
// //
// // import 'dart:async';
// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:flutter/material.dart';
// // import 'package:firebase_auth/firebase_auth.dart';
// // import '../../../../../../auth/data/model/post_model.dart';
// //
// // class ReceiverProvider extends ChangeNotifier {
// //   final FirebaseFirestore _db = FirebaseFirestore.instance;
// //   final FirebaseAuth _auth = FirebaseAuth.instance;
// //
// //   bool _isLoading = false;
// //   bool get isLoading => _isLoading;
// //
// //   List<PostModel> _allPosts = [];
// //   Map<String, Map<String, dynamic>> _requestInfoMap = {};
// //   Map<String, bool> isRequesting = {}; // 🔥 এইটা এখানে আছে
// //
// //   StreamSubscription? _postsSub;
// //   StreamSubscription? _requestsSub;
// //
// //   List<PostModel> get availablePostsForMe {
// //     final uid = _auth.currentUser?.uid;
// //     if (uid == null) return [];
// //
// //     return _allPosts.where((post) {
// //       final int remaining = int.tryParse(post.remainingPersons.toString()) ?? 0;
// //       bool isAvailable = post.status.toLowerCase() == 'available' && remaining > 0;
// //       bool notRequested = !post.requestedBy.contains(uid) && !_requestInfoMap.containsKey(post.postId);
// //       return isAvailable && notRequested;
// //     }).toList();
// //   }
// //
// //   // ট্যাব ফিল্টারিং লজিক
// //   List<PostModel> _getFilteredPosts(String status) {
// //     return _allPosts
// //         .where((p) => _requestInfoMap.containsKey(p.postId))
// //         .where((p) => _requestInfoMap[p.postId]?['status'] == status)
// //         .map((p) => _injectRequestData(p))
// //         .toList();
// //   }
// //
// //   List<PostModel> get pendingPosts => _getFilteredPosts('pending');
// //   List<PostModel> get approvedPosts {
// //     final statuses = ['approved', 'delivered', 'ongoing', 'completed'];
// //     return _allPosts
// //         .where((p) => _requestInfoMap.containsKey(p.postId))
// //         .where((p) => statuses.contains(_requestInfoMap[p.postId]?['status']))
// //         .map((p) => _injectRequestData(p))
// //         .toList();
// //   }
// //
// //   PostModel _injectRequestData(PostModel p) {
// //     final info = _requestInfoMap[p.postId];
// //     if (info != null) {
// //       p.status = info['status'] ?? 'pending';
// //       p.deliveryStatus = info['deliveryStatus'] ?? 'pending';
// //     }
// //     return p;
// //   }
// //
// //   void fetchAllPosts() {
// //     final uid = _auth.currentUser?.uid;
// //     if (uid == null) return;
// //     _isLoading = true;
// //     notifyListeners();
// //
// //     _requestsSub?.cancel();
// //     _requestsSub = _db.collection('requests').where('receiverId', isEqualTo: uid).snapshots().listen((snapshot) {
// //       _requestInfoMap = {};
// //       for (var doc in snapshot.docs) {
// //         final data = doc.data();
// //         _requestInfoMap[data['postId']] = {'requestId': doc.id, 'status': data['status'] ?? 'pending'};
// //       }
// //       notifyListeners();
// //     });
// //
// //     _postsSub?.cancel();
// //     _postsSub = _db.collection('posts').orderBy('createdAt', descending: true).snapshots().listen((snapshot) {
// //       _allPosts = snapshot.docs.map((doc) => PostModel.fromSnapshot(doc)).toList();
// //       _isLoading = false;
// //       notifyListeners();
// //     });
// //   }
// //
// //   Future<bool> sendRequest(String postId, String donorId, {required int requestedQuantity}) async {
// //     final uid = _auth.currentUser?.uid;
// //     if (uid == null) return false;
// //
// //     isRequesting[postId] = true; // 🔥 লোডিং শুরু
// //     notifyListeners();
// //
// //     try {
// //       WriteBatch batch = _db.batch();
// //       DocumentReference reqRef = _db.collection('requests').doc();
// //       batch.set(reqRef, {
// //         "requestId": reqRef.id, "postId": postId, "donorId": donorId,
// //         "receiverId": uid, "status": "pending", "createdAt": FieldValue.serverTimestamp(),
// //       });
// //       batch.update(_db.collection('posts').doc(postId), {"requestedBy": FieldValue.arrayUnion([uid])});
// //       await batch.commit();
// //       return true;
// //     } catch (e) { return false; } finally {
// //       isRequesting[postId] = false; // 🔥 লোডিং শেষ
// //       notifyListeners();
// //     }
// //   }
// //
// //   Future<bool> cancelRequest(String postId) async {
// //     try {
// //       final uid = _auth.currentUser?.uid;
// //       final String? requestId = _requestInfoMap[postId]?['requestId'];
// //       if (uid == null || requestId == null) return false;
// //       _requestInfoMap.remove(postId);
// //       notifyListeners();
// //       WriteBatch batch = _db.batch();
// //       batch.delete(_db.collection('requests').doc(requestId));
// //       batch.update(_db.collection('posts').doc(postId), {"requestedBy": FieldValue.arrayRemove([uid])});
// //       await batch.commit();
// //       return true;
// //     } catch (e) { fetchAllPosts(); return false; }
// //   }
// //
// //   @override
// //   void dispose() {
// //     _postsSub?.cancel();
// //     _requestsSub?.cancel();
// //     super.dispose();
// //   }
// // }
//
//
// //
// // import 'dart:async';
// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:flutter/material.dart';
// // import 'package:firebase_auth/firebase_auth.dart';
// // import '../../../../../../auth/data/model/post_model.dart';
// //
// // class ReceiverProvider extends ChangeNotifier {
// //   final FirebaseFirestore _db = FirebaseFirestore.instance;
// //   final FirebaseAuth _auth = FirebaseAuth.instance;
// //
// //   bool _isLoading = false;
// //   bool get isLoading => _isLoading;
// //
// //   List<PostModel> _allPosts = [];
// //   Map<String, Map<String, dynamic>> _requestInfoMap = {};
// //   Map<String, bool> isRequesting = {};
// //
// //   StreamSubscription? _postsSub;
// //   StreamSubscription? _requestsSub;
// //
// //   // --- হোম স্ক্রিনের জন্য (Available Posts) ---
// //   List<PostModel> get availablePostsForMe {
// //     final uid = _auth.currentUser?.uid;
// //     if (uid == null) return [];
// //
// //     return _allPosts.where((post) {
// //       final int remaining = int.tryParse(post.remainingPersons.toString()) ?? 0;
// //       // খাবার কি অবশিষ্ট আছে এবং স্ট্যাটাস available কি না?
// //       bool isAvailable = post.status.toLowerCase() == 'available' && remaining > 0;
// //       // ইউজার কি অলরেডি রিকোয়েস্ট করে ফেলেছে?
// //       bool notRequested = !post.requestedBy.contains(uid) && !_requestInfoMap.containsKey(post.postId);
// //
// //       return isAvailable && notRequested;
// //     }).toList();
// //   }
// //
// //   // --- ট্যাব ফিল্টারিং লজিক ---
// //   List<PostModel> _getFilteredPosts(String status) {
// //     return _allPosts
// //         .where((p) => _requestInfoMap.containsKey(p.postId))
// //         .where((p) => _requestInfoMap[p.postId]?['status'] == status)
// //         .map((p) => _injectRequestData(p))
// //         .toList();
// //   }
// //
// //   // ১. পেন্ডিং ট্যাব
// //   List<PostModel> get pendingPosts => _getFilteredPosts('pending');
// //
// //   // ২. এপ্রুভড/কমপ্লিটেড ট্যাব
// //   List<PostModel> get approvedPosts {
// //     final statuses = ['approved', 'delivered', 'ongoing', 'completed'];
// //     return _allPosts
// //         .where((p) => _requestInfoMap.containsKey(p.postId))
// //         .where((p) => statuses.contains(_requestInfoMap[p.postId]?['status']))
// //         .map((p) => _injectRequestData(p))
// //         .toList();
// //   }
// //
// //   // ৩. রিজেক্টেড ট্যাব
// //   List<PostModel> get rejectedPosts => _getFilteredPosts('rejected');
// //
// //   // ডেটা ইনজেকশন (UI-তে স্ট্যাটাস দেখানোর জন্য)
// //   PostModel _injectRequestData(PostModel p) {
// //     final info = _requestInfoMap[p.postId];
// //     if (info != null) {
// //       // রিকোয়েস্টের লেটেস্ট স্ট্যাটাস পোস্ট মডেলে সেট করা
// //       p.status = info['status'] ?? 'pending';
// //       p.deliveryStatus = info['deliveryStatus'] ?? 'pending';
// //     }
// //     return p;
// //   }
// //
// //   // --- ডেটা ফেচিং ---
// //   void fetchAllPosts() {
// //     final uid = _auth.currentUser?.uid;
// //     if (uid == null) return;
// //
// //     _isLoading = true;
// //     notifyListeners();
// //
// //     // ১. রিকোয়েস্ট লিসেনার
// //     _requestsSub?.cancel();
// //     _requestsSub = _db.collection('requests')
// //         .where('receiverId', isEqualTo: uid)
// //         .snapshots().listen((snapshot) {
// //       _requestInfoMap = {};
// //       for (var doc in snapshot.docs) {
// //         final data = doc.data();
// //         _requestInfoMap[data['postId']] = {
// //           'requestId': doc.id,
// //           'status': data['status'] ?? 'pending',
// //           'deliveryStatus': data['deliveryStatus'] ?? 'pending',
// //         };
// //       }
// //       notifyListeners();
// //     });
// //
// //     // ২. পোস্ট লিসেনার
// //     _postsSub?.cancel();
// //     _postsSub = _db.collection('posts')
// //         .orderBy('createdAt', descending: true)
// //         .snapshots().listen((snapshot) {
// //       _allPosts = snapshot.docs.map((doc) => PostModel.fromSnapshot(doc)).toList();
// //       _isLoading = false;
// //       notifyListeners();
// //     }, onError: (e) {
// //       _isLoading = false;
// //       notifyListeners();
// //     });
// //   }
// //
// //   // --- রিকোয়েস্ট পাঠানো ---
// //   Future<bool> sendRequest(String postId, String donorId, {required int requestedQuantity}) async {
// //     final uid = _auth.currentUser?.uid;
// //     if (uid == null) return false;
// //
// //     isRequesting[postId] = true;
// //     notifyListeners();
// //
// //     try {
// //       WriteBatch batch = _db.batch();
// //       DocumentReference reqRef = _db.collection('requests').doc();
// //
// //       batch.set(reqRef, {
// //         "requestId": reqRef.id,
// //         "postId": postId,
// //         "donorId": donorId,
// //         "receiverId": uid,
// //         "status": "pending",
// //         "deliveryStatus": "pending",
// //         "requestedQuantity": requestedQuantity,
// //         "createdAt": FieldValue.serverTimestamp(),
// //       });
// //
// //       batch.update(_db.collection('posts').doc(postId), {
// //         "requestedBy": FieldValue.arrayUnion([uid])
// //       });
// //
// //       await batch.commit();
// //       return true;
// //     } catch (e) {
// //       debugPrint("Error sending request: $e");
// //       return false;
// //     } finally {
// //       isRequesting[postId] = false;
// //       notifyListeners();
// //     }
// //   }
// //
// //   // --- ক্যানসেল রিকোয়েস্ট ---
// //   Future<bool> cancelRequest(String postId) async {
// //     try {
// //       final uid = _auth.currentUser?.uid;
// //       final String? requestId = _requestInfoMap[postId]?['requestId'];
// //       if (uid == null || requestId == null) return false;
// //
// //       // Optimistic Update: আগে লোকাল থেকে সরানো
// //       _requestInfoMap.remove(postId);
// //       notifyListeners();
// //
// //       WriteBatch batch = _db.batch();
// //       batch.delete(_db.collection('requests').doc(requestId));
// //       batch.update(_db.collection('posts').doc(postId), {
// //         "requestedBy": FieldValue.arrayRemove([uid])
// //       });
// //
// //       await batch.commit();
// //       return true;
// //     } catch (e) {
// //       debugPrint("Error cancelling: $e");
// //       fetchAllPosts(); // এরর হলে ডেটা রিফ্রেশ করা
// //       return false;
// //     }
// //   }
// //
// //   @override
// //   void dispose() {
// //     _postsSub?.cancel();
// //     _requestsSub?.cancel();
// //     super.dispose();
// //   }
// // }
//
// //
// // import 'dart:async';
// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:flutter/material.dart';
// // import 'package:firebase_auth/firebase_auth.dart';
// // import '../../../../../../auth/data/model/post_model.dart';
// //
// // class ReceiverProvider extends ChangeNotifier {
// //   final FirebaseFirestore _db = FirebaseFirestore.instance;
// //   final FirebaseAuth _auth = FirebaseAuth.instance;
// //
// //   bool _isLoading = false;
// //   bool get isLoading => _isLoading;
// //
// //   List<PostModel> _allPosts = [];
// //   Map<String, Map<String, dynamic>> _requestInfoMap = {};
// //   Map<String, bool> isRequesting = {};
// //
// //   StreamSubscription? _postsSub;
// //   StreamSubscription? _requestsSub;
// //
// //   // --- হোম স্ক্রিনের জন্য (Available Posts) ---
// //   List<PostModel> get availablePostsForMe {
// //     final uid = _auth.currentUser?.uid;
// //     if (uid == null) return [];
// //
// //     return _allPosts.where((post) {
// //       // ১. স্ট্যাটাস চেক (Case insensitive)
// //       bool isAvailable = post.status.trim().toLowerCase() == 'available';
// //
// //       // ২. রিকোয়েস্ট চেক (একবার রিকোয়েস্ট করলে হোম থেকে হাইড হবে)
// //       // নোট: যদি টেস্ট করার জন্য সব দেখতে চান, তবে নিচের লাইনটি true করে দিন।
// //       bool notRequestedYet = !post.requestedBy.contains(uid) && !_requestInfoMap.containsKey(post.postId);
// //
// //       // ৩. রিমেইনিং পারসন চেক
// //       final int remaining = int.tryParse(post.remainingPersons.toString()) ?? 0;
// //       bool hasFood = remaining > 0;
// //
// //       return isAvailable && notRequestedYet && hasFood;
// //     }).toList();
// //   }
// //
// //   // ট্যাব ফিল্টারিং (Pending/Approved/Rejected)
// //   List<PostModel> _getFilteredPosts(String status) {
// //     return _allPosts
// //         .where((p) => _requestInfoMap.containsKey(p.postId))
// //         .where((p) => _requestInfoMap[p.postId]?['status'] == status)
// //         .map((p) => _injectRequestData(p))
// //         .toList();
// //   }
// //
// //   List<PostModel> get pendingPosts => _getFilteredPosts('pending');
// //   List<PostModel> get rejectedPosts => _getFilteredPosts('rejected');
// //   List<PostModel> get approvedPosts {
// //     final statuses = ['approved', 'delivered', 'ongoing', 'completed'];
// //     return _allPosts
// //         .where((p) => _requestInfoMap.containsKey(p.postId))
// //         .where((p) => statuses.contains(_requestInfoMap[p.postId]?['status']))
// //         .map((p) => _injectRequestData(p))
// //         .toList();
// //   }
// //
// //   PostModel _injectRequestData(PostModel p) {
// //     final info = _requestInfoMap[p.postId];
// //     if (info != null) {
// //       p.status = info['status'] ?? 'pending';
// //       p.deliveryStatus = info['deliveryStatus'] ?? 'pending';
// //     }
// //     return p;
// //   }
// //
// //   void fetchAllPosts() {
// //     final uid = _auth.currentUser?.uid;
// //     if (uid == null) return;
// //
// //     _isLoading = true;
// //     notifyListeners();
// //
// //     _requestsSub?.cancel();
// //     _requestsSub = _db.collection('requests').where('receiverId', isEqualTo: uid).snapshots().listen((snapshot) {
// //       _requestInfoMap = {};
// //       for (var doc in snapshot.docs) {
// //         final data = doc.data();
// //         _requestInfoMap[data['postId']] = {
// //           'requestId': doc.id,
// //           'status': data['status'] ?? 'pending',
// //           'deliveryStatus': data['deliveryStatus'] ?? 'pending',
// //         };
// //       }
// //       notifyListeners();
// //     });
// //
// //     _postsSub?.cancel();
// //     _postsSub = _db.collection('posts').orderBy('createdAt', descending: true).snapshots().listen((snapshot) {
// //       // কনসোলে চেক করার জন্য:
// //       debugPrint("Fetched ${snapshot.docs.length} posts from Firebase");
// //       _allPosts = snapshot.docs.map((doc) => PostModel.fromSnapshot(doc)).toList();
// //       _isLoading = false;
// //       notifyListeners();
// //     }, onError: (e) {
// //       _isLoading = false;
// //       notifyListeners();
// //     });
// //   }
// //
// //   Future<bool> sendRequest(String postId, String donorId, {required int requestedQuantity}) async {
// //     final uid = _auth.currentUser?.uid;
// //     if (uid == null) return false;
// //     isRequesting[postId] = true;
// //     notifyListeners();
// //     try {
// //       WriteBatch batch = _db.batch();
// //       DocumentReference reqRef = _db.collection('requests').doc();
// //       batch.set(reqRef, {
// //         "requestId": reqRef.id, "postId": postId, "donorId": donorId,
// //         "receiverId": uid, "status": "pending", "deliveryStatus": "pending",
// //         "requestedQuantity": requestedQuantity, "createdAt": FieldValue.serverTimestamp(),
// //       });
// //       batch.update(_db.collection('posts').doc(postId), {"requestedBy": FieldValue.arrayUnion([uid])});
// //       await batch.commit();
// //       return true;
// //     } catch (e) { return false; } finally {
// //       isRequesting[postId] = false;
// //       notifyListeners();
// //     }
// //   }
// //
// //   Future<bool> cancelRequest(String postId) async {
// //     try {
// //       final uid = _auth.currentUser?.uid;
// //       final String? requestId = _requestInfoMap[postId]?['requestId'];
// //       if (uid == null || requestId == null) return false;
// //       _requestInfoMap.remove(postId);
// //       notifyListeners();
// //       WriteBatch batch = _db.batch();
// //       batch.delete(_db.collection('requests').doc(requestId));
// //       batch.update(_db.collection('posts').doc(postId), {"requestedBy": FieldValue.arrayRemove([uid])});
// //       await batch.commit();
// //       return true;
// //     } catch (e) { fetchAllPosts(); return false; }
// //   }
// //
// //   @override
// //   void dispose() {
// //     _postsSub?.cancel(); _requestsSub?.cancel(); super.dispose();
// //   }
// // }
//
//
//
//
// import 'dart:async';
//
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
//
// import '../../../../../../auth/data/model/post_model.dart';
// class ReceiverProvider extends ChangeNotifier {
//   final FirebaseFirestore _db = FirebaseFirestore.instance;
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//
//   bool _isLoading = false;
//   bool get isLoading => _isLoading;
//
//   List<PostModel> _allPosts = [];
//   Map<String, Map<String, dynamic>> _requestInfoMap = {};
//   Map<String, bool> isRequesting = {};
//
//   StreamSubscription? _postsSub;
//   StreamSubscription? _requestsSub;
//
//   // --- হোম এবং অল পোস্ট স্ক্রিনের জন্য কমন ডাটা সোর্স ---
//   List<PostModel> get availablePostsForMe {
//     final uid = _auth.currentUser?.uid;
//     if (uid == null) return [];
//
//     return _allPosts.where((post) {
//       // ১. স্ট্যাটাস চেক (অবশ্যই available হতে হবে)
//       bool isAvailable = post.status.trim().toLowerCase() == 'available';
//
//       // ২. রিমেইনিং পারসন চেক (খাবার অবশিষ্ট থাকতে হবে)
//       final int remaining = int.tryParse(post.remainingPersons.toString()) ?? 0;
//       bool hasFood = remaining > 0;
//
//       // ৩. এক্সপায়ারি ডেট চেক (আজকের সময়ের পরের হতে হবে)
//       bool isNotExpired = post.expiryDate == null || post.expiryDate!.isAfter(DateTime.now());
//
//       // ৪. নিজের পোস্ট নিজে রিসিভার হিসেবে দেখবেন না (অপশনাল)
//       bool isNotMyOwnPost = post.donorId != uid;
//
//       return isAvailable && hasFood && isNotExpired && isNotMyOwnPost;
//     }).toList();
//   }
//
//   void fetchAllPosts() {
//     final uid = _auth.currentUser?.uid;
//     if (uid == null) return;
//
//     _isLoading = true;
//     notifyListeners();
//
//     // রিকোয়েস্ট ইনফো ট্র্যাক করা (Pending/Approved দেখার জন্য)
//     _requestsSub?.cancel();
//     _requestsSub = _db.collection('requests').where('receiverId', isEqualTo: uid).snapshots().listen((snapshot) {
//       _requestInfoMap = {};
//       for (var doc in snapshot.docs) {
//         final data = doc.data();
//         _requestInfoMap[data['postId']] = {
//           'requestId': doc.id,
//           'status': data['status'] ?? 'pending',
//           'deliveryStatus': data['deliveryStatus'] ?? 'pending',
//         };
//       }
//       notifyListeners();
//     });
//
//     // সব পোস্ট স্ট্রীম করা
//     _postsSub?.cancel();
//     _postsSub = _db.collection('posts').orderBy('createdAt', descending: true).snapshots().listen((snapshot) {
//       _allPosts = snapshot.docs.map((doc) => PostModel.fromSnapshot(doc)).toList();
//       _isLoading = false;
//       notifyListeners();
//     }, onError: (e) {
//       _isLoading = false;
//       notifyListeners();
//     });
//   }
//
//   // রিকোয়েস্ট পাঠানোর মেথড
//   Future<bool> sendRequest(String postId, String donorId, {required int requestedQuantity}) async {
//     final uid = _auth.currentUser?.uid;
//     if (uid == null) return false;
//     isRequesting[postId] = true;
//     notifyListeners();
//     try {
//       WriteBatch batch = _db.batch();
//       DocumentReference reqRef = _db.collection('requests').doc();
//       batch.set(reqRef, {
//         "requestId": reqRef.id, "postId": postId, "donorId": donorId,
//         "receiverId": uid, "status": "pending", "deliveryStatus": "pending",
//         "requestedQuantity": requestedQuantity, "createdAt": FieldValue.serverTimestamp(),
//       });
//       batch.update(_db.collection('posts').doc(postId), {"requestedBy": FieldValue.arrayUnion([uid])});
//       await batch.commit();
//       return true;
//     } catch (e) { return false; } finally {
//       isRequesting[postId] = false;
//       notifyListeners();
//     }
//   }
//
//   @override
//   void dispose() {
//     _postsSub?.cancel();
//     _requestsSub?.cancel();
//     super.dispose();
//   }
// }



import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../../../auth/data/model/post_model.dart';

class ReceiverProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<PostModel> _allPosts = [];
  Map<String, Map<String, dynamic>> _requestInfoMap = {};
  Map<String, bool> isRequesting = {};

  StreamSubscription? _postsSub;
  StreamSubscription? _requestsSub;

  // --- HOME SCREEN-er jonno (Jekhane shob available post thakbe) ---
  List<PostModel> get availablePostsForMe {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return [];

    return _allPosts.where((post) {
      // 1. Status check
      bool isAvailable = post.status.trim().toLowerCase() == 'available';

      // 2. Remaining food check
      final int remaining = int.tryParse(post.remainingPersons.toString()) ?? 0;
      bool hasFood = remaining > 0;

      // 3. Expiry date check
      bool isNotExpired = post.expiryDate == null || post.expiryDate!.isAfter(DateTime.now());

      // Note: Request pathanor por-o jodi home-e dekhte chan, tahole 'notRequestedYet' check baad deya hoyeche
      return isAvailable && hasFood && isNotExpired;
    }).toList();
  }

  // --- STATUS ONUJAYI FILTERING (Request Tabs-er jonno) ---

  // Pending Requests
  List<PostModel> get pendingPosts => _getFilteredPosts('pending');

  // Rejected Requests
  List<PostModel> get rejectedPosts => _getFilteredPosts('rejected');

  // Approved and Other Final Statuses
  List<PostModel> get approvedPosts {
    final activeStatuses = ['approved', 'delivered', 'ongoing', 'completed'];
    return _allPosts
        .where((p) => _requestInfoMap.containsKey(p.postId))
        .where((p) => activeStatuses.contains(_requestInfoMap[p.postId]?['status']))
        .map((p) => _injectRequestData(p))
        .toList();
  }

  // Helper method filtering-er jonno
  List<PostModel> _getFilteredPosts(String status) {
    return _allPosts
        .where((p) => _requestInfoMap.containsKey(p.postId))
        .where((p) => _requestInfoMap[p.postId]?['status'] == status)
        .map((p) => _injectRequestData(p))
        .toList();
  }

  // Post Model-e Request status inject korar helper
  PostModel _injectRequestData(PostModel p) {
    final info = _requestInfoMap[p.postId];
    if (info != null) {
      // Create a copy or update status for UI display in request tabs
      p.status = info['status'] ?? 'pending';
      p.deliveryStatus = info['deliveryStatus'] ?? 'pending';
    }
    return p;
  }

  // --- DATA FETCHING LOGIC ---
  void fetchAllPosts() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    _isLoading = true;
    notifyListeners();

    // 1. Listen to user's requests
    _requestsSub?.cancel();
    _requestsSub = _db
        .collection('requests')
        .where('receiverId', isEqualTo: uid)
        .snapshots()
        .listen((snapshot) {
      _requestInfoMap = {};
      for (var doc in snapshot.docs) {
        final data = doc.data();
        _requestInfoMap[data['postId']] = {
          'requestId': doc.id,
          'status': data['status'] ?? 'pending',
          'deliveryStatus': data['deliveryStatus'] ?? 'pending',
        };
      }
      notifyListeners();
    });

    // 2. Listen to all posts
    _postsSub?.cancel();
    _postsSub = _db
        .collection('posts')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snapshot) {
      _allPosts = snapshot.docs.map((doc) => PostModel.fromSnapshot(doc)).toList();
      _isLoading = false;
      notifyListeners();
    }, onError: (e) {
      _isLoading = false;
      notifyListeners();
    });
  }

  // --- ACTIONS ---

  // Send Food Request
  Future<bool> sendRequest(String postId, String donorId, {required int requestedQuantity}) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return false;

    isRequesting[postId] = true;
    notifyListeners();

    try {
      WriteBatch batch = _db.batch();
      DocumentReference reqRef = _db.collection('requests').doc();

      batch.set(reqRef, {
        "requestId": reqRef.id,
        "postId": postId,
        "donorId": donorId,
        "receiverId": uid,
        "status": "pending",
        "deliveryStatus": "pending",
        "requestedQuantity": requestedQuantity,
        "createdAt": FieldValue.serverTimestamp(),
      });

      batch.update(_db.collection('posts').doc(postId), {
        "requestedBy": FieldValue.arrayUnion([uid])
      });

      await batch.commit();
      return true;
    } catch (e) {
      return false;
    } finally {
      isRequesting[postId] = false;
      notifyListeners();
    }
  }

  // Cancel Food Request
  Future<bool> cancelRequest(String postId) async {
    try {
      final uid = _auth.currentUser?.uid;
      final String? requestId = _requestInfoMap[postId]?['requestId'];
      if (uid == null || requestId == null) return false;

      WriteBatch batch = _db.batch();
      batch.delete(_db.collection('requests').doc(requestId));
      batch.update(_db.collection('posts').doc(postId), {
        "requestedBy": FieldValue.arrayRemove([uid])
      });

      await batch.commit();
      // Local map theke remove kora update confirm korar jonno
      _requestInfoMap.remove(postId);
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  void dispose() {
    _postsSub?.cancel();
    _requestsSub?.cancel();
    super.dispose();
  }
}