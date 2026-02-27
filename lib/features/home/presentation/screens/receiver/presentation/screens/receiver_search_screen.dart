//
//
//
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:waste_food_management/core/constants/app_colors.dart';
// import 'package:waste_food_management/features/home/presentation/sections/base_screen.dart';
// import '../../../../../../../services/notification_service.dart';
//
// class ReceiverSearchScreen extends StatefulWidget {
//   const ReceiverSearchScreen({super.key});
//
//   @override
//   State<ReceiverSearchScreen> createState() => _ReceiverSearchScreenState();
// }
//
// class _ReceiverSearchScreenState extends State<ReceiverSearchScreen> {
//   String _searchQuery = "";
//   final String currentUserId = FirebaseAuth.instance.currentUser?.uid ?? "";
//
//   @override
//   Widget build(BuildContext context) {
//     final bool isDark = Theme.of(context).brightness == Brightness.dark;
//
//     return Scaffold(
//       backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF8F9FA),
//       body: Column(
//         children: [
//           _buildHeader(isDark),
//           Expanded(
//             child: BaseScreen(
//               child: StreamBuilder<QuerySnapshot>(
//                 stream: FirebaseFirestore.instance
//                     .collection('posts')
//                     .where('status', isEqualTo: 'available')
//                     .snapshots(),
//                 builder: (context, snapshot) {
//                   if (snapshot.hasError) return _buildInfoMessage("Error loading items");
//                   if (snapshot.connectionState == ConnectionState.waiting) {
//                     return const Center(child: CircularProgressIndicator(color: AppColor.green));
//                   }
//
//                   final DateTime now = DateTime.now();
//
//                   // ফিল্টারিং লজিক
//                   final filteredDocs = snapshot.data!.docs.where((doc) {
//                     try {
//                       final data = doc.data() as Map<String, dynamic>;
//                       List requestedUsers = data['requestedUsers'] ?? [];
//
//                       // অলরেডি রিকোয়েস্ট করা পোস্ট হাইড থাকবে
//                       if (requestedUsers.contains(currentUserId)) return false;
//
//                       // এক্সপায়ারড পোস্ট হাইড থাকবে
//                       if (data['expiryDate'] != null) {
//                         DateTime expiry = (data['expiryDate'] as Timestamp).toDate();
//                         if (expiry.isBefore(now)) return false;
//                       }
//
//                       // সার্চ কুয়েরি ম্যাচিং
//                       String foodName = (data['foodName'] ?? "").toString().toLowerCase();
//                       return foodName.contains(_searchQuery);
//                     } catch (e) {
//                       return false;
//                     }
//                   }).toList();
//
//                   if (filteredDocs.isEmpty) {
//                     return _emptySearchState(isDark);
//                   }
//
//                   return ListView.builder(
//                     itemCount: filteredDocs.length,
//                     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//                     physics: const BouncingScrollPhysics(),
//                     itemBuilder: (context, index) {
//                       final doc = filteredDocs[index];
//                       final data = doc.data() as Map<String, dynamic>;
//                       data['docId'] = doc.id;
//                       return _buildFoodCard(data, isDark);
//                     },
//                   );
//                 },
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // --- আধুনিক সার্চ হেডার ---
//   Widget _buildHeader(bool isDark) {
//     return Container(
//       padding: const EdgeInsets.only(left: 20, right: 20, top: 60, bottom: 25),
//       decoration: BoxDecoration(
//         color: AppColor.green,
//         borderRadius: const BorderRadius.only(
//           bottomLeft: Radius.circular(30),
//           bottomRight: Radius.circular(30),
//         ),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text("Find Food Nearby 🍏",
//               style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
//           const SizedBox(height: 15),
//           TextField(
//             onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
//             style: const TextStyle(color: Colors.black, fontSize: 14),
//             decoration: InputDecoration(
//               hintText: "Search by food name...",
//               hintStyle: TextStyle(color: Colors.grey[500]),
//               prefixIcon: const Icon(Icons.search, color: AppColor.green),
//               filled: true,
//               fillColor: Colors.white,
//               border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
//               contentPadding: EdgeInsets.zero,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // --- ফুড কার্ড ---
//   Widget _buildFoodCard(Map<String, dynamic> data, bool isDark) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       decoration: BoxDecoration(
//         color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//               color: isDark ? Colors.black26 : Colors.black.withOpacity(0.05),
//               blurRadius: 10,
//               offset: const Offset(0, 4)
//           )
//         ],
//       ),
//       child: InkWell(
//         onTap: () => _showProductDetails(context, data, isDark),
//         borderRadius: BorderRadius.circular(20),
//         child: Row(
//           children: [
//             ClipRRect(
//               borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), bottomLeft: Radius.circular(20)),
//               child: _buildImage(data['imageUrls'], width: 110, height: 110),
//             ),
//             Expanded(
//               child: Padding(
//                 padding: const EdgeInsets.all(12),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(data['foodName'] ?? "Unnamed",
//                         style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: isDark ? Colors.white : Colors.black),
//                         maxLines: 1, overflow: TextOverflow.ellipsis),
//                     const SizedBox(height: 5),
//                     _buildBadge(data['foodType'] ?? "General"),
//                     const SizedBox(height: 8),
//                     Row(
//                       children: [
//                         const Icon(Icons.location_on_outlined, size: 14, color: AppColor.green),
//                         const SizedBox(width: 4),
//                         Expanded(
//                           child: Text(data['pickupAddress'] ?? 'N/A',
//                               style: TextStyle(fontSize: 11, color: isDark ? Colors.grey[400] : Colors.grey[600]),
//                               maxLines: 1, overflow: TextOverflow.ellipsis),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   // --- ডিটেইলস পপ-আপ ---
//   void _showProductDetails(BuildContext context, Map<String, dynamic> data, bool isDark) {
//     showDialog(
//       context: context,
//       builder: (context) => Dialog(
//         backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
//         child: SingleChildScrollView(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               ClipRRect(
//                 borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
//                 child: _buildImage(data['imageUrls'], height: 180, width: double.infinity),
//               ),
//               Padding(
//                 padding: const EdgeInsets.all(20),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(data['foodName'] ?? "Details",
//                         style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
//                     const SizedBox(height: 5),
//                     Text(data['foodCondition'] ?? "Fresh", style: const TextStyle(color: AppColor.green, fontSize: 13, fontWeight: FontWeight.bold)),
//                     const Divider(height: 25),
//                     _detailRow(Icons.timer_outlined, "Pickup", data['pickupTime'], isDark),
//                     _detailRow(Icons.location_on_outlined, "Address", data['pickupAddress'], isDark),
//                     _detailRow(Icons.description_outlined, "Note", data['description'], isDark),
//                     const SizedBox(height: 20),
//                     Row(
//                       children: [
//                         Expanded(
//                           child: TextButton(
//                             onPressed: () => Navigator.pop(context),
//                             child: Text("Close", style: TextStyle(color: isDark ? Colors.white70 : Colors.grey)),
//                           ),
//                         ),
//                         Expanded(
//                           child: ElevatedButton(
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: AppColor.green,
//                               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//                             ),
//                             onPressed: () => _sendRequest(context, data),
//                             child: const Text("Request Now", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   // --- ডাটা সেভ এবং নোটিফিকেশন লজিক ---
//   Future<void> _sendRequest(BuildContext context, Map<String, dynamic> postData) async {
//     try {
//       final String postId = postData['docId'];
//       final String donorId = postData['donorId'] ?? "";
//
//       await FirebaseFirestore.instance.collection('requests').add({
//         'postId': postId,
//         'foodTitle': postData['foodName'],
//         'donorId': donorId,
//         'receiverId': currentUserId,
//         'status': 'pending',
//         'requestTime': FieldValue.serverTimestamp(),
//       });
//
//       await FirebaseFirestore.instance.collection('posts').doc(postId).update({
//         'requestedUsers': FieldValue.arrayUnion([currentUserId])
//       });
//
//       // ডোনারকে নোটিফিকেশন পাঠানো ✅
//       if (donorId.isNotEmpty) {
//         NotificationService.sendNewRequestNotification(
//             donorId: donorId,
//             foodName: postData['foodName'] ?? "Food Item",
//             postId: postId
//         );
//       }
//
//       Navigator.pop(context); // Close dialog
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Request sent successfully!"), backgroundColor: AppColor.green),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red));
//     }
//   }
//
//   // --- হেল্পার উইজেটস ---
//   Widget _detailRow(IconData icon, String label, String? value, bool isDark) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 10),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Icon(icon, size: 18, color: AppColor.green),
//           const SizedBox(width: 10),
//           Expanded(child: Text("$label: ${value ?? 'N/A'}",
//               style: TextStyle(fontSize: 13, color: isDark ? Colors.grey[300] : Colors.black87))),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildBadge(String label) => Container(
//     padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//     decoration: BoxDecoration(color: AppColor.green.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
//     child: Text(label, style: const TextStyle(color: AppColor.green, fontSize: 10, fontWeight: FontWeight.bold)),
//   );
//
//   Widget _buildImage(dynamic urls, {double? height, double? width}) {
//     if (urls != null && urls is List && urls.isNotEmpty) {
//       return Image.network(urls[0], height: height, width: width, fit: BoxFit.cover,
//           errorBuilder: (c, e, s) => Container(width: width, height: height, color: Colors.grey[300], child: const Icon(Icons.fastfood, color: Colors.white)));
//     }
//     return Container(width: width, height: height, color: Colors.grey[300], child: const Icon(Icons.fastfood, color: Colors.white));
//   }
//
//   Widget _emptySearchState(bool isDark) {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(Icons.search_off_rounded, size: 80, color: isDark ? Colors.white10 : Colors.grey[200]),
//           const SizedBox(height: 10),
//           Text("No results found", style: TextStyle(color: isDark ? Colors.grey[600] : Colors.grey)),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildInfoMessage(String msg) => Center(child: Text(msg, style: const TextStyle(color: Colors.grey)));
// }



import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:waste_food_management/core/constants/app_colors.dart';
import 'package:waste_food_management/features/home/presentation/sections/base_screen.dart';
import '../../../../../../auth/data/model/post_model.dart';
import '../../../../../../widgets/post_detail_screen.dart';

class ReceiverSearchScreen extends StatefulWidget {
  const ReceiverSearchScreen({super.key});

  @override
  State<ReceiverSearchScreen> createState() => _ReceiverSearchScreenState();
}

class _ReceiverSearchScreenState extends State<ReceiverSearchScreen> {
  String _searchQuery = "";
  final String currentUserId = FirebaseAuth.instance.currentUser?.uid ?? "";

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF8F9FA),
      body: Column(
        children: [
          _buildHeader(isDark),
          Expanded(
            child: BaseScreen(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('posts')
                    .where('status', isEqualTo: 'available')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) return _buildInfoMessage("Error loading items");
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: AppColor.green));
                  }

                  final DateTime now = DateTime.now();

                  // ফায়ারবেস থেকে আসা ডকুমেন্টগুলোকে PostModel এ কনভার্ট এবং ফিল্টার করা
                  final List<PostModel> filteredPosts = snapshot.data!.docs.map((doc) {
                    return PostModel.fromSnapshot(doc);
                  }).where((post) {
                    // ১. অলরেডি রিকোয়েস্ট করা পোস্ট হাইড থাকবে
                    if (post.requestedBy.contains(currentUserId)) return false;

                    // ২. এক্সপায়ারড পোস্ট হাইড থাকবে
                    if (post.expiryDate != null && post.expiryDate!.isBefore(now)) {
                      return false;
                    }

                    // ৩. সার্চ কুয়েরি ফিল্টার
                    return post.foodName.toLowerCase().contains(_searchQuery);
                  }).toList();

                  if (filteredPosts.isEmpty) return _emptySearchState(isDark);

                  return ListView.builder(
                    itemCount: filteredPosts.length,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    physics: const BouncingScrollPhysics(),
                    itemBuilder: (context, index) {
                      final post = filteredPosts[index];
                      return _buildFoodCard(post, isDark);
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Header with Modern Search Bar ---
  Widget _buildHeader(bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 25),
      decoration: const BoxDecoration(
        color: AppColor.green,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Find Food Nearby 🍏",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 15),
          TextField(
            onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
            style: const TextStyle(color: Colors.black, fontSize: 14),
            decoration: InputDecoration(
              hintText: "Search by food name...",
              hintStyle: TextStyle(color: Colors.grey[500]),
              prefixIcon: const Icon(Icons.search, color: AppColor.green),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }

  // --- Food Item Card ---
  Widget _buildFoodCard(PostModel post, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
        ],
      ),
      child: InkWell(
        onTap: () => _showQuickView(context, post, isDark),
        borderRadius: BorderRadius.circular(20),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(left: Radius.circular(20)),
              child: _buildImage(post.imageUrls, width: 110, height: 110),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(post.foodName,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: isDark ? Colors.white : Colors.black),
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 5),
                    _buildBadge(post.foodType, AppColor.green),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 14, color: AppColor.green),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(post.pickupAddress,
                              style: TextStyle(fontSize: 11, color: isDark ? Colors.grey[400] : Colors.grey[600]),
                              maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Quick Details Dialog ---
  void _showQuickView(BuildContext context, PostModel post, bool isDark) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
              child: _buildImage(post.imageUrls, height: 180, width: double.infinity),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(post.foodName, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                  const SizedBox(height: 15),
                  _detailRow(Icons.timer_outlined, "Pickup", post.pickupTime),
                  _detailRow(Icons.location_on_outlined, "Address", post.pickupAddress),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text("Close", style: TextStyle(color: isDark ? Colors.white70 : Colors.grey)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColor.green,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          onPressed: () {
                            Navigator.pop(context); // ডায়ালগ বন্ধ করা
                            // ✅ সরাসরি PostDetailScreen এ পাঠিয়ে দেওয়া
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PostDetailScreen(post: post),
                              ),
                            );
                          },
                          child: const Text("View Details", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Helpers ---
  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColor.green),
          const SizedBox(width: 10),
          Expanded(child: Text("$label: $value", style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }

  Widget _buildBadge(String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
    child: Text(label.toUpperCase(), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
  );

  Widget _buildImage(List<String> urls, {double? height, double? width}) {
    return (urls.isNotEmpty)
        ? Image.network(urls[0], height: height, width: width, fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _placeholder(width, height))
        : _placeholder(width, height);
  }

  Widget _placeholder(double? w, double? h) => Container(width: w, height: h, color: Colors.grey[200], child: const Icon(Icons.fastfood, color: Colors.white));

  Widget _emptySearchState(bool isDark) => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.search_off_rounded, size: 80, color: isDark ? Colors.white10 : Colors.grey[200]), const Text("No food found", style: TextStyle(color: Colors.grey))]));

  Widget _buildInfoMessage(String msg) => Center(child: Text(msg, style: const TextStyle(color: Colors.grey)));
}