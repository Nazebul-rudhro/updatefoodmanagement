// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../provider/receiver_provider.dart';
//
// class PendingTab extends StatelessWidget {
//   const PendingTab({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     // ডার্ক মোড চেক (অপশনাল, ডিজাইনের জন্য)
//     final bool isDark = Theme.of(context).brightness == Brightness.dark;
//
//     return Consumer<ReceiverProvider>(
//       builder: (context, provider, child) {
//         final posts = provider.pendingPosts;
//
//         if (provider.isLoading) {
//           return const Center(child: CircularProgressIndicator());
//         }
//
//         if (posts.isEmpty) {
//           return Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Icon(Icons.hourglass_empty, size: 64, color: Colors.grey[400]),
//                 const SizedBox(height: 10),
//                 const Text("No pending requests", style: TextStyle(color: Colors.grey)),
//               ],
//             ),
//           );
//         }
//
//         return ListView.builder(
//           padding: const EdgeInsets.all(8),
//           itemCount: posts.length,
//           itemBuilder: (context, index) {
//             final post = posts[index];
//
//             return Card(
//               elevation: 2,
//               margin: const EdgeInsets.only(bottom: 12),
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(vertical: 8.0),
//                 child: ListTile(
//                   leading: CircleAvatar(
//                     backgroundColor: Colors.orange, // হালকা কমলা ব্যাকগ্রাউন্ড
//                     child: const Icon(Icons.timer_outlined, color: Colors.orange),
//                   ),
//                   title: Text(
//                       post.foodName,
//                       style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
//                   ),
//                   subtitle: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const SizedBox(height: 4),
//                       Text("For ${post.estimatePersons} persons"),
//                       Text("Address: ${post.pickupAddress}",
//                           maxLines: 1, overflow: TextOverflow.ellipsis,
//                           style: const TextStyle(fontSize: 12)),
//                     ],
//                   ),
//                   trailing: ElevatedButton(
//                     onPressed: () => _showCancelDialog(context, provider, post.postId),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.red.shade50,
//                       foregroundColor: Colors.red,
//                       elevation: 0,
//                       side: BorderSide(color: Colors.red.shade100),
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                     ),
//                     child: const Text("Cancel"),
//                   ),
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
//
//   // রিকোয়েস্ট ক্যানসেল করার জন্য কনফার্মেশন ডায়ালগ
//   void _showCancelDialog(BuildContext context, ReceiverProvider provider, String postId) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text("Cancel Request?"),
//         content: const Text("Are you sure you want to withdraw your food request?"),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text("No"),
//           ),
//           TextButton(
//             onPressed: () async {
//               Navigator.pop(context); // ডায়ালগ বন্ধ করা
//               bool success = await provider.cancelRequest(postId);
//               if (success && context.mounted) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(
//                     content: Text("Request withdrawn successfully"),
//                     backgroundColor: Colors.redAccent,
//                   ),
//                 );
//               }
//             },
//             child: const Text("Yes, Cancel", style: TextStyle(color: Colors.red)),
//           ),
//         ],
//       ),
//     );
//   }
// }



import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../provider/receiver_provider.dart';

class PendingTab extends StatelessWidget {
  const PendingTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ReceiverProvider>(
      builder: (context, provider, child) {
        final posts = provider.pendingPosts;

        if (provider.isLoading && posts.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (posts.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.hourglass_empty_rounded, size: 80, color: Colors.grey[300]),
                const SizedBox(height: 10),
                const Text("No pending requests found", style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: posts.length,
          itemBuilder: (context, index) {
            final post = posts[index];

            return Card(
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.timer_outlined, color: Colors.orange),
                ),
                title: Text(
                  post.foodName,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text("Requested for ${post.estimatePersons} persons\n${post.pickupAddress}"),
                ),
                trailing: TextButton(
                  onPressed: () => _showCancelDialog(context, provider, post.postId),
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                  child: const Text("Cancel", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showCancelDialog(BuildContext context, ReceiverProvider provider, String postId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Cancel Request?"),
        content: const Text("Do you really want to cancel this food request?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("No")),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              bool success = await provider.cancelRequest(postId);
              if (success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Request Cancelled"), backgroundColor: Colors.red),
                );
              }
            },
            child: const Text("Yes, Cancel", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}