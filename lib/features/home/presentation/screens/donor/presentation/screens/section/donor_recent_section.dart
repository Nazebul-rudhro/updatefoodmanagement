// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:waste_food_management/app/app_theme.dart';
// import 'package:waste_food_management/core/constants/app_colors.dart';
// import '../../../../../../../auth/data/model/post_model.dart';
// import '../../../../../../../widgets/post_detail_screen.dart';
//
// class DonorRecentSection extends StatelessWidget {
//   final VoidCallback onActionTap;
//   const DonorRecentSection({super.key, required this.onActionTap});
//
//   @override
//   Widget build(BuildContext context) {
//     final bool isDark = Theme.of(context).brightness == Brightness.dark;
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // Header
//         Padding(
//           padding: const EdgeInsets.symmetric(vertical: 12.0),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text("My Recent Donations",
//                   style: AppData.heading2.copyWith(fontSize: 19, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Colors.black)),
//               GestureDetector(
//                 onTap: onActionTap,
//                 child: const Text("View All", style: TextStyle(color: AppColor.green, fontWeight: FontWeight.bold, fontSize: 14)),
//               ),
//             ],
//           ),
//         ),
//
//         // StreamBuilder
//         StreamBuilder<List<PostModel>>(
//           stream: getDonorRecentPosts(),
//           builder: (context, snapshot) {
//             if (snapshot.connectionState == ConnectionState.waiting) {
//               return const Center(child: CircularProgressIndicator(color: AppColor.green));
//             }
//             final posts = snapshot.data ?? [];
//             if (posts.isEmpty) return _buildEmptyState(isDark);
//
//             return GridView.builder(
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               itemCount: posts.length,
//               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: 2,
//                 mainAxisSpacing: 12,
//                 crossAxisSpacing: 12,
//                 childAspectRatio: 0.70,
//               ),
//               itemBuilder: (context, index) {
//                 final post = posts[index];
//                 return InkWell(
//                   onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => PostDetailScreen(post: post))),
//                   child: _buildDonorPostCard(post, isDark),
//                 );
//               },
//             );
//           },
//         ),
//       ],
//     );
//   }
//
//   Widget _buildDonorPostCard(PostModel post, bool isDark) {
//     // ডাটা কনভার্সন লজিক
//     int remaining = int.tryParse(post.remainingPersons.toString()) ?? 0;
//     int total = int.tryParse(post.quantity.toString()) ?? 0;
//
//     // 🔥 RequestedBy এরর হ্যান্ডেলিং
//     int requestCount = 0;
//     if (post.requestedBy != null) {
//       requestCount = (post.requestedBy as List).length;
//     }
//
//     String postDate = post.createdAt != null
//         ? DateFormat('dd MMM').format(post.createdAt!.toDate())
//         : "N/A";
//
//     return Container(
//       decoration: BoxDecoration(
//         color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
//         border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade100),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Expanded(
//             flex: 10,
//             child: Stack(
//               children: [
//                 Positioned.fill(
//                   child: ClipRRect(
//                     borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
//                     child: post.imageUrls.isNotEmpty
//                         ? Image.network(post.imageUrls.first, fit: BoxFit.cover)
//                         : Container(color: Colors.grey[200], child: const Icon(Icons.fastfood)),
//                   ),
//                 ),
//                 Positioned(top: 8, left: 8, child: _cardBadge(post.foodType, AppColor.green)),
//                 // রিকোয়েস্ট কাউন্ট ব্যাজ
//                 Positioned(bottom: 8, right: 8, child: _cardBadge("$requestCount Req", Colors.orange)),
//               ],
//             ),
//           ),
//           Expanded(
//             flex: 12,
//             child: Padding(
//               padding: const EdgeInsets.all(8.0),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                 children: [
//                   Text(post.foodName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
//
//                   Row(
//                     children: [
//                       Container(width: 6, height: 6, decoration: BoxDecoration(color: post.status == 'available' ? Colors.green : Colors.red, shape: BoxShape.circle)),
//                       const SizedBox(width: 4),
//                       Text(post.foodCondition, style: const TextStyle(fontSize: 10, color: Colors.grey)),
//                     ],
//                   ),
//
//                   _iconInfo(Icons.people_outline, "$remaining/$total Left"),
//                   _iconInfo(Icons.access_time, post.pickupTime),
//                   _iconInfo(Icons.location_on_outlined, post.pickupAddress),
//
//                   Text(post.isPartial ? "Partial Allowed" : "Full Only", style: const TextStyle(fontSize: 9, color: AppColor.green, fontWeight: FontWeight.bold)),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // Helper Widgets
//   Widget _cardBadge(String text, Color color) => Container(
//     padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
//     decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)),
//     child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold)),
//   );
//
//   Widget _iconInfo(IconData icon, String text) => Row(
//     children: [
//       Icon(icon, size: 12, color: AppColor.green),
//       const SizedBox(width: 4),
//       Expanded(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: Colors.grey))),
//     ],
//   );
//
//   Widget _buildEmptyState(bool isDark) => Center(child: Text("No donations yet", style: TextStyle(color: isDark ? Colors.white38 : Colors.grey)));
//
//   Stream<List<PostModel>> getDonorRecentPosts() {
//     final String? uid = FirebaseAuth.instance.currentUser?.uid;
//     if (uid == null) return Stream.value([]);
//     return FirebaseFirestore.instance
//         .collection('posts')
//         .where('donorId', isEqualTo: uid)
//         .orderBy('createdAt', descending: true)
//         .limit(4)
//         .snapshots()
//         .map((snapshot) => snapshot.docs.map((doc) => PostModel.fromSnapshot(doc)).toList());
//   }
// }


import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:waste_food_management/app/app_theme.dart';
import 'package:waste_food_management/core/constants/app_colors.dart';
import '../../../../../../../auth/data/model/post_model.dart';

class DonorRecentSection extends StatelessWidget {
  final VoidCallback onActionTap;
  const DonorRecentSection({super.key, required this.onActionTap});

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 🔹 Header
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "My Recent Donations",
                style: AppData.heading2.copyWith(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              GestureDetector(
                onTap: onActionTap,
                child: const Text(
                  "View All",
                  style: TextStyle(
                    color: AppColor.green,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),

        // 🔹 StreamBuilder
        StreamBuilder<List<PostModel>>(
          stream: getDonorRecentPosts(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(20.0),
                  child: CircularProgressIndicator(color: AppColor.green),
                ),
              );
            }

            if (snapshot.hasError) {
              return Center(child: Text("Error loading data", style: TextStyle(color: isDark ? Colors.white54 : Colors.black54)));
            }

            final posts = snapshot.data ?? [];
            if (posts.isEmpty) return _buildEmptyState(isDark);

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: posts.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.68, // কার্ডের হাইট একটু বাড়ানো হয়েছে
              ),
              itemBuilder: (context, index) {
                final post = posts[index];
                // 🔹 InkWell রিমুভ করা হয়েছে যাতে ক্লিক না হয়
                return _buildDonorPostCard(post, isDark);
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildDonorPostCard(PostModel post, bool isDark) {
    // ডাটা কনভার্সন
    int remaining = int.tryParse(post.remainingPersons.toString()) ?? 0;
    int total = int.tryParse(post.quantity.toString()) ?? 0;
    int requestCount = post.requestedBy.length;
    String pTime = post.pickupTime.isNotEmpty ? post.pickupTime : "N/A";

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
        border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 📸 ইমেজ সেকশন
          Expanded(
            flex: 10,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    child: post.imageUrls.isNotEmpty
                        ? Image.network(post.imageUrls.first, fit: BoxFit.cover)
                        : Container(color: Colors.grey[200], child: const Icon(Icons.fastfood, color: Colors.grey)),
                  ),
                ),
                Positioned(top: 8, left: 8, child: _cardBadge(post.foodType, AppColor.green)),
                // রিকোয়েস্ট কাউন্ট ব্যাজ
                Positioned(bottom: 8, right: 8, child: _cardBadge("$requestCount Req", Colors.orange)),
              ],
            ),
          ),

          // 📝 টেক্সট ডিটেইলস সেকশন
          Expanded(
            flex: 13,
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    post.foodName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),

                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: post.status == 'available' ? Colors.green : Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        post.foodCondition,
                        style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),

                  const Divider(height: 10, thickness: 0.5),

                  _iconInfo(Icons.people_alt_outlined, "$remaining/$total Left"),
                  _iconInfo(Icons.access_time_rounded, pTime),
                  _iconInfo(Icons.location_on_outlined, post.pickupAddress),

                  const SizedBox(height: 2),
                  Text(
                    post.isPartial ? "• Partial Allowed" : "• Full Only",
                    style: const TextStyle(fontSize: 9, color: AppColor.green, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Helper Widgets ---

  Widget _cardBadge(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(color: color.withOpacity(0.9), borderRadius: BorderRadius.circular(8)),
    child: Text(
      text,
      style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
    ),
  );

  Widget _iconInfo(IconData icon, String text) => Row(
    children: [
      Icon(icon, size: 12, color: AppColor.green),
      const SizedBox(width: 5),
      Expanded(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w500),
        ),
      ),
    ],
  );

  Widget _buildEmptyState(bool isDark) => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 30),
      child: Text("No recent donations found", style: TextStyle(color: isDark ? Colors.white38 : Colors.grey)),
    ),
  );

  Stream<List<PostModel>> getDonorRecentPosts() {
    final String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return Stream.value([]);
    return FirebaseFirestore.instance
        .collection('posts')
        .where('donorId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .limit(4)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => PostModel.fromSnapshot(doc)).toList());
  }
}