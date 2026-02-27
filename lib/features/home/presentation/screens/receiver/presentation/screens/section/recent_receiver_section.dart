// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:waste_food_management/core/constants/app_colors.dart';
// import 'package:waste_food_management/features/home/presentation/screens/receiver/presentation/screens/section/receiver_all_post.dart';
// import '../../../../../../../widgets/post_detail_screen.dart';
// import '../../../../../../../auth/data/model/post_model.dart';
// import '../../provider/receiver_provider.dart';
//
// class ReceiverRecentSection extends StatelessWidget {
//   const ReceiverRecentSection({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     // প্রোভাইডার থেকে ফিল্টার করা ডাটা সরাসরি নিচ্ছি
//     final provider = context.watch<ReceiverProvider>();
//     final List<PostModel> recentPosts = provider.availablePostsForMe;
//
//     final bool isDark = Theme.of(context).brightness == Brightness.dark;
//     final double screenWidth = MediaQuery.of(context).size.width;
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         _buildSectionHeader(context, isDark),
//         const SizedBox(height: 12),
//
//         if (provider.isLoading)
//           const Center(
//             child: Padding(
//               padding: EdgeInsets.all(20),
//               child: CircularProgressIndicator(color: AppColor.green),
//             ),
//           )
//         else if (recentPosts.isEmpty)
//           _buildEmptyMessage(isDark)
//         else
//           GridView.builder(
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             // সর্বোচ্চ ৬টি পোস্ট দেখাবে হোমে
//             itemCount: recentPosts.length > 6 ? 6 : recentPosts.length,
//             gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//               crossAxisCount: screenWidth > 600 ? 3 : 2,
//               mainAxisSpacing: 12,
//               crossAxisSpacing: 12,
//               childAspectRatio: 0.65,
//             ),
//             itemBuilder: (context, index) => _DynamicPostCard(post: recentPosts[index]),
//           ),
//       ],
//     );
//   }
//
//   Widget _buildSectionHeader(BuildContext context, bool isDark) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           "Recent Donations",
//           style: TextStyle(
//             color: isDark ? AppColor.white : AppColor.black,
//             fontSize: 18,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         TextButton(
//           onPressed: () => Navigator.push(
//             context,
//             MaterialPageRoute(builder: (context) => const ReceiverAllPost()),
//           ),
//           child: const Text(
//             "See All",
//             style: TextStyle(color: AppColor.green, fontWeight: FontWeight.bold),
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildEmptyMessage(bool isDark) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(30),
//       decoration: BoxDecoration(
//         color: isDark ? Colors.white10 : Colors.grey[100],
//         borderRadius: BorderRadius.circular(15),
//       ),
//       child: const Column(
//         children: [
//           Icon(Icons.fastfood_outlined, color: Colors.grey, size: 40),
//           SizedBox(height: 10),
//           Text(
//             "No active donations found",
//             style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w500),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class _DynamicPostCard extends StatelessWidget {
//   final PostModel post;
//   const _DynamicPostCard({required this.post});
//
//   @override
//   Widget build(BuildContext context) {
//     final bool isDark = Theme.of(context).brightness == Brightness.dark;
//     final int requestCount = post.requestedBy.length;
//
//     return InkWell(
//       onTap: () => Navigator.push(
//         context,
//         MaterialPageRoute(builder: (context) => PostDetailScreen(post: post)),
//       ),
//       child: Container(
//         decoration: BoxDecoration(
//           color: isDark ? AppColor.gray.withOpacity(0.1) : AppColor.white,
//           borderRadius: BorderRadius.circular(15),
//           border: Border.all(color: isDark ? Colors.white10 : Colors.grey[200]!),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.02),
//               blurRadius: 5,
//               offset: const Offset(0, 2),
//             )
//           ],
//         ),
//         child: Column(
//           children: [
//             // ইমেজ সেকশন
//             Expanded(
//               flex: 5,
//               child: Stack(
//                 children: [
//                   Positioned.fill(
//                     child: ClipRRect(
//                       borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
//                       child: post.imageUrls.isNotEmpty
//                           ? Image.network(
//                         post.imageUrls.first,
//                         fit: BoxFit.cover,
//                         errorBuilder: (context, error, stackTrace) => Container(
//                           color: Colors.grey[300],
//                           child: const Icon(Icons.broken_image, color: Colors.white),
//                         ),
//                       )
//                           : Container(
//                         color: Colors.grey[300],
//                         child: const Icon(Icons.fastfood, color: Colors.white),
//                       ),
//                     ),
//                   ),
//                   // রিকোয়েস্ট কাউন্ট ব্যাজ
//                   Positioned(
//                     top: 8,
//                     right: 8,
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
//                       decoration: BoxDecoration(
//                         color: Colors.orange,
//                         borderRadius: BorderRadius.circular(5),
//                       ),
//                       child: Text(
//                         "$requestCount Req",
//                         style: const TextStyle(
//                           color: Colors.white,
//                           fontSize: 9,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                   ),
//                   // ফুড টাইপ ব্যাজ (Veg/Non-Veg)
//                   Positioned(
//                     top: 8,
//                     left: 8,
//                     child: CircleAvatar(
//                       radius: 4,
//                       backgroundColor: post.foodType.toLowerCase() == "vegetarian"
//                           ? Colors.green
//                           : Colors.red,
//                     ),
//                   )
//                 ],
//               ),
//             ),
//             // টেক্সট সেকশন
//             Expanded(
//               flex: 6,
//               child: Padding(
//                 padding: const EdgeInsets.all(8.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       post.foodName,
//                       maxLines: 1,
//                       style: TextStyle(
//                         fontWeight: FontWeight.bold,
//                         fontSize: 13,
//                         color: isDark ? Colors.white : Colors.black,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     ),
//                     Text(
//                       "${post.remainingPersons} portions left",
//                       style: const TextStyle(
//                         color: AppColor.green,
//                         fontSize: 10,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     Row(
//                       children: [
//                         const Icon(Icons.location_on, size: 10, color: AppColor.green),
//                         const SizedBox(width: 4),
//                         Expanded(
//                           child: Text(
//                             post.pickupAddress,
//                             maxLines: 1,
//                             style: const TextStyle(
//                               fontSize: 9,
//                               color: Colors.grey,
//                               overflow: TextOverflow.ellipsis,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 4),
//                     Container(
//                       width: double.infinity,
//                       padding: const EdgeInsets.symmetric(vertical: 6),
//                       decoration: BoxDecoration(
//                         color: AppColor.green,
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: const Center(
//                         child: Text(
//                           "Details",
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontSize: 10,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     )
//                   ],
//                 ),
//               ),
//             )
//           ],
//         ),
//       ),
//     );
//   }
// }



import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:waste_food_management/core/constants/app_colors.dart';
import 'package:waste_food_management/features/home/presentation/screens/receiver/presentation/screens/section/receiver_all_post.dart';
import '../../../../../../../widgets/post_detail_screen.dart';
import '../../../../../../../auth/data/model/post_model.dart';
import '../../provider/receiver_provider.dart';

class ReceiverRecentSection extends StatelessWidget {
  const ReceiverRecentSection({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReceiverProvider>();
    final List<PostModel> recentPosts = provider.availablePostsForMe;

    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final double screenWidth = MediaQuery.of(context).size.width;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildSectionHeader(context, isDark),
        const SizedBox(height: 12),

        if (provider.isLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(color: AppColor.green),
            ),
          )
        else if (recentPosts.isEmpty)
          _buildEmptyMessage(isDark)
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: recentPosts.length > 6 ? 6 : recentPosts.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: screenWidth > 600 ? 3 : 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 14,
              childAspectRatio: 0.62, // ইনফরমেশন বাড়ায় রেশিও একটু কমানো হয়েছে
            ),
            itemBuilder: (context, index) => _DynamicPostCard(post: recentPosts[index]),
          ),
      ],
    );
  }

  Widget _buildSectionHeader(BuildContext context, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "Recent Donations",
          style: TextStyle(
            color: isDark ? AppColor.white : AppColor.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        TextButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ReceiverAllPost()),
          ),
          child: const Row(
            children: [
              Text("See All", style: TextStyle(color: AppColor.green, fontWeight: FontWeight.bold)),
              Icon(Icons.arrow_forward_ios, size: 12, color: AppColor.green),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyMessage(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey[100],
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.white10 : Colors.grey[200]!),
      ),
      child: Column(
        children: [
          Icon(Icons.no_food_outlined, color: Colors.grey.withOpacity(0.5), size: 50),
          const SizedBox(height: 10),
          const Text(
            "No active donations nearby",
            style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _DynamicPostCard extends StatelessWidget {
  final PostModel post;
  const _DynamicPostCard({required this.post});

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final int requestCount = post.requestedBy.length;

    // Remaining time calculation
    String getRemainingTime() {
      if (post.expiryDate == null) return "No Limit";
      final duration = post.expiryDate!.difference(DateTime.now());
      if (duration.isNegative) return "Expired";
      if (duration.inHours > 0) return "${duration.inHours}h left";
      return "${duration.inMinutes}m left";
    }

    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => PostDetailScreen(post: post)),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Section: Image & Badges
            Expanded(
              flex: 5,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                      child: post.imageUrls.isNotEmpty
                          ? Image.network(post.imageUrls.first, fit: BoxFit.cover)
                          : Container(color: Colors.grey[300], child: const Icon(Icons.fastfood, color: Colors.white)),
                    ),
                  ),
                  // Food Condition Badge (e.g., Fresh / Good)
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        post.foodCondition.toUpperCase(),
                        style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  // Requests Badge
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColor.green,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        "$requestCount Requests",
                        style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Bottom Section: Info
            Expanded(
              flex: 6,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Food Name & Veg/Non-Veg Icon
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            post.foodName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.circle,
                          size: 10,
                          color: post.foodType.toLowerCase() == "vegetarian" ? Colors.green : Colors.red,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // Portions & Time Left
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildSmallInfo(Icons.people_alt_outlined, "${post.remainingPersons} Portions"),

                        _buildSmallInfo(Icons.timer_outlined, getRemainingTime(), color: Colors.orange),
                      ],
                    ),
                    SizedBox(height: 5,),
                    Row(
                      children: [
                        _buildSmallInfo(Icons.timer_outlined, "${post.expiryDate}"),
                      ],
                    ),

                    // const Spacer(),

                    SizedBox(height: 5,),
                    // Location
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 12, color: Colors.grey),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            post.pickupAddress,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 10, color: Colors.grey),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // Button
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColor.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColor.green.withOpacity(0.3)),
                      ),
                      child: const Center(
                        child: Text(
                          "Request Food",
                          style: TextStyle(color: AppColor.green, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                    )
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildSmallInfo(IconData icon, String text, {Color color = Colors.grey}) {
    return Row(
      children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}