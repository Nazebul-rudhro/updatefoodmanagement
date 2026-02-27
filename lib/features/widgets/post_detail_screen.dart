// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:waste_food_management/core/constants/app_colors.dart';
// import 'package:waste_food_management/services/notification_service.dart';
// import '../auth/data/model/post_model.dart';
// import '../home/presentation/screens/receiver/presentation/provider/receiver_provider.dart';
//
// class PostDetailScreen extends StatefulWidget {
//   final PostModel post;
//   const PostDetailScreen({super.key, required this.post});
//
//   @override
//   State<PostDetailScreen> createState() => _PostDetailScreenState();
// }
//
// class _PostDetailScreenState extends State<PostDetailScreen> {
//   int requestedQuantity = 1; // ডিফল্ট রিকোয়েস্ট কোয়ান্টিটি
//
//   @override
//   void initState() {
//     super.initState();
//     // যদি পার্শিয়াল এলাউড না হয়, তবে পুরো পরিমাণটাই রিকোয়েস্ট হবে
//     if (!widget.post.isPartial) {
//       requestedQuantity = int.tryParse(widget.post.remainingPersons) ?? 1;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final provider = context.watch<ReceiverProvider>();
//     final bool isDark = Theme.of(context).brightness == Brightness.dark;
//     final isLoading = provider.isRequesting[widget.post.postId] ?? false;
//
//     return Scaffold(
//       backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF8F9FA),
//       body: CustomScrollView(
//         slivers: [
//           // উপরে সুন্দর ইমেজ স্লাইডার
//           SliverAppBar(
//             expandedHeight: 350,
//             pinned: true,
//             flexibleSpace: FlexibleSpaceBar(
//               background: widget.post.imageUrls.isNotEmpty
//                   ? PageView.builder(
//                 itemCount: widget.post.imageUrls.length,
//                 itemBuilder: (context, index) {
//                   return Image.network(
//                     widget.post.imageUrls[index],
//                     fit: BoxFit.cover,
//                   );
//                 },
//               )
//                   : Container(color: Colors.grey, child: const Icon(Icons.fastfood, size: 80, color: Colors.white)),
//             ),
//           ),
//           SliverToBoxAdapter(
//             child: Container(
//               padding: const EdgeInsets.all(20),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Expanded(
//                         child: Text(widget.post.foodName,
//                             style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
//                       ),
//                       _buildBadge(widget.post.status, Colors.green),
//                     ],
//                   ),
//                   const SizedBox(height: 15),
//
//                   Row(
//                     children: [
//                       _infoCard("Remaining", widget.post.remainingPersons, "Persons", Icons.people, Colors.blue),
//                       const SizedBox(width: 15),
//                       _infoCard("Total Qty", widget.post.quantity, "Items", Icons.inventory_2, Colors.orange),
//                     ],
//                   ),
//
//                   const SizedBox(height: 25),
//
//                   // 🔹 পার্শিয়াল রিকোয়েস্ট ইনপুট সেকশন
//                   if (widget.post.isPartial && widget.post.status == "available")
//                     _buildQuantitySelector(isDark),
//
//                   const Divider(height: 40),
//
//                   _sectionTitle("Pickup Information"),
//                   _detailTile(Icons.location_on, "Address", widget.post.pickupAddress),
//                   _detailTile(Icons.access_time, "Time", widget.post.pickupTime),
//                   _detailTile(Icons.fastfood, "Condition", widget.post.foodCondition),
//
//                   const SizedBox(height: 20),
//                   _sectionTitle("Description"),
//                   Text(widget.post.description, style: const TextStyle(color: Colors.grey, height: 1.5)),
//
//                   const SizedBox(height: 140), // বাটন ক্লিয়ার রাখার জন্য
//                 ],
//               ),
//             ),
//           )
//         ],
//       ),
//       bottomSheet: _buildBottomAction(context, provider, isLoading, isDark),
//     );
//   }
//
//   // কোয়ান্টিটি সিলেক্টর উইজেট
//   Widget _buildQuantitySelector(bool isDark) {
//     int maxAvailable = int.tryParse(widget.post.remainingPersons) ?? 1;
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text("Select Quantity to Request",
//             style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColor.green)),
//         const SizedBox(height: 12),
//         Container(
//           padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
//           decoration: BoxDecoration(
//             color: isDark ? Colors.white10 : Colors.white,
//             borderRadius: BorderRadius.circular(15),
//             border: Border.all(color: AppColor.green.withOpacity(0.3)),
//           ),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               IconButton(
//                 onPressed: requestedQuantity > 1 ? () => setState(() => requestedQuantity--) : null,
//                 icon: const Icon(Icons.remove_circle_outline, color: AppColor.green),
//               ),
//               Column(
//                 children: [
//                   Text("$requestedQuantity",
//                       style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
//                   const Text("Persons", style: TextStyle(fontSize: 10, color: Colors.grey)),
//                 ],
//               ),
//               IconButton(
//                 onPressed: requestedQuantity < maxAvailable ? () => setState(() => requestedQuantity++) : null,
//                 icon: const Icon(Icons.add_circle_outline, color: AppColor.green),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   // বাকি হেল্পার উইজেটগুলো অপরিবর্তিত...
//   Widget _buildBadge(String text, Color color) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
//       decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
//       child: Text(text.toUpperCase(), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
//     );
//   }
//
//   Widget _infoCard(String title, String value, String unit, IconData icon, Color color) {
//     return Expanded(
//       child: Container(
//         padding: const EdgeInsets.all(15),
//         decoration: BoxDecoration(color: color.withOpacity(0.05), borderRadius: BorderRadius.circular(15)),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Icon(icon, color: color, size: 20),
//             const SizedBox(height: 10),
//             Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
//             Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _sectionTitle(String title) => Padding(
//     padding: const EdgeInsets.only(bottom: 10),
//     child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//   );
//
//   Widget _detailTile(IconData icon, String title, String value) => Padding(
//     padding: const EdgeInsets.only(bottom: 12),
//     child: Row(
//       children: [
//         Icon(icon, size: 20, color: AppColor.green),
//         const SizedBox(width: 10),
//         Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//           Text(title, style: const TextStyle(fontSize: 11, color: Colors.grey)),
//           Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
//         ]),
//       ],
//     ),
//   );
//
//   Widget _buildBottomAction(BuildContext context, ReceiverProvider provider, bool isLoading, bool isDark) {
//     return Container(
//       padding: const EdgeInsets.all(20),
//       color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
//       child: Row(
//         children: [
//           Expanded(
//             child: ElevatedButton(
//               onPressed: (isLoading || widget.post.status != "available") ? null : () async {
//                 // এখানে requestedQuantity সহ রিকোয়েস্ট পাঠানোর লজিক
//                 await provider.sendRequest(
//                     widget.post.postId,
//                     widget.post.donorId,
//                     requestedQuantity: requestedQuantity
//                 );
//                 NotificationService.sendNewRequestNotification(
//                     donorId: widget.post.donorId,
//                     foodName: widget.post.foodName,
//                     postId: widget.post.postId
//                 );
//               },
//               style: ElevatedButton.styleFrom(
//                   backgroundColor: AppColor.green,
//                   minimumSize: const Size(double.infinity, 55),
//                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
//               child: isLoading
//                   ? const CircularProgressIndicator(color: Colors.white)
//                   : Text("Request for $requestedQuantity Persons",
//                   style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
//



import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:waste_food_management/core/constants/app_colors.dart';
import 'package:waste_food_management/services/notification_service.dart';
import '../auth/data/model/post_model.dart';
import '../home/presentation/screens/receiver/presentation/provider/receiver_provider.dart';

class PostDetailScreen extends StatefulWidget {
  final PostModel post;
  const PostDetailScreen({super.key, required this.post});

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  int requestedQuantity = 1;

  @override
  void initState() {
    super.initState();
    // যদি পার্শিয়াল এলাউড না হয়, তবে পুরো পরিমাণটাই ফিক্সড থাকবে
    if (!widget.post.isPartial) {
      requestedQuantity = int.tryParse(widget.post.remainingPersons) ?? 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReceiverProvider>();
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final isLoading = provider.isRequesting[widget.post.postId] ?? false;
    int maxAvailable = int.tryParse(widget.post.remainingPersons) ?? 0;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF8F9FA),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 350,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: widget.post.imageUrls.isNotEmpty
                  ? PageView.builder(
                itemCount: widget.post.imageUrls.length,
                itemBuilder: (context, index) => Image.network(widget.post.imageUrls[index], fit: BoxFit.cover),
              )
                  : Container(color: Colors.grey, child: const Icon(Icons.fastfood, size: 80, color: Colors.white)),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text(widget.post.foodName, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold))),
                      _buildBadge(widget.post.status, Colors.green),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      _infoCard("Remaining", widget.post.remainingPersons, "Persons", Icons.people, Colors.blue),
                      const SizedBox(width: 15),
                      // _infoCard("Total Qty", widget.post.quantity, "Items", Icons.inventory_2, Colors.orange),
                    ],
                  ),
                  const SizedBox(height: 25),

                  // 🔥 কোয়ান্টিটি সিলেক্টর (শুধুমাত্র isPartial ট্রু হলে এবং স্টক থাকলে)
                  if (widget.post.isPartial && maxAvailable > 0)
                    _buildQuantitySelector(isDark, maxAvailable),

                  const Divider(height: 40),
                  _sectionTitle("Pickup Information"),
                  _detailTile(Icons.location_on, "Address", widget.post.pickupAddress),
                  _detailTile(Icons.access_time, "Time", widget.post.pickupTime),
                  _detailTile(Icons.fastfood, "Condition", widget.post.foodCondition),
                  const SizedBox(height: 20),
                  _sectionTitle("Description"),
                  Text(widget.post.description, style: const TextStyle(color: Colors.grey, height: 1.5)),
                  const SizedBox(height: 140),
                ],
              ),
            ),
          )
        ],
      ),
      bottomSheet: _buildBottomAction(context, provider, isLoading, isDark, maxAvailable),
    );
  }

  Widget _buildQuantitySelector(bool isDark, int max) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Select Quantity to Request", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColor.green)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
          decoration: BoxDecoration(
            color: isDark ? Colors.white10 : Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: AppColor.green.withOpacity(0.3)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: requestedQuantity > 1 ? () => setState(() => requestedQuantity--) : null,
                icon: const Icon(Icons.remove_circle_outline, color: AppColor.green),
              ),
              Text("$requestedQuantity Persons", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              IconButton(
                onPressed: requestedQuantity < max ? () => setState(() => requestedQuantity++) : null,
                icon: Icon(Icons.add_circle_outline, color: requestedQuantity < max ? AppColor.green : Colors.grey),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomAction(BuildContext context, ReceiverProvider provider, bool isLoading, bool isDark, int max) {
    bool isAvailable = widget.post.status == "available" && max > 0;
    return Container(
      padding: const EdgeInsets.all(20),
      color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      child: ElevatedButton(
        onPressed: (isLoading || !isAvailable) ? null : () async {
          bool success = await provider.sendRequest(widget.post.postId, widget.post.donorId, requestedQuantity: requestedQuantity);
          if (success) {
            NotificationService.sendNewRequestNotification(donorId: widget.post.donorId, foodName: widget.post.foodName, postId: widget.post.postId);
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Request Sent Successfully!"), backgroundColor: AppColor.green));
            Navigator.pop(context);
          }
        },
        style: ElevatedButton.styleFrom(
            backgroundColor: AppColor.green,
            minimumSize: const Size(double.infinity, 55),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
        child: isLoading ? const CircularProgressIndicator(color: Colors.white) : Text("Request for $requestedQuantity Persons", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  // হেল্পার উইজেটস
  Widget _buildBadge(String text, Color color) => Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20)), child: Text(text.toUpperCase(), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)));
  Widget _infoCard(String title, String value, String unit, IconData icon, Color color) => Expanded(child: Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: color.withOpacity(0.05), borderRadius: BorderRadius.circular(15)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: color, size: 20), const SizedBox(height: 10), Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)), Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color))])));
  Widget _sectionTitle(String title) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)));
  Widget _detailTile(IconData icon, String title, String value) => Padding(padding: const EdgeInsets.only(bottom: 12), child: Row(children: [Icon(icon, size: 20, color: AppColor.green), const SizedBox(width: 10), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 11, color: Colors.grey)), Text(value, style: const TextStyle(fontWeight: FontWeight.w500))])]));
}