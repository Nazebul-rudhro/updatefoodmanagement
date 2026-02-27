// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:waste_food_management/core/constants/app_colors.dart';
// import '../../provider/donor_provider.dart';
// import 'create_donation_dialog.dart' hide DonorProvider;
//
// class MyPostsTabSection extends StatefulWidget {
//   final TabController tabController;
//   const MyPostsTabSection({super.key, required this.tabController});
//
//   @override
//   State<MyPostsTabSection> createState() => _MyPostsTabSectionState();
// }
//
// class _MyPostsTabSectionState extends State<MyPostsTabSection> {
//   @override
//   void initState() {
//     super.initState();
//     // স্ক্রিন লোড হওয়ার সময় ডেটা রিফ্রেশ করা
//     Future.microtask(() => context.read<DonorProvider>().fetchAllRequests());
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final bool isDark = Theme.of(context).brightness == Brightness.dark;
//
//     return Column(
//       children: [
//         Container(
//           color: isDark ? Colors.black26 : Colors.grey[50],
//           child: TabBar(
//             controller: widget.tabController,
//             labelColor: AppColor.green,
//             unselectedLabelColor: isDark ? Colors.white54 : Colors.grey,
//             indicatorColor: AppColor.green,
//             isScrollable: true,
//             tabs: const [
//               Tab(text: "My Post"),
//               Tab(text: "Pending Requests"),
//               Tab(text: "History / Approved"),
//             ],
//           ),
//         ),
//         Expanded(
//           child: TabBarView(
//             controller: widget.tabController,
//             children: [
//               _buildHomeTab(isDark),
//               _buildRequestList(isApproved: false, isDark: isDark),
//               _buildRequestList(isApproved: true, isDark: isDark),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildHomeTab(bool isDark) {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(Icons.post_add_rounded, size: 80, color: isDark ? Colors.white10 : Colors.grey[200]),
//           const SizedBox(height: 16),
//           ElevatedButton.icon(
//             onPressed: () => showDialog(context: context, builder: (_) => const CreateDonationDialog()),
//             icon: const Icon(Icons.add, color: Colors.white),
//             label: const Text("Create New Donation", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: AppColor.green,
//               padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildRequestList({required bool isApproved, required bool isDark}) {
//     return Consumer<DonorProvider>(
//       builder: (context, provider, _) {
//         final list = isApproved ? provider.approvedRequests : provider.receiverRequests;
//
//         if (list.isEmpty) {
//           return Center(
//             child: Text(
//               isApproved ? "No history found" : "No pending requests",
//               style: TextStyle(color: isDark ? Colors.white38 : Colors.grey),
//             ),
//           );
//         }
//
//         return ListView.builder(
//           padding: const EdgeInsets.all(12),
//           physics: const BouncingScrollPhysics(),
//           itemCount: list.length,
//           itemBuilder: (context, index) => _RequestCard(request: list[index]),
//         );
//       },
//     );
//   }
// }
//
// class _RequestCard extends StatelessWidget {
//   final Map<String, dynamic> request;
//   const _RequestCard({required this.request});
//
//   @override
//   Widget build(BuildContext context) {
//     final bool isDark = Theme.of(context).brightness == Brightness.dark;
//     final String status = request['status'] ?? 'pending';
//     final String dStatus = request['deliveryStatus'] ?? 'none';
//
//     return Card(
//       elevation: 2,
//       margin: const EdgeInsets.only(bottom: 16),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         request['foodName'] ?? "Food Item",
//                         style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         "Quantity: ${request['requestedQuantity']} Persons",
//                         style: TextStyle(color: AppColor.green, fontSize: 13, fontWeight: FontWeight.w600),
//                       ),
//                     ],
//                   ),
//                 ),
//                 _buildStatusBadge(status, dStatus),
//               ],
//             ),
//
//             if (request['requesterName'] != null) ...[
//               const SizedBox(height: 8),
//               Text("Requested by: ${request['requesterName']}",
//                   style: const TextStyle(fontSize: 12, color: Colors.grey)),
//             ],
//
//             // ভলান্টিয়ার অ্যাসাইন করার সেকশন
//             if (status == 'approved' && (request['volunteerId'] == null || request['volunteerId'] == ""))
//               _buildVolunteerBids(context, request['requestId'], isDark),
//
//             // যদি ভলান্টিয়ার অলরেডি অ্যাসাইন থাকে
//             if (request['volunteerName'] != null && request['volunteerName'] != "") ...[
//               const Divider(height: 24),
//               Row(
//                 children: [
//                   const Icon(Icons.delivery_dining, size: 18, color: Colors.blue),
//                   const SizedBox(width: 8),
//                   Text("Volunteer: ${request['volunteerName']}",
//                       style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
//                 ],
//               ),
//             ],
//
//             const Divider(height: 24),
//             _buildActionButtons(context, status, dStatus),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildStatusBadge(String status, String deliveryStatus) {
//     Color color = Colors.orange;
//     String label = status.toUpperCase();
//
//     if (status == 'approved') color = Colors.blue;
//     if (status == 'completed' || deliveryStatus == 'completed') {
//       color = AppColor.green;
//       label = "DELIVERED";
//     }
//     if (status == 'rejected') color = Colors.red;
//
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(6),
//       ),
//       child: Text(
//         label,
//         style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
//       ),
//     );
//   }
//
//   Widget _buildVolunteerBids(BuildContext context, String reqId, bool isDark) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Padding(
//           padding: EdgeInsets.only(top: 16, bottom: 8),
//           child: Text("Available Volunteers:", style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
//         ),
//         StreamBuilder<QuerySnapshot>(
//           stream: FirebaseFirestore.instance
//               .collection('requests')
//               .doc(reqId)
//               .collection('pickup_requests')
//               .snapshots(),
//           builder: (context, snapshot) {
//             if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//               return const Text("Waiting for volunteers to apply...",
//                   style: TextStyle(fontSize: 12, color: Colors.orange, fontStyle: FontStyle.italic));
//             }
//             return Column(
//               children: snapshot.data!.docs.map((doc) {
//                 final vData = doc.data() as Map<String, dynamic>;
//                 return Container(
//                   margin: const EdgeInsets.only(bottom: 8),
//                   decoration: BoxDecoration(
//                     color: isDark ? Colors.white10 : Colors.grey[100],
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   child: ListTile(
//                     dense: true,
//                     title: Text(vData['volunteerName'], style: const TextStyle(fontWeight: FontWeight.w600)),
//                     trailing: ElevatedButton(
//                       onPressed: () => context.read<DonorProvider>().assignVolunteer(
//                           reqId, vData['volunteerId'], vData['volunteerName']),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: AppColor.green,
//                         padding: const EdgeInsets.symmetric(horizontal: 12),
//                         visualDensity: VisualDensity.compact,
//                       ),
//                       child: const Text("Handover", style: TextStyle(color: Colors.white, fontSize: 12)),
//                     ),
//                   ),
//                 );
//               }).toList(),
//             );
//           },
//         ),
//       ],
//     );
//   }
//
//   Widget _buildActionButtons(BuildContext context, String status, String dStatus) {
//     if (status != 'pending') {
//       return Row(
//         children: [
//           Icon(
//             dStatus == 'completed' ? Icons.check_circle : Icons.info_outline,
//             size: 16,
//             color: dStatus == 'completed' ? AppColor.green : Colors.grey,
//           ),
//           const SizedBox(width: 8),
//           Text(
//             dStatus == 'completed' ? "Food successfully delivered" : "Request processed",
//             style: const TextStyle(fontSize: 12, color: Colors.grey),
//           ),
//         ],
//       );
//     }
//
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.end,
//       children: [
//         TextButton(
//             onPressed: () => _handle(context, 'rejected'),
//             child: const Text("Reject", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))
//         ),
//         const SizedBox(width: 8),
//         ElevatedButton(
//             onPressed: () => _handle(context, 'approved'),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: AppColor.green,
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//             ),
//             child: const Text("Approve", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))
//         ),
//       ],
//     );
//   }
//
//   void _handle(BuildContext context, String action) {
//     context.read<DonorProvider>().handleRequest(
//       requestId: request['requestId'],
//       postId: request['postId'],
//       action: action,
//       receiverId: request['receiverId'] ?? request['requesterId'] ?? "",
//       foodName: request['foodName'] ?? "Food",
//       requestedPersons: int.tryParse(request['requestedQuantity'].toString()) ?? 0,
//     );
//   }
// }


import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:waste_food_management/core/constants/app_colors.dart';
import '../../provider/donor_provider.dart';
import 'create_donation_dialog.dart' hide DonorProvider;

class MyPostsTabSection extends StatefulWidget {
  final TabController tabController;
  const MyPostsTabSection({super.key, required this.tabController});

  @override
  State<MyPostsTabSection> createState() => _MyPostsTabSectionState();
}

class _MyPostsTabSectionState extends State<MyPostsTabSection> {
  @override
  void initState() {
    super.initState();
    // স্ক্রিন লোড হওয়ার সময় ডেটা রিফ্রেশ করা
    Future.microtask(() => context.read<DonorProvider>().fetchAllRequests());
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Container(
          color: isDark ? Colors.black26 : Colors.grey[50],
          child: TabBar(
            controller: widget.tabController,
            labelColor: AppColor.green,
            unselectedLabelColor: isDark ? Colors.white54 : Colors.grey,
            indicatorColor: AppColor.green,
            isScrollable: true,
            tabs: const [
              Tab(text: "My Post"),
              Tab(text: "Pending Requests"),
              Tab(text: "History / Approved"),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: widget.tabController,
            children: [
              _buildHomeTab(isDark),
              _buildRequestList(isApproved: false, isDark: isDark),
              _buildRequestList(isApproved: true, isDark: isDark),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHomeTab(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.post_add_rounded, size: 80, color: isDark ? Colors.white10 : Colors.grey[200]),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => showDialog(context: context, builder: (_) => const CreateDonationDialog()),
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text("Create New Donation", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColor.green,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestList({required bool isApproved, required bool isDark}) {
    return Consumer<DonorProvider>(
      builder: (context, provider, _) {
        final list = isApproved ? provider.approvedRequests : provider.receiverRequests;

        if (list.isEmpty) {
          return Center(
            child: Text(
              isApproved ? "No history found" : "No pending requests",
              style: TextStyle(color: isDark ? Colors.white38 : Colors.grey),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          physics: const BouncingScrollPhysics(),
          itemCount: list.length,
          itemBuilder: (context, index) => _RequestCard(request: list[index]),
        );
      },
    );
  }
}

class _RequestCard extends StatelessWidget {
  final Map<String, dynamic> request;
  const _RequestCard({required this.request});

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final String status = request['status'] ?? 'pending';
    final String dStatus = request['deliveryStatus'] ?? 'none';

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request['foodName'] ?? "Food Item",
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Quantity: ${request['requestedQuantity']} Persons",
                        style: TextStyle(color: AppColor.green, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                _buildStatusBadge(status, dStatus),
              ],
            ),

            if (request['requesterName'] != null) ...[
              const SizedBox(height: 8),
              Text("Requested by: ${request['requesterName']}",
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],

            // ভলান্টিয়ার অ্যাসাইন করার সেকশন
            if (status == 'approved' && (request['volunteerId'] == null || request['volunteerId'] == ""))
              _buildVolunteerBids(context, request['requestId'], isDark),

            // যদি ভলান্টিয়ার অলরেডি অ্যাসাইন থাকে
            if (request['volunteerName'] != null && request['volunteerName'] != "") ...[
              const Divider(height: 24),
              Row(
                children: [
                  const Icon(Icons.delivery_dining, size: 18, color: Colors.blue),
                  const SizedBox(width: 8),
                  Text("Volunteer: ${request['volunteerName']}",
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                ],
              ),
            ],

            const Divider(height: 24),
            _buildActionButtons(context, status, dStatus),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status, String deliveryStatus) {
    Color color = Colors.orange;
    String label = status.toUpperCase();

    if (status == 'approved') color = Colors.blue;
    if (status == 'completed' || deliveryStatus == 'completed') {
      color = AppColor.green;
      label = "DELIVERED";
    }
    if (status == 'rejected') color = Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildVolunteerBids(BuildContext context, String reqId, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 16, bottom: 8),
          child: Text("Available Volunteers:", style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
        ),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('requests')
              .doc(reqId)
              .collection('pickup_requests')
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Text("Waiting for volunteers to apply...",
                  style: TextStyle(fontSize: 12, color: Colors.orange, fontStyle: FontStyle.italic));
            }
            return Column(
              children: snapshot.data!.docs.map((doc) {
                final vData = doc.data() as Map<String, dynamic>;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white10 : Colors.grey[100],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ListTile(
                    dense: true,
                    title: Text(vData['volunteerName'], style: const TextStyle(fontWeight: FontWeight.w600)),
                    trailing: ElevatedButton(
                      onPressed: () => context.read<DonorProvider>().assignVolunteer(
                          reqId, vData['volunteerId'], vData['volunteerName']),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColor.green,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        visualDensity: VisualDensity.compact,
                      ),
                      child: const Text("Handover", style: TextStyle(color: Colors.white, fontSize: 12)),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, String status, String dStatus) {
    if (status != 'pending') {
      return Row(
        children: [
          Icon(
            dStatus == 'completed' ? Icons.check_circle : Icons.info_outline,
            size: 16,
            color: dStatus == 'completed' ? AppColor.green : Colors.grey,
          ),
          const SizedBox(width: 8),
          Text(
            dStatus == 'completed' ? "Food successfully delivered" : "Request processed",
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton(
            onPressed: () => _handle(context, 'rejected'),
            child: const Text("Reject", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))
        ),
        const SizedBox(width: 8),
        ElevatedButton(
            onPressed: () => _handle(context, 'approved'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColor.green,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text("Approve", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))
        ),
      ],
    );
  }

  void _handle(BuildContext context, String action) {
    context.read<DonorProvider>().handleRequest(
      requestId: request['requestId'],
      postId: request['postId'],
      action: action,
      receiverId: request['receiverId'] ?? request['requesterId'] ?? "",
      foodName: request['foodName'] ?? "Food",
      requestedPersons: int.tryParse(request['requestedQuantity'].toString()) ?? 0,
    );
  }
}