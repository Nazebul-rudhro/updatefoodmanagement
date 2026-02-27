// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
//
// class VolunteerProvider extends ChangeNotifier {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//
//   // ১. যে রিকোয়েস্টগুলো ডেলিভারির জন্য তৈরি (Donor approved করেছে কিন্তু ভলান্টিয়ার নেই)
//   Stream<QuerySnapshot> getAvailableRequests() {
//     return _firestore.collection('requests')
//         .where('status', isEqualTo: 'approved')
//         .where('volunteerId', isNull: true) // এখানে ভলান্টিয়ার আইডি এখনো নেই
//         .snapshots();
//   }
//
//   // ২. ভলান্টিয়ারের বর্তমান কাজগুলো (Ongoing)
//   Stream<QuerySnapshot> getMyDeliveries(String volunteerId) {
//     return _firestore.collection('requests')
//         .where('volunteerId', isEqualTo: volunteerId)
//         .where('status', isEqualTo: 'ongoing')
//         .snapshots();
//   }
//
//   // ৩. সম্পন্ন করা কাজগুলো
//   Stream<QuerySnapshot> getCompletedDeliveries(String volunteerId) {
//     return _firestore.collection('requests')
//         .where('volunteerId', isEqualTo: volunteerId)
//         .where('status', isEqualTo: 'completed')
//         .snapshots();
//   }
//
//   // ভলান্টিয়ার যখন রিকোয়েস্টটি একসেপ্ট করবে
//   Future<void> acceptDelivery(String requestId, String vId, String vName) async {
//     await _firestore.collection('requests').doc(requestId).update({
//       'volunteerId': vId,
//       'volunteerName': vName,
//       'status': 'ongoing', // স্ট্যাটাস পরিবর্তন হয়ে Ongoing এ যাবে
//       'deliveryStatus': 'pending',
//       'assignedAt': FieldValue.serverTimestamp(),
//     });
//   }
//
//   // ডোনারের কাছ থেকে খাবার সংগ্রহ করলে
//   Future<void> confirmPickup(String requestId) async {
//     await _firestore.collection('requests').doc(requestId).update({
//       'deliveryStatus': 'picked_up',
//       'pickedUpAt': FieldValue.serverTimestamp(),
//     });
//   }
//
//   // রিসিভারকে খাবার দেওয়ার পর সম্পন্ন করা
//   Future<void> completeDelivery({required String requestId}) async {
//     await _firestore.collection('requests').doc(requestId).update({
//       'status': 'completed',
//       'deliveryStatus': 'completed',
//       'completedAt': FieldValue.serverTimestamp(),
//     });
//   }
// }



import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class VolunteerProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ১. যে রিকোয়েস্টগুলো এভেইলেবল (Donor approved করেছে কিন্তু এখনো কেউ নেয়নি)
  Stream<QuerySnapshot> getAvailableRequests() {
    return _firestore.collection('requests')
        .where('status', isEqualTo: 'approved')
        .where('volunteerId', isNull: true)
        .snapshots();
  }

  // ২. ভলান্টিয়ারের বর্তমান কাজগুলো (Ongoing)
  Stream<QuerySnapshot> getMyDeliveries(String volunteerId) {
    return _firestore.collection('requests')
        .where('volunteerId', isEqualTo: volunteerId)
        .where('status', isEqualTo: 'ongoing')
        .snapshots();
  }

  // ৩. সম্পন্ন করা কাজগুলো
  Stream<QuerySnapshot> getCompletedDeliveries(String volunteerId) {
    return _firestore.collection('requests')
        .where('volunteerId', isEqualTo: volunteerId)
        .where('status', isEqualTo: 'completed')
        .snapshots();
  }

  // ভলান্টিয়ার যখন রিকোয়েস্টটি একসেপ্ট করবে
  Future<void> acceptDelivery(String requestId, String vId, String vName) async {
    await _firestore.collection('requests').doc(requestId).update({
      'volunteerId': vId,
      'volunteerName': vName,
      'status': 'ongoing',
      'deliveryStatus': 'pending',
      'assignedAt': FieldValue.serverTimestamp(),
    });
  }

  // ডোনারের কাছ থেকে খাবার সংগ্রহ করলে
  Future<void> confirmPickup(String requestId) async {
    await _firestore.collection('requests').doc(requestId).update({
      'deliveryStatus': 'picked_up',
      'pickedUpAt': FieldValue.serverTimestamp(),
    });
  }

  // রিসিভারকে খাবার দেওয়ার পর সম্পন্ন করা
  Future<void> completeDelivery({required String requestId}) async {
    await _firestore.collection('requests').doc(requestId).update({
      'status': 'completed',
      'deliveryStatus': 'completed',
      'completedAt': FieldValue.serverTimestamp(),
    });
  }
}