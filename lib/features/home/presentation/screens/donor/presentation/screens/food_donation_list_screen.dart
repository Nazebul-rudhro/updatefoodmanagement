// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:waste_food_management/core/constants/app_colors.dart';
// import '../../../../../../auth/data/model/post_model.dart';
//
// class FoodDonationListScreen extends StatelessWidget {
//   const FoodDonationListScreen({super.key});
//   static const String routeName = "/Food-Donation-List";
//
//   Stream<List<PostModel>> getAllDonorPosts() {
//     final String? uid = FirebaseAuth.instance.currentUser?.uid;
//     if (uid == null) return Stream.value([]);
//
//     return FirebaseFirestore.instance
//         .collection('posts')
//         .where('donorId', isEqualTo: uid)
//         .orderBy('createdAt', descending: true)
//         .snapshots()
//         .map((snapshot) => snapshot.docs
//         .map((doc) => PostModel.fromSnapshot(doc))
//         .toList());
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final bool isDark = Theme.of(context).brightness == Brightness.dark;
//
//     return Scaffold(
//       backgroundColor: isDark ? const Color(0xFF121212) : Colors.grey[50],
//       appBar: AppBar(
//         leading: IconButton(
//           onPressed: () => Navigator.pop(context),
//           icon: Icon(
//             Icons.arrow_back_ios_new_rounded,
//             color: isDark ? AppColor.white : Colors.black87,
//             size: 20,
//           ),
//         ),
//         title: Text(
//           "My Donations History",
//           style: TextStyle(
//             fontSize: 18,
//             fontWeight: FontWeight.bold,
//             color: isDark ? AppColor.white : Colors.black87,
//           ),
//         ),
//         backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
//         elevation: 0,
//         centerTitle: true,
//       ),
//       body: StreamBuilder<List<PostModel>>(
//         stream: getAllDonorPosts(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator(color: AppColor.green));
//           }
//
//           if (snapshot.hasError) {
//             return Center(child: Text("Error: ${snapshot.error}", style: const TextStyle(color: Colors.red)));
//           }
//
//           final posts = snapshot.data ?? [];
//
//           if (posts.isEmpty) {
//             return _buildEmptyState(isDark);
//           }
//
//           return ListView.builder(
//             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//             itemCount: posts.length,
//             itemBuilder: (context, index) {
//               final post = posts[index];
//               // 🔹 InkWell বা GestureDetector রাখা হয়নি, তাই ক্লিক করা যাবে না
//               return Padding(
//                 padding: const EdgeInsets.only(bottom: 16),
//                 child: _buildDonorHistoryCard(post, isDark),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
//
//   Widget _buildDonorHistoryCard(PostModel post, bool isDark) {
//     int remaining = int.tryParse(post.remainingPersons.toString()) ?? 0;
//     int total = int.tryParse(post.quantity.toString()) ?? 0;
//     int requestCount = post.requestedBy.length;
//
//     String postDate = post.expiryDate != null
//         ? DateFormat('dd MMM, yyyy').format(post.expiryDate!)
//         : "N/A";
//
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade200),
//         boxShadow: [
//           BoxShadow(
//               color: Colors.black.withOpacity(isDark ? 0.3 : 0.04),
//               blurRadius: 12,
//               offset: const Offset(0, 5)
//           )
//         ],
//       ),
//       child: Column(
//         children: [
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // 📸 ইমেজ অংশ
//               ClipRRect(
//                 borderRadius: BorderRadius.circular(15),
//                 child: SizedBox(
//                   width: 95,
//                   height: 95,
//                   child: post.imageUrls.isNotEmpty
//                       ? Image.network(post.imageUrls.first, fit: BoxFit.cover)
//                       : Container(color: Colors.grey[200], child: const Icon(Icons.fastfood, color: Colors.grey)),
//                 ),
//               ),
//               const SizedBox(width: 15),
//               // 📝 তথ্য অংশ
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         _badge(post.foodType, AppColor.green.withOpacity(0.12), AppColor.green),
//                         Text(postDate, style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w500)),
//                       ],
//                     ),
//                     const SizedBox(height: 10),
//                     Text(
//                       post.foodName,
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: TextStyle(
//                           fontWeight: FontWeight.bold,
//                           fontSize: 16,
//                           color: isDark ? Colors.white : Colors.black87
//                       ),
//                     ),
//                     const SizedBox(height: 6),
//                     Row(
//                       children: [
//                         Icon(Icons.location_on_outlined, size: 13, color: Colors.grey[500]),
//                         const SizedBox(width: 4),
//                         Expanded(
//                             child: Text(
//                                 post.pickupAddress,
//                                 maxLines: 1,
//                                 overflow: TextOverflow.ellipsis,
//                                 style: const TextStyle(fontSize: 11, color: Colors.grey)
//                             )
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//
//           const Padding(
//             padding: EdgeInsets.symmetric(vertical: 12),
//             child: Divider(height: 1, thickness: 0.6),
//           ),
//
//           // 📊 নিচের স্ট্যাটাস এবং কাউন্টার সেকশন
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               _infoChip(Icons.people_alt_outlined, "$remaining/$total Left", isDark),
//               _infoChip(Icons.notifications_active_outlined, "$requestCount Requests", isDark, color: Colors.orange),
//               _badge(
//                 post.status.toUpperCase(),
//                 post.status == 'available' ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
//                 post.status == 'available' ? Colors.green : Colors.red,
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   // --- হেল্পার উইজেটস ---
//
//   Widget _badge(String text, Color bgColor, Color textColor) => Container(
//     padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
//     decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(10)),
//     child: Text(text, style: TextStyle(color: textColor, fontSize: 10, fontWeight: FontWeight.bold)),
//   );
//
//   Widget _infoChip(IconData icon, String text, bool isDark, {Color? color}) => Row(
//     children: [
//       Icon(icon, size: 15, color: color ?? AppColor.green),
//       const SizedBox(width: 5),
//       Text(
//           text,
//           style: TextStyle(
//               fontSize: 11,
//               fontWeight: FontWeight.w600,
//               color: isDark ? Colors.white70 : Colors.black54
//           )
//       ),
//     ],
//   );
//
//   Widget _buildEmptyState(bool isDark) => Center(
//     child: Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Icon(Icons.history_rounded, size: 70, color: Colors.grey[300]),
//         const SizedBox(height: 15),
//         Text("No donation history found",
//             style: TextStyle(color: isDark ? Colors.white38 : Colors.grey, fontSize: 16)),
//       ],
//     ),
//   );
// }


import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:waste_food_management/core/constants/app_colors.dart';
import '../../../../../../auth/data/model/post_model.dart';

class FoodDonationListScreen extends StatelessWidget {
  const FoodDonationListScreen({super.key});
  static const String routeName = "/Food-Donation-List";

  Stream<List<PostModel>> getAllDonorPosts() {
    final String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return Stream.value([]);

    return FirebaseFirestore.instance
        .collection('posts')
        .where('donorId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => PostModel.fromSnapshot(doc))
        .toList());
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.grey[50],
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: isDark ? AppColor.white : Colors.black87,
            size: 20,
          ),
        ),
        title: Text(
          "My Donations History",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColor.white : Colors.black87,
          ),
        ),
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: StreamBuilder<List<PostModel>>(
        stream: getAllDonorPosts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColor.green));
          }

          if (snapshot.hasError) {
            return Center(
                child: Text("Error: ${snapshot.error}",
                    style: const TextStyle(color: Colors.red)));
          }

          final posts = snapshot.data ?? [];

          if (posts.isEmpty) {
            return _buildEmptyState(isDark);
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final post = posts[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _buildDonorHistoryCard(post, isDark),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildDonorHistoryCard(PostModel post, bool isDark) {
    int remaining = int.tryParse(post.remainingPersons.toString()) ?? 0;
    int total = int.tryParse(post.quantity.toString()) ?? 0;
    int requestCount = post.requestedBy.length;
    String pTime = post.pickupTime.isNotEmpty ? post.pickupTime : "Not Set";

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.3 : 0.04),
              blurRadius: 12,
              offset: const Offset(0, 5))
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 📸 Food Image
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: SizedBox(
                  width: 95,
                  height: 95,
                  child: post.imageUrls.isNotEmpty
                      ? Image.network(post.imageUrls.first, fit: BoxFit.cover)
                      : Container(
                      color: Colors.grey[200],
                      child: const Icon(Icons.fastfood, color: Colors.grey)),
                ),
              ),
              const SizedBox(width: 15),
              // 📝 Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _badge(post.foodType, AppColor.green.withOpacity(0.12),
                            AppColor.green),
                        // 🕒 Pickup Time with Clock Icon
                        Row(
                          children: [
                            Icon(Icons.access_time_rounded,
                                size: 12, color: Colors.grey[500]),
                            const SizedBox(width: 4),
                            Text(pTime,
                                style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      post.foodName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: isDark ? Colors.white : Colors.black87),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined,
                            size: 13, color: Colors.grey[500]),
                        const SizedBox(width: 4),
                        Expanded(
                            child: Text(post.pickupAddress,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 11, color: Colors.grey))),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, thickness: 0.6),
          ),
          // 📊 Status & Counter Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _infoChip(Icons.people_alt_outlined, "$remaining/$total Left", isDark),
              _infoChip(Icons.notifications_active_outlined,
                  "$requestCount Requests", isDark,
                  color: Colors.orange),
              _badge(
                post.status.toUpperCase(),
                post.status == 'available'
                    ? Colors.green.withOpacity(0.1)
                    : Colors.red.withOpacity(0.1),
                post.status == 'available' ? Colors.green : Colors.red,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- Helper Widgets ---

  Widget _badge(String text, Color bgColor, Color textColor) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
        color: bgColor, borderRadius: BorderRadius.circular(10)),
    child: Text(text,
        style: TextStyle(
            color: textColor, fontSize: 10, fontWeight: FontWeight.bold)),
  );

  Widget _infoChip(IconData icon, String text, bool isDark, {Color? color}) =>
      Row(
        children: [
          Icon(icon, size: 15, color: color ?? AppColor.green),
          const SizedBox(width: 5),
          Text(text,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white70 : Colors.black54)),
        ],
      );

  Widget _buildEmptyState(bool isDark) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.history_rounded, size: 70, color: Colors.grey[300]),
        const SizedBox(height: 15),
        Text("No donation history found",
            style: TextStyle(
                color: isDark ? Colors.white38 : Colors.grey,
                fontSize: 16)),
      ],
    ),
  );
}