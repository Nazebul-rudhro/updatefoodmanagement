// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/foundation.dart';
// import 'package:image_picker/image_picker.dart';
// import '../../../../../../../services/cloudinary_service.dart';
// import '../../../../../../../../services/notification_service.dart';
//
// class DonorProvider extends ChangeNotifier {
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   final FirebaseFirestore _db = FirebaseFirestore.instance;
//   final ImagePicker _picker = ImagePicker();
//
//   bool isLoading = false;
//   List<XFile> selectedImages = [];
//   List<Map<String, dynamic>> receiverRequests = [];
//   List<Map<String, dynamic>> approvedRequests = [];
//
//   // ১. পেন্ডিং এবং অ্যাপ্রুভড রিকোয়েস্ট রিয়েল-টাইমে দেখা
//   void fetchAllRequests() {
//     final user = _auth.currentUser;
//     if (user == null) return;
//
//     // পেন্ডিং রিকোয়েস্ট লিসেনার
//     _db.collection('requests')
//         .where('donorId', isEqualTo: user.uid)
//         .where('status', isEqualTo: 'pending')
//         .snapshots().listen((snapshot) {
//       receiverRequests = snapshot.docs.map((doc) => {"requestId": doc.id, ...doc.data()}).toList();
//       notifyListeners();
//     });
//
//     // অ্যাপ্রুভড এবং ডেলিভারি প্রসেসে থাকা রিকোয়েস্ট লিসেনার
//     _db.collection('requests')
//         .where('donorId', isEqualTo: user.uid)
//         .where('status', whereIn: ['approved', 'ongoing', 'delivered', 'completed'])
//         .snapshots().listen((snapshot) {
//       approvedRequests = snapshot.docs.map((doc) => {"requestId": doc.id, ...doc.data()}).toList();
//       notifyListeners();
//     });
//   }
//
//   // ২. নতুন খাবার পোস্ট করা (ID রিটার্ন করে)
//   Future<String?> submitPost({
//     required String donorId,
//     required String contactPerson,
//     required String donorPhone,
//     required String donorEmail,
//     required String foodName,
//     required String foodType,
//     required String foodCondition,
//     required bool isPartial,
//     required String estimatePersons,
//     required String quantity,
//     required String pickupTime,
//     required String pickupAddress,
//     required String description,
//     required DateTime expiryDate,
//   }) async {
//     _setLoading(true);
//     try {
//       List<String> imageUrls = [];
//       if (selectedImages.isNotEmpty) {
//         imageUrls = await CloudinaryService.uploadImages(selectedImages);
//       }
//
//       final DocumentReference postRef = _db.collection('posts').doc();
//       final String postId = postRef.id;
//
//       await postRef.set({
//         'postId': postId,
//         'donorId': donorId,
//         'contactPerson': contactPerson,
//         'donorPhone': donorPhone,
//         'donorEmail': donorEmail,
//         'foodName': foodName,
//         'foodType': foodType,
//         'foodCondition': foodCondition,
//         'isPartial': isPartial,
//         'estimatePersons': estimatePersons,
//         'remainingPersons': estimatePersons,
//         'quantity': quantity,
//         'pickupTime': pickupTime,
//         'expiryDate': Timestamp.fromDate(expiryDate),
//         'pickupAddress': pickupAddress,
//         'description': description,
//         'imageUrls': imageUrls,
//         'status': 'available',
//         'isClaimed': false,
//         'createdAt': FieldValue.serverTimestamp(),
//       });
//
//       await NotificationService.sendGlobalDonationNotification(
//         foodName: foodName,
//         address: pickupAddress,
//         postId: postId,
//       );
//
//       selectedImages.clear();
//       _setLoading(false);
//       return postId;
//     } catch (e) {
//       debugPrint("Post Submit Error: $e");
//       _setLoading(false);
//       return null;
//     }
//   }
//
//   // ৩. রিসিভারের রিকোয়েস্ট হ্যান্ডেল করা (Approve/Reject)
//   Future<void> handleRequest({
//     required String requestId,
//     required String postId,
//     required String action,
//     required String receiverId,
//     required String foodName,
//     int requestedPersons = 0
//   }) async {
//     try {
//       WriteBatch batch = _db.batch();
//       DocumentReference reqRef = _db.collection('requests').doc(requestId);
//       DocumentReference postRef = _db.collection('posts').doc(postId);
//
//       if (action == 'approved') {
//         DocumentSnapshot postSnap = await postRef.get();
//         if (!postSnap.exists) return;
//         var postData = postSnap.data() as Map<String, dynamic>;
//
//         int currentRemaining = int.tryParse(postData['remainingPersons'].toString()) ?? 0;
//         bool isPartial = postData['isPartial'] ?? false;
//
//         if (isPartial) {
//           int newRemaining = currentRemaining - requestedPersons;
//           batch.update(postRef, {
//             'remainingPersons': (newRemaining < 0 ? 0 : newRemaining).toString(),
//             'status': newRemaining <= 0 ? 'claimed' : 'available',
//             'isClaimed': newRemaining <= 0
//           });
//         } else {
//           batch.update(postRef, {'remainingPersons': "0", 'status': 'claimed', 'isClaimed': true});
//         }
//
//         batch.update(reqRef, {
//           'status': 'approved',
//           'approvedAt': FieldValue.serverTimestamp(),
//           'deliveryStatus': 'pending',
//           'receiverId': receiverId
//         });
//       } else {
//         batch.update(reqRef, {'status': 'rejected'});
//       }
//       await batch.commit();
//     } catch (e) {
//       debugPrint("Handle Request Error: $e");
//     }
//   }
//
//   // ৪. ভলান্টিয়ার অ্যাসাইন করা (FIXED)
//   Future<bool> assignVolunteer(String requestId, String volunteerId, String volunteerName) async {
//     if (requestId.isEmpty) {
//       debugPrint("Error: Request ID is empty");
//       return false;
//     }
//
//     try {
//       _setLoading(true);
//       await _db.collection('requests').doc(requestId).update({
//         'volunteerId': volunteerId,
//         'volunteerName': volunteerName,
//         'deliveryStatus': 'ongoing',
//         'status': 'ongoing', // ভলান্টিয়ার নেওয়ার পর স্ট্যাটাস ongoing হয়ে যাবে
//         'handoverAt': FieldValue.serverTimestamp(),
//       });
//
//       _setLoading(false);
//       notifyListeners();
//       return true;
//     } catch (e) {
//       debugPrint("Assign Volunteer Error: $e");
//       _setLoading(false);
//       return false;
//     }
//   }
//
//   // ৫. ইমেজ পিকিং এবং অন্যান্য
//   void _setLoading(bool val) {
//     isLoading = val;
//     notifyListeners();
//   }
//
//   Future<void> pickImages() async {
//     try {
//       final List<XFile>? images = await _picker.pickMultiImage(imageQuality: 70);
//       if (images != null) {
//         selectedImages.addAll(images);
//         notifyListeners();
//       }
//     } catch (e) {
//       debugPrint("Image Pick Error: $e");
//     }
//   }
//
//   void removeImage(int index) {
//     selectedImages.removeAt(index);
//     notifyListeners();
//   }
// }



import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../../../services/cloudinary_service.dart';
import '../../../../../../../../services/notification_service.dart';

class DonorProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final ImagePicker _picker = ImagePicker();

  bool isLoading = false;
  List<XFile> selectedImages = [];
  List<Map<String, dynamic>> receiverRequests = [];
  List<Map<String, dynamic>> approvedRequests = [];

  // ১. ডাটা রিফ্রেশ এবং লিসেনার সেটআপ
  void fetchAllRequests() {
    final user = _auth.currentUser;
    if (user == null) return;

    // পেন্ডিং রিকোয়েস্ট (Status: pending)
    _db.collection('requests')
        .where('donorId', isEqualTo: user.uid)
        .where('status', isEqualTo: 'pending')
        .snapshots().listen((snapshot) {
      receiverRequests = snapshot.docs.map((doc) => {"requestId": doc.id, ...doc.data()}).toList();
      notifyListeners();
    });

    // অ্যাপ্রুভড এবং ডেলিভারি প্রসেসে থাকা রিকোয়েস্ট (Status: approved, ongoing, completed)
    _db.collection('requests')
        .where('donorId', isEqualTo: user.uid)
        .where('status', whereIn: ['approved', 'ongoing', 'completed'])
        .snapshots().listen((snapshot) {
      approvedRequests = snapshot.docs.map((doc) => {"requestId": doc.id, ...doc.data()}).toList();
      notifyListeners();
    });
  }

  // ২. নতুন খাবার পোস্ট করা
  Future<String?> submitPost({
    required String donorId,
    required String contactPerson,
    required String donorPhone,
    required String donorEmail,
    required String foodName,
    required String foodType,
    required String foodCondition,
    required bool isPartial,
    required String estimatePersons,
    required String quantity,
    required String pickupTime,
    required String pickupAddress,
    required String description,
    required DateTime expiryDate,
  }) async {
    _setLoading(true);
    try {
      List<String> imageUrls = [];
      if (selectedImages.isNotEmpty) {
        imageUrls = await CloudinaryService.uploadImages(selectedImages);
      }

      final DocumentReference postRef = _db.collection('posts').doc();
      final String postId = postRef.id;

      await postRef.set({
        'postId': postId,
        'donorId': donorId,
        'contactPerson': contactPerson,
        'donorPhone': donorPhone,
        'donorEmail': donorEmail,
        'foodName': foodName,
        'foodType': foodType,
        'foodCondition': foodCondition,
        'isPartial': isPartial,
        'estimatePersons': estimatePersons,
        'remainingPersons': estimatePersons,
        'quantity': quantity,
        'pickupTime': pickupTime,
        'expiryDate': Timestamp.fromDate(expiryDate),
        'pickupAddress': pickupAddress,
        'description': description,
        'imageUrls': imageUrls,
        'status': 'available',
        'isClaimed': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // গ্লোবাল নোটিফিকেশন পাঠানো
      await NotificationService.sendGlobalDonationNotification(
        foodName: foodName,
        address: pickupAddress,
        postId: postId,
      );

      selectedImages.clear();
      _setLoading(false);
      return postId;
    } catch (e) {
      debugPrint("Post Submit Error: $e");
      _setLoading(false);
      return null;
    }
  }

  // ৩. রিসিভারের রিকোয়েস্ট হ্যান্ডেল করা (Approve/Reject)
  // এটি ভলান্টিয়ারের জন্য ডাটা ওপেন করে দেয়
  Future<void> handleRequest({
    required String requestId,
    required String postId,
    required String action,
    required String receiverId,
    required String foodName,
    int requestedPersons = 0
  }) async {
    try {
      WriteBatch batch = _db.batch();
      DocumentReference reqRef = _db.collection('requests').doc(requestId);
      DocumentReference postRef = _db.collection('posts').doc(postId);

      if (action == 'approved') {
        DocumentSnapshot postSnap = await postRef.get();
        if (!postSnap.exists) return;
        var postData = postSnap.data() as Map<String, dynamic>;

        int currentRemaining = int.tryParse(postData['remainingPersons'].toString()) ?? 0;
        bool isPartial = postData['isPartial'] ?? false;

        // পোস্টের কোয়ান্টিটি আপডেট
        if (isPartial) {
          int newRemaining = currentRemaining - requestedPersons;
          batch.update(postRef, {
            'remainingPersons': (newRemaining < 0 ? 0 : newRemaining).toString(),
            'status': newRemaining <= 0 ? 'claimed' : 'available',
            'isClaimed': newRemaining <= 0
          });
        } else {
          batch.update(postRef, {'remainingPersons': "0", 'status': 'claimed', 'isClaimed': true});
        }

        // রিকোয়েস্ট আপডেট (যাতে ভলান্টিয়ার দেখতে পায়)
        batch.update(reqRef, {
          'status': 'approved', // এই স্ট্যাটাসটিই ভলান্টিয়ারকে Available ট্যাবে দেখাবে
          'approvedAt': FieldValue.serverTimestamp(),
          'deliveryStatus': 'pending',
          'volunteerId': null, // নিশ্চিত করা যে ভলান্টিয়ার আইডি নাল আছে
          'receiverId': receiverId
        });
      } else {
        batch.update(reqRef, {'status': 'rejected'});
      }
      await batch.commit();
      notifyListeners();
    } catch (e) {
      debugPrint("Handle Request Error: $e");
    }
  }

  // ৪. ডোনার যদি নিজে কোনো ভলান্টিয়ারকে হ্যান্ডওভার করতে চায়
  Future<bool> assignVolunteer(String requestId, String volunteerId, String volunteerName) async {
    if (requestId.isEmpty) return false;

    try {
      _setLoading(true);
      await _db.collection('requests').doc(requestId).update({
        'volunteerId': volunteerId,
        'volunteerName': volunteerName,
        'deliveryStatus': 'pending',
        'status': 'ongoing', // সরাসরি অনগোয়িং এ চলে যাবে
        'handoverAt': FieldValue.serverTimestamp(),
      });

      _setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Assign Volunteer Error: $e");
      _setLoading(false);
      return false;
    }
  }

  // ৫. হেল্পার মেথড এবং ইমেজ পিকার
  void _setLoading(bool val) {
    isLoading = val;
    notifyListeners();
  }

  Future<void> pickImages() async {
    try {
      final List<XFile>? images = await _picker.pickMultiImage(imageQuality: 70);
      if (images != null) {
        selectedImages.addAll(images);
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Image Pick Error: $e");
    }
  }

  void removeImage(int index) {
    selectedImages.removeAt(index);
    notifyListeners();
  }
}