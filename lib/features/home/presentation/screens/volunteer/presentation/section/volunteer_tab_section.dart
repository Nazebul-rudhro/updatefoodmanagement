// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:url_launcher/url_launcher.dart';
// import '../../../../../../../core/constants/app_colors.dart';
// import '../../../../../../auth/provider/generic_auth_provider.dart';
// import '../../../../../../../../services/notification_service.dart';
// import '../provider/volunteer_provider.dart';
//
// class VolunteerTabSection extends StatefulWidget {
//   final TabController tabController;
//   const VolunteerTabSection({super.key, required this.tabController});
//
//   @override
//   State<VolunteerTabSection> createState() => _VolunteerTabSectionState();
// }
//
// class _VolunteerTabSectionState extends State<VolunteerTabSection> {
//   String? _loadingRequestId;
//   bool _isActionProcessing = false;
//
//   Future<void> _makeCall(String phoneNumber) async {
//     final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
//     if (await canLaunchUrl(launchUri)) await launchUrl(launchUri);
//   }
//
//   Future<void> _openMap(String address) async {
//     final url = "https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(address)}";
//     if (await canLaunchUrl(Uri.parse(url))) await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final bool isDark = Theme.of(context).brightness == Brightness.dark;
//     return Column(
//       children: [
//         TabBar(
//           controller: widget.tabController,
//           labelColor: AppColor.green,
//           unselectedLabelColor: isDark ? Colors.white70 : Colors.black54,
//           indicatorColor: AppColor.green,
//           tabs: const [Tab(text: "Available"), Tab(text: "Ongoing"), Tab(text: "Completed")],
//         ),
//         Expanded(
//           child: TabBarView(
//             controller: widget.tabController,
//             children: [ _buildList(0), _buildList(1), _buildList(2) ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildList(int tabIndex) {
//     final vProvider = Provider.of<VolunteerProvider>(context);
//     final authProvider = Provider.of<GenericAuthProvider>(context, listen: false);
//     final String userUid = authProvider.user?.uid ?? "";
//
//     return StreamBuilder<QuerySnapshot>(
//       stream: tabIndex == 0 ? vProvider.getAvailableRequests() :
//       tabIndex == 1 ? vProvider.getMyDeliveries(userUid) :
//       vProvider.getCompletedDeliveries(userUid),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
//         final docs = snapshot.data?.docs ?? [];
//         if (docs.isEmpty) return Center(child: Text("No items in ${tabIndex == 0 ? "Available" : tabIndex == 1 ? "Ongoing" : "Completed"}"));
//
//         return ListView.builder(
//           padding: const EdgeInsets.all(12),
//           itemCount: docs.length,
//           itemBuilder: (context, index) {
//             final data = docs[index].data() as Map<String, dynamic>;
//             return _buildCard(data, docs[index].id, tabIndex, vProvider, authProvider);
//           },
//         );
//       },
//     );
//   }
//
//   Widget _buildCard(Map<String, dynamic> data, String id, int tab, VolunteerProvider vp, GenericAuthProvider auth) {
//     return Card(
//       margin: const EdgeInsets.only(bottom: 20),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//       child: Column(
//         children: [
//           _fetchFoodDetailsHeader(data['postId'] ?? ""),
//           Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Column(
//               children: [
//                 _buildDeliveryStep("PICKUP FROM (DONOR)", data['donorId'], Icons.storefront, Colors.orange, data['postId']),
//                 _buildStepConnector(),
//                 _buildDeliveryStep("DELIVER TO (RECEIVER)", data['receiverId'], Icons.location_on, AppColor.green, null),
//                 const Divider(height: 30),
//                 if (tab != 2) _buildBtn(tab, id, vp, auth, data),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildDeliveryStep(String title, String uid, IconData icon, Color color, String? postId) {
//     return FutureBuilder<DocumentSnapshot>(
//       future: FirebaseFirestore.instance.collection('users').doc(uid).get(), // ✅ কালেকশন users করা হয়েছে
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) return const LinearProgressIndicator();
//         final userData = snapshot.data?.data() as Map<String, dynamic>? ?? {};
//         final String name = userData['fullName'] ?? userData['name'] ?? "Unknown";
//         final String phone = userData['phone'] ?? "";
//
//         return FutureBuilder<DocumentSnapshot>(
//           future: postId != null ? FirebaseFirestore.instance.collection('posts').doc(postId).get() : null,
//           builder: (context, postSnap) {
//             String address = userData['address'] ?? "No Address";
//             if (postId != null && postSnap.hasData) {
//               address = (postSnap.data?.data() as Map<String, dynamic>?)?['pickupAddress'] ?? address;
//             }
//
//             return Row(
//               children: [
//                 CircleAvatar(backgroundColor: color.withOpacity(0.1), child: Icon(icon, color: color)),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(title, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
//                       Text(name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//                       Text(address, style: const TextStyle(fontSize: 12)),
//                       Row(
//                         children: [
//                           TextButton.icon(onPressed: () => _makeCall(phone), icon: const Icon(Icons.call, size: 16), label: const Text("Call")),
//                           TextButton.icon(onPressed: () => _openMap(address), icon: const Icon(Icons.map, size: 16), label: const Text("Map")),
//                         ],
//                       )
//                     ],
//                   ),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );
//   }
//
//   Widget _buildBtn(int tab, String id, VolunteerProvider vp, GenericAuthProvider auth, Map<String, dynamic> data) {
//     bool loading = _loadingRequestId == id && _isActionProcessing;
//
//     // বাটন টেক্সট লজিক
//     String btnText = tab == 0 ? "ACCEPT DELIVERY" :
//     (data['deliveryStatus'] == 'picked_up' ? "MARK AS COMPLETED" : "CONFIRM PICKUP");
//
//     return ElevatedButton(
//       style: ElevatedButton.styleFrom(backgroundColor: AppColor.green, minimumSize: const Size(double.infinity, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
//       onPressed: loading ? null : () async {
//         setState(() { _loadingRequestId = id; _isActionProcessing = true; });
//         try {
//           if (tab == 0) {
//             // ১. ভলান্টিয়ার ডেলিভারিটি নিজের নামে নিবে (Available -> Ongoing)
//             await vp.acceptDelivery(id, auth.user!.uid, auth.userData?['fullName'] ?? "Volunteer");
//             ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Accepted! Check Ongoing tab.")));
//             widget.tabController.animateTo(1);
//           } else {
//             if (data['deliveryStatus'] == 'picked_up') {
//               // ৩. ডেলিভারি সম্পন্ন (Ongoing -> Completed)
//               await vp.completeDelivery(requestId: id);
//               widget.tabController.animateTo(2);
//             } else {
//               // ২. পিকআপ নিশ্চিত করা
//               await vp.confirmPickup(id);
//               ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Food Picked Up! Now deliver to Receiver.")));
//             }
//           }
//         } catch (e) {
//           ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
//         } finally {
//           if (mounted) setState(() { _loadingRequestId = null; _isActionProcessing = false; });
//         }
//       },
//       child: loading ? const CircularProgressIndicator(color: Colors.white) : Text(btnText, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
//     );
//   }
//
//   Widget _buildStepConnector() => Container(margin: const EdgeInsets.only(left: 20), height: 20, width: 2, color: Colors.grey[300]);
//
//   Widget _fetchFoodDetailsHeader(String pid) {
//     return FutureBuilder<DocumentSnapshot>(
//       future: FirebaseFirestore.instance.collection('posts').doc(pid).get(),
//       builder: (context, snapshot) {
//         final d = snapshot.data?.data() as Map<String, dynamic>? ?? {};
//         return Container(
//           padding: const EdgeInsets.all(16),
//           width: double.infinity,
//           decoration: BoxDecoration(color: AppColor.green.withOpacity(0.1), borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
//           child: Text(d['foodName'] ?? "Loading...", style: const TextStyle(fontWeight: FontWeight.bold, color: AppColor.green)),
//         );
//       },
//     );
//   }
// }


import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../../../../core/constants/app_colors.dart';
import '../../../../../../auth/provider/generic_auth_provider.dart';
import '../provider/volunteer_provider.dart';

class VolunteerTabSection extends StatefulWidget {
  final TabController tabController;
  const VolunteerTabSection({super.key, required this.tabController});

  @override
  State<VolunteerTabSection> createState() => _VolunteerTabSectionState();
}

class _VolunteerTabSectionState extends State<VolunteerTabSection> {
  String? _loadingRequestId;
  bool _isActionProcessing = false;

  Future<void> _makeCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) await launchUrl(launchUri);
  }

  Future<void> _openMap(String address) async {
    final url = "https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(address)}";
    if (await canLaunchUrl(Uri.parse(url))) await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        TabBar(
          controller: widget.tabController,
          labelColor: AppColor.green,
          unselectedLabelColor: isDark ? Colors.white70 : Colors.black54,
          indicatorColor: AppColor.green,
          tabs: const [Tab(text: "Available"), Tab(text: "Ongoing"), Tab(text: "Completed")],
        ),
        Expanded(
          child: TabBarView(
            controller: widget.tabController,
            children: [ _buildList(0), _buildList(1), _buildList(2) ],
          ),
        ),
      ],
    );
  }

  Widget _buildList(int tabIndex) {
    final vProvider = Provider.of<VolunteerProvider>(context);
    final authProvider = Provider.of<GenericAuthProvider>(context, listen: false);
    final String userUid = authProvider.user?.uid ?? "";

    return StreamBuilder<QuerySnapshot>(
      stream: tabIndex == 0 ? vProvider.getAvailableRequests() :
      tabIndex == 1 ? vProvider.getMyDeliveries(userUid) :
      vProvider.getCompletedDeliveries(userUid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());

        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return Center(child: Text("No items in ${tabIndex == 0 ? "Available" : tabIndex == 1 ? "Ongoing" : "Completed"}"));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            return _buildCard(data, docs[index].id, tabIndex, vProvider, authProvider);
          },
        );
      },
    );
  }

  Widget _buildCard(Map<String, dynamic> data, String id, int tab, VolunteerProvider vp, GenericAuthProvider auth) {
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          _fetchFoodDetailsHeader(data['postId'] ?? ""),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                _buildDeliveryStep("PICKUP FROM (DONOR)", data['donorId'], Icons.storefront, Colors.orange, data['postId']),
                _buildStepConnector(),
                _buildDeliveryStep("DELIVER TO (RECEIVER)", data['receiverId'] ?? data['requesterId'], Icons.location_on, AppColor.green, null),
                const Divider(height: 30),
                if (tab != 2) _buildBtn(tab, id, vp, auth, data),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryStep(String title, String? uid, IconData icon, Color color, String? postId) {
    if (uid == null || uid.isEmpty) return const SizedBox();

    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('users').doc(uid).get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const LinearProgressIndicator();
        final userData = snapshot.data?.data() as Map<String, dynamic>? ?? {};
        final String name = userData['fullName'] ?? userData['name'] ?? "Unknown User";
        final String phone = userData['phone'] ?? "No Phone";

        return FutureBuilder<DocumentSnapshot>(
          future: postId != null ? FirebaseFirestore.instance.collection('posts').doc(postId).get() : null,
          builder: (context, postSnap) {
            String address = userData['address'] ?? "No Address Provided";
            if (postId != null && postSnap.hasData) {
              final postData = postSnap.data?.data() as Map<String, dynamic>?;
              address = postData?['pickupAddress'] ?? address;
            }

            return Row(
              children: [
                CircleAvatar(backgroundColor: color.withOpacity(0.1), child: Icon(icon, color: color)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                      Text(name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                      Text(address, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      Row(
                        children: [
                          TextButton.icon(onPressed: () => _makeCall(phone), icon: const Icon(Icons.call, size: 16), label: const Text("Call", style: TextStyle(fontSize: 12))),
                          TextButton.icon(onPressed: () => _openMap(address), icon: const Icon(Icons.map, size: 16), label: const Text("Map", style: TextStyle(fontSize: 12))),
                        ],
                      )
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildBtn(int tab, String id, VolunteerProvider vp, GenericAuthProvider auth, Map<String, dynamic> data) {
    bool loading = _loadingRequestId == id && _isActionProcessing;

    String btnText = tab == 0 ? "ACCEPT DELIVERY" :
    (data['deliveryStatus'] == 'picked_up' ? "MARK AS COMPLETED" : "CONFIRM PICKUP");

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
          backgroundColor: AppColor.green,
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
      ),
      onPressed: loading ? null : () async {
        setState(() { _loadingRequestId = id; _isActionProcessing = true; });
        try {
          if (tab == 0) {
            await vp.acceptDelivery(id, auth.user!.uid, auth.userData?['fullName'] ?? "Volunteer");
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Accepted! Check Ongoing tab.")));
          } else {
            if (data['deliveryStatus'] == 'picked_up') {
              await vp.completeDelivery(requestId: id);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Mission Completed!")));
            } else {
              await vp.confirmPickup(id);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Food Picked Up!")));
            }
          }
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
        } finally {
          if (mounted) setState(() { _loadingRequestId = null; _isActionProcessing = false; });
        }
      },
      child: loading
          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
          : Text(btnText, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildStepConnector() => Container(margin: const EdgeInsets.only(left: 20), height: 20, width: 2, color: Colors.grey[300]);

  Widget _fetchFoodDetailsHeader(String pid) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('posts').doc(pid).get(),
      builder: (context, snapshot) {
        final d = snapshot.data?.data() as Map<String, dynamic>? ?? {};
        return Container(
          padding: const EdgeInsets.all(16),
          width: double.infinity,
          decoration: BoxDecoration(color: AppColor.green.withOpacity(0.1), borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
          child: Text(d['foodName'] ?? "Loading...", style: const TextStyle(fontWeight: FontWeight.bold, color: AppColor.green, fontSize: 16)),
        );
      },
    );
  }
}