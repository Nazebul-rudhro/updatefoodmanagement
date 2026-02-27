//
// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:provider/provider.dart';
// import 'package:waste_food_management/features/home/presentation/sections/base_screen.dart';
// import '../../../../../../../../core/constants/app_colors.dart';
// import '../../../../../../../auth/data/model/post_model.dart';
// import '../../../../../../../widgets/post_detail_screen.dart'; // পাথ চেক করে নিন
// import '../../provider/receiver_provider.dart';
//
// class ReceiverAllPost extends StatefulWidget {
//   const ReceiverAllPost({super.key});
//
//   @override
//   State<ReceiverAllPost> createState() => _ReceiverAllPostState();
// }
//
// class _ReceiverAllPostState extends State<ReceiverAllPost> {
//   @override
//   void initState() {
//     super.initState();
//     Future.microtask(() => context.read<ReceiverProvider>().fetchAllPosts());
//   }
//
//   // পোস্টটি ভ্যালিড কি না চেক করার লজিক
//   bool isPostValid(PostModel post) {
//     final now = DateTime.now();
//     final int remaining = int.tryParse(post.remainingPersons) ?? 0;
//
//     if (post.status != 'available') return false;
//     if (remaining <= 0) return false; // খাবার না থাকলে দেখাবে না
//     if (post.expiryDate != null) return post.expiryDate!.isAfter(now);
//     return true;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final provider = context.watch<ReceiverProvider>();
//     final bool isDark = Theme.of(context).brightness == Brightness.dark;
//
//     return Scaffold(
//       backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF8F9FA),
//       appBar: AppBar(
//         backgroundColor: AppColor.green,
//         elevation: 0,
//         title: const Text("Available Food Near You",
//             style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
//         centerTitle: true,
//         iconTheme: const IconThemeData(color: Colors.white),
//       ),
//       body: BaseScreen(
//         child: StreamBuilder<QuerySnapshot>(
//           stream: FirebaseFirestore.instance
//               .collection('posts')
//               .where('status', isEqualTo: 'available')
//               .snapshots(),
//           builder: (context, snapshot) {
//             if (snapshot.connectionState == ConnectionState.waiting) {
//               return const Center(child: CircularProgressIndicator(color: AppColor.green));
//             }
//             if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//               return _emptyView("No food available right now", isDark);
//             }
//
//             // ফিল্টারিং: এক্সপায়ারি এবং অবশিষ্ট খাবার চেক
//             final posts = snapshot.data!.docs.map((doc) => PostModel.fromSnapshot(doc)).where((post) {
//               return isPostValid(post);
//             }).toList();
//
//             // সময় অনুযায়ী সর্টিং
//             posts.sort((a, b) {
//               final DateTime dateA = a.createdAt?.toDate() ?? DateTime(2000);
//               final DateTime dateB = b.createdAt?.toDate() ?? DateTime(2000);
//               return dateB.compareTo(dateA);
//             });
//
//             if (posts.isEmpty) return _emptyView("No active donations found", isDark);
//
//             return ListView.separated(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
//               itemCount: posts.length,
//               physics: const BouncingScrollPhysics(),
//               separatorBuilder: (context, index) => const SizedBox(height: 20),
//               itemBuilder: (context, index) {
//                 final post = posts[index];
//                 return InkWell(
//                   onTap: () => Navigator.push(
//                     context,
//                     MaterialPageRoute(builder: (context) => PostDetailScreen(post: post)),
//                   ),
//                   child: _buildFullCard(context, post),
//                 );
//               },
//             );
//           },
//         ),
//       ),
//     );
//   }
//
//   Widget _buildFullCard(BuildContext context, PostModel post) {
//     final bool isDark = Theme.of(context).brightness == Brightness.dark;
//     final double screenWidth = MediaQuery.of(context).size.width;
//
//     return Container(
//       width: double.infinity,
//       decoration: BoxDecoration(
//         color: isDark ? AppColor.gray.withOpacity(0.1) : Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: isDark ? [] : [
//           BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 8))
//         ],
//         border: isDark ? Border.all(color: Colors.white10, width: 0.5) : null,
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // ইমেজ সেকশন
//           Stack(
//             children: [
//               ClipRRect(
//                 borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
//                 child: post.imageUrls.isNotEmpty
//                     ? Image.network(
//                   post.imageUrls.first,
//                   height: screenWidth < 360 ? 160 : 200,
//                   width: double.infinity,
//                   fit: BoxFit.cover,
//                 )
//                     : Container(height: 200, color: Colors.grey[200], child: const Icon(Icons.fastfood, size: 50)),
//               ),
//               Positioned(
//                 top: 12, right: 12,
//                 child: _badge(post.foodType, post.foodType.toLowerCase() == "vegetarian" ? Colors.green : Colors.redAccent),
//               ),
//               // Remaining Badge
//               Positioned(
//                 bottom: 12, left: 12,
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
//                   decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(8)),
//                   child: Text("${post.remainingPersons} Persons Left",
//                       style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
//                 ),
//               ),
//             ],
//           ),
//
//           Padding(
//             padding: const EdgeInsets.all(18),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(post.foodName,
//                     style: TextStyle(
//                         fontSize: 22,
//                         fontWeight: FontWeight.bold,
//                         color: isDark ? Colors.white : Colors.black)),
//                 const SizedBox(height: 4),
//                 Text(post.foodCondition ?? "Freshly Cooked",
//                     style: const TextStyle(color: AppColor.green, fontSize: 13, fontWeight: FontWeight.w600)),
//
//                 const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1, thickness: 0.5)),
//
//                 Wrap(
//                   runSpacing: 8,
//                   spacing: 15,
//                   children: [
//                     _infoLarge(Icons.people_alt_outlined, "For: ${post.estimatePersons} People"),
//                     _infoLarge(Icons.access_time, post.pickupTime ?? "N/A"),
//                     _infoLarge(Icons.location_on_outlined, post.pickupAddress),
//                   ],
//                 ),
//
//                 const SizedBox(height: 20),
//
//                 // বাটন এখন ইউজারকে ডিটেইলসে নিয়ে যাবে
//                 SizedBox(
//                   width: double.infinity,
//                   height: 50,
//                   child: ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: AppColor.green,
//                       foregroundColor: Colors.white,
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
//                       elevation: 0,
//                     ),
//                     onPressed: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (context) => PostDetailScreen(post: post)),
//                       );
//                     },
//                     child: const Text("View Details & Request", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
//                   ),
//                 )
//               ],
//             ),
//           )
//         ],
//       ),
//     );
//   }
//
//   Widget _badge(String text, Color color) => Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//       decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
//       child: Text(text.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.5)));
//
//   Widget _infoLarge(IconData icon, String text) => Row(
//     mainAxisSize: MainAxisSize.min,
//     children: [
//       Icon(icon, size: 16, color: AppColor.green),
//       const SizedBox(width: 6),
//       Flexible(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500))),
//     ],
//   );
//
//   Widget _emptyView(String msg, bool isDark) => Center(
//     child: Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Icon(Icons.no_food_rounded, size: 80, color: isDark ? Colors.white24 : Colors.grey[300]),
//         const SizedBox(height: 16),
//         Text(msg, style: TextStyle(color: isDark ? Colors.white54 : Colors.grey, fontSize: 16, fontWeight: FontWeight.w500)),
//       ],
//     ),
//   );
// }



import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:waste_food_management/features/home/presentation/sections/base_screen.dart';
import '../../../../../../../../core/constants/app_colors.dart';
import '../../../../../../../auth/data/model/post_model.dart';
import '../../../../../../../widgets/post_detail_screen.dart';
import '../../provider/receiver_provider.dart';

class ReceiverAllPost extends StatefulWidget {
  const ReceiverAllPost({super.key});

  @override
  State<ReceiverAllPost> createState() => _ReceiverAllPostState();
}

class _ReceiverAllPostState extends State<ReceiverAllPost> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<ReceiverProvider>().fetchAllPosts());
  }

  bool isPostValid(PostModel post) {
    final now = DateTime.now();
    int remaining = int.tryParse(post.remainingPersons.toString()) ?? 0;

    if (post.status != 'available') return false;
    if (remaining <= 0) return false;
    if (post.expiryDate != null) return post.expiryDate!.isAfter(now);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: AppColor.green,
        elevation: 0,
        title: const Text("Available Food Near You",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: BaseScreen(
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('posts')
              .where('status', isEqualTo: 'available')
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: AppColor.green));
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return _emptyView("No food available right now", isDark);
            }

            final posts = snapshot.data!.docs
                .map((doc) => PostModel.fromSnapshot(doc))
                .where((post) => isPostValid(post))
                .toList();

            posts.sort((a, b) {
              final DateTime dateA = a.createdAt?.toDate() ?? DateTime(2000);
              final DateTime dateB = b.createdAt?.toDate() ?? DateTime(2000);
              return dateB.compareTo(dateA);
            });

            if (posts.isEmpty) return _emptyView("No active donations found", isDark);

            return ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              itemCount: posts.length,
              physics: const BouncingScrollPhysics(),
              separatorBuilder: (context, index) => const SizedBox(height: 20),
              itemBuilder: (context, index) {
                final post = posts[index];
                return InkWell(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => PostDetailScreen(post: post)),
                  ),
                  child: _buildFullCard(context, post),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildFullCard(BuildContext context, PostModel post) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final double screenWidth = MediaQuery.of(context).size.width;

    // 🔥 রিকোয়েস্ট কাউন্ট বের করা
    final int requestCount = post.requestedBy.length;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? AppColor.gray.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: isDark ? [] : [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 8))
        ],
        border: isDark ? Border.all(color: Colors.white10, width: 0.5) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
                child: post.imageUrls.isNotEmpty
                    ? Image.network(
                  post.imageUrls.first,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                )
                    : Container(height: 200, color: Colors.grey[200], child: const Icon(Icons.fastfood, size: 50)),
              ),
              // Food Type Badge
              Positioned(
                top: 12, left: 12,
                child: _badge(post.foodType, post.foodType.toLowerCase() == "vegetarian" ? Colors.green : Colors.redAccent),
              ),
              // 🔥 Request Count Badge (নতুন যোগ করা হয়েছে)
              Positioned(
                top: 12, right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    "$requestCount Requests",
                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              // Remaining Status Badge
            ],
          ),

          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(post.foodName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black87)),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(post.foodCondition,
                    style: const TextStyle(color: AppColor.green, fontSize: 12, fontWeight: FontWeight.w600)),

                const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1, thickness: 0.5)),

                // ডিটেইলস রো
                // _infoLarge(Icons.people_outline, "Estimate for ${post.estimatePersons} left", isDark),
                _infoLarge(Icons.people_outline, "${post.remainingPersons} people can still be served", isDark),
                const SizedBox(height: 8),
                _infoLarge(Icons.access_time_rounded, "Pickup: ${post.pickupTime}", isDark),
                const SizedBox(height: 8),
                _infoLarge(Icons.location_on_outlined, post.pickupAddress, isDark),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      elevation: 0,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => PostDetailScreen(post: post)),
                      );
                    },
                    child: const Text("View Details & Request", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _badge(String text, Color color) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
      child: Text(text.toUpperCase(),
          style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.5)));

  Widget _infoLarge(IconData icon, String text, bool isDark) => Row(
    children: [
      Icon(icon, size: 16, color: AppColor.green),
      const SizedBox(width: 8),
      Expanded(
          child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.white70 : Colors.black54
              )
          )
      ),
    ],
  );

  Widget _emptyView(String msg, bool isDark) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.no_food_rounded, size: 80, color: isDark ? Colors.white24 : Colors.grey[300]),
        const SizedBox(height: 16),
        Text(msg, style: TextStyle(color: isDark ? Colors.white54 : Colors.grey, fontSize: 16, fontWeight: FontWeight.w500)),
      ],
    ),
  );
}