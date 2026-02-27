//
//
// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:provider/provider.dart';
// import 'package:timeago/timeago.dart' as timeago;
// import '../../../../../../../../core/constants/app_colors.dart';
// import '../../../../../../../auth/data/model/notification_model.dart';
// import '../../../../../../../auth/provider/generic_auth_provider.dart';
//
// class ReceiverNotificationScreen extends StatefulWidget {
//   static String routeName = "receiver-notification";
//   const ReceiverNotificationScreen({super.key});
//
//   @override
//   State<ReceiverNotificationScreen> createState() => _ReceiverNotificationScreenState();
// }
//
// class _ReceiverNotificationScreenState extends State<ReceiverNotificationScreen> {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//   final Map<String, String> _cache = {};
//
//   // প্রোফাইল এবং পোস্ট ডাটা ক্যাশিং (Firebase কল কমানোর জন্য)
//   Future<String> _fetchCachedData(String col, String id, String field, String def) async {
//     String key = "${col}_$id";
//     if (_cache.containsKey(key)) return _cache[key]!;
//     try {
//       var snap = await _firestore.collection(col).doc(id).get();
//       String val = (col == 'accounts')
//           ? (snap.data()?['profile']?[field] ?? def)
//           : (snap.data()?[field] ?? def);
//       _cache[key] = val;
//       return val;
//     } catch (_) { return def; }
//   }
//
//   // নোটিফিকেশন মেসেজ প্রসেসিং
//   Future<List<NotificationModel>> _processReceiverNotifications(List<DocumentSnapshot> docs) async {
//     List<NotificationModel> formattedList = [];
//
//     for (var doc in docs) {
//       try {
//         final data = doc.data() as Map<String, dynamic>?;
//         if (data == null) continue;
//
//         String status = data['status'] ?? "pending";
//         String dStatus = data['deliverystatus'] ?? "none";
//         String postId = data['postId'] ?? "";
//         String donorId = data['donorId'] ?? "";
//         String volunteerName = data['contactPerson'] ?? "A volunteer";
//
//         Timestamp? createdAt = data['createdAt'] as Timestamp?;
//         String timeStr = createdAt != null
//             ? timeago.format(createdAt.toDate(), locale: 'en_short')
//             : "now";
//
//         String foodName = await _fetchCachedData('posts', postId, 'foodName', 'Food Item');
//         String donorName = await _fetchCachedData('accounts', donorId, 'contactPerson', 'Donor');
//
//         String title = "";
//         String body = "";
//         IconData icon = Icons.notifications;
//         Color color = AppColor.green;
//
//         // স্ট্যাটাস অনুযায়ী কন্ডিশন
//         if (status == 'approved' && dStatus == 'none') {
//           title = "🎊 Request Accepted!";
//           body = "Donor $donorName approved your request for '$foodName'. Finding a volunteer...";
//           icon = Icons.star_rounded;
//         } else if (status == 'approved' && dStatus == 'pending') {
//           title = "🤝 Volunteer Assigned";
//           body = "$volunteerName is ready to pick up your '$foodName'.";
//           icon = Icons.person_pin_circle_rounded;
//           color = Colors.blue;
//         } else if (dStatus == 'ongoing') {
//           title = "🚚 Food is on the way!";
//           body = "$volunteerName has picked up your '$foodName' and is coming.";
//           icon = Icons.delivery_dining_rounded;
//           color = Colors.teal;
//         } else if (dStatus == 'completed') {
//           title = "✅ Enjoy Your Meal!";
//           body = "Successfully received '$foodName' delivered by $volunteerName.";
//           icon = Icons.fastfood_rounded;
//           color = AppColor.green;
//         } else if (status == 'rejected') {
//           title = "❌ Request Declined";
//           body = "Sorry, your request for '$foodName' was not accepted.";
//           icon = Icons.cancel_rounded;
//           color = Colors.red;
//         } else { continue; }
//
//         formattedList.add(NotificationModel(
//           id: doc.id,
//           message: title,
//           requestBy: body,
//           time: timeStr,
//           receiverId: data['receiverId'] ?? "",
//           postId: postId,
//           status: status,
//         ));
//       } catch (e) { continue; }
//     }
//     return formattedList;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final auth = context.watch<GenericAuthProvider>();
//     final bool isDark = Theme.of(context).brightness == Brightness.dark;
//
//     return Scaffold(
//       backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF8F9FA),
//       appBar: AppBar(
//         title: const Text("Notifications", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
//         centerTitle: true,
//         backgroundColor: isDark ? const Color(0xFF1E1E1E) : AppColor.soft_green,
//         foregroundColor: isDark ? Colors.white : Colors.black,
//         elevation: 0.5,
//       ),
//       body: auth.user == null
//           ? const Center(child: Text("Please Login"))
//           : StreamBuilder<QuerySnapshot>(
//         stream: _firestore
//             .collection('requests')
//             .where('receiverId', isEqualTo: auth.user!.uid)
//             .orderBy('createdAt', descending: true) // ✅ টাইম সর্টিং
//             .snapshots(),
//         builder: (context, snapshot) {
//           if (snapshot.hasError) return const Center(child: Text("Error: Check Firestore Index"));
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator(color: AppColor.green));
//           }
//           if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//             return _buildEmptyState(isDark);
//           }
//
//           return FutureBuilder<List<NotificationModel>>(
//             future: _processReceiverNotifications(snapshot.data!.docs),
//             builder: (context, fSnapshot) {
//               if (fSnapshot.connectionState == ConnectionState.waiting && !fSnapshot.hasData) {
//                 return const Center(child: CircularProgressIndicator(color: AppColor.green));
//               }
//
//               return ListView.builder(
//                 physics: const BouncingScrollPhysics(),
//                 padding: const EdgeInsets.all(12),
//                 itemCount: fSnapshot.data?.length ?? 0,
//                 itemBuilder: (context, index) {
//                   return _buildNotificationCard(fSnapshot.data![index], isDark);
//                 },
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
//
//   Widget _buildNotificationCard(NotificationModel item, bool isDark) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 12),
//       decoration: BoxDecoration(
//         color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           )
//         ],
//       ),
//       child: ListTile(
//         contentPadding: const EdgeInsets.all(12),
//         leading: CircleAvatar(
//           backgroundColor: AppColor.green.withOpacity(0.1),
//           child: const Icon(Icons.notifications_active_outlined, color: AppColor.green, size: 20),
//         ),
//         title: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Expanded(
//               child: Text(item.message,
//                   style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
//                   maxLines: 1, overflow: TextOverflow.ellipsis),
//             ),
//             Text(item.time, style: TextStyle(color: Colors.grey[500], fontSize: 11)),
//           ],
//         ),
//         subtitle: Padding(
//           padding: const EdgeInsets.only(top: 6),
//           child: Text(item.requestBy,
//               style: TextStyle(color: isDark ? Colors.white70 : Colors.black54, fontSize: 12, height: 1.3)),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildEmptyState(bool isDark) {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(Icons.notifications_none_rounded, size: 70, color: Colors.grey.withOpacity(0.3)),
//           const SizedBox(height: 10),
//           Text("No updates yet", style: TextStyle(color: Colors.grey[600])),
//         ],
//       ),
//     );
//   }
// }




import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../../../../../../core/constants/app_colors.dart';
import '../../../../../../../auth/data/model/notification_model.dart';
import '../../../../../../../auth/provider/generic_auth_provider.dart';

class ReceiverNotificationScreen extends StatefulWidget {
  static String routeName = "receiver-notification";
  const ReceiverNotificationScreen({super.key});

  @override
  State<ReceiverNotificationScreen> createState() => _ReceiverNotificationScreenState();
}

class _ReceiverNotificationScreenState extends State<ReceiverNotificationScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Map<String, String> _cache = {};

  // প্রোফাইল এবং পোস্ট ডাটা ক্যাশিং
  Future<String> _fetchCachedData(String col, String id, String field, String def) async {
    String key = "${col}_$id";
    if (_cache.containsKey(key)) return _cache[key]!;
    try {
      var snap = await _firestore.collection(col).doc(id).get();
      if (!snap.exists) return def;

      String val = (col == 'accounts')
          ? (snap.data()?['profile']?[field] ?? def)
          : (snap.data()?[field] ?? def);
      _cache[key] = val;
      return val;
    } catch (_) { return def; }
  }

  // নোটিফিকেশন মেসেজ প্রসেসিং
  Future<List<Map<String, dynamic>>> _processReceiverNotifications(List<DocumentSnapshot> docs) async {
    List<Map<String, dynamic>> formattedList = [];

    for (var doc in docs) {
      try {
        final data = doc.data() as Map<String, dynamic>?;
        if (data == null) continue;

        String status = data['status'] ?? "pending";
        String dStatus = data['deliverystatus'] ?? "none";
        String postId = data['postId'] ?? "";
        String donorId = data['donorId'] ?? "";
        String volunteerName = data['contactPerson'] ?? "A volunteer";

        Timestamp? createdAt = data['createdAt'] as Timestamp?;
        String timeStr = createdAt != null
            ? timeago.format(createdAt.toDate(), locale: 'en_short')
            : "now";

        String foodName = await _fetchCachedData('posts', postId, 'foodName', 'Food Item');
        String donorName = await _fetchCachedData('accounts', donorId, 'contactPerson', 'Donor');

        String title = "";
        String body = "";
        IconData icon = Icons.notifications;
        Color color = AppColor.green;

        // স্ট্যাটাস লজিক অনুযায়ী আইকন ও কালার সেট
        if (status == 'approved' && dStatus == 'none') {
          title = "🎊 Request Accepted!";
          body = "Donor $donorName approved your request for '$foodName'. Finding a volunteer...";
          icon = Icons.star_rounded;
          color = Colors.orange;
        } else if (status == 'approved' && dStatus == 'pending') {
          title = "🤝 Volunteer Assigned";
          body = "$volunteerName is ready to pick up your '$foodName'.";
          icon = Icons.person_pin_circle_rounded;
          color = Colors.blue;
        } else if (dStatus == 'ongoing') {
          title = "🚚 Food is on the way!";
          body = "$volunteerName has picked up your '$foodName' and is coming.";
          icon = Icons.delivery_dining_rounded;
          color = Colors.teal;
        } else if (dStatus == 'completed') {
          title = "✅ Enjoy Your Meal!";
          body = "Successfully received '$foodName' delivered by $volunteerName.";
          icon = Icons.fastfood_rounded;
          color = AppColor.green;
        } else if (status == 'rejected') {
          title = "❌ Request Declined";
          body = "Sorry, your request for '$foodName' was not accepted.";
          icon = Icons.cancel_rounded;
          color = Colors.red;
        } else {
          continue;
        }

        // ম্যাপ আকারে ডাটা পাস করছি যাতে মডেলের আইকন এরর না দেয়
        formattedList.add({
          'title': title,
          'body': body,
          'time': timeStr,
          'icon': icon,
          'color': color,
        });
      } catch (e) { continue; }
    }
    return formattedList;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<GenericAuthProvider>();
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Notifications", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : AppColor.soft_green,
        foregroundColor: isDark ? Colors.white : Colors.black,
        elevation: 0.5,
      ),
      body: auth.user == null
          ? const Center(child: Text("Please Login"))
          : StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('requests')
            .where('receiverId', isEqualTo: auth.user!.uid)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text("Error: Check Firestore Index"));
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColor.green));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return _buildEmptyState(isDark);
          }

          return FutureBuilder<List<Map<String, dynamic>>>(
            future: _processReceiverNotifications(snapshot.data!.docs),
            builder: (context, fSnapshot) {
              if (fSnapshot.connectionState == ConnectionState.waiting && !fSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator(color: AppColor.green));
              }

              final notifications = fSnapshot.data ?? [];
              if (notifications.isEmpty) return _buildEmptyState(isDark);

              return ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  return _buildNotificationCard(notifications[index], isDark);
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> item, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.06),
            blurRadius: 15,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: (item['color'] as Color).withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(item['icon'] as IconData, color: item['color'] as Color, size: 24),
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(item['title'],
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            Text(item['time'], style: TextStyle(color: Colors.grey[500], fontSize: 11)),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(item['body'],
              style: TextStyle(
                  color: isDark ? Colors.white70 : Colors.black54,
                  fontSize: 12,
                  height: 1.4
              )),
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_off_outlined, size: 80, color: Colors.grey.withOpacity(0.2)),
          const SizedBox(height: 16),
          Text("No notifications found",
              style: TextStyle(color: Colors.grey[600], fontSize: 16, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}