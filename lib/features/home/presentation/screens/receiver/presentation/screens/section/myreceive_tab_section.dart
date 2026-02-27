// // import 'package:flutter/material.dart';
// // import '../../../../../../../../core/constants/app_colors.dart';
// // import '../widgets/pending_tab_section.dart';
// // import '../widgets/approved_tab_section.dart';
// // import '../widgets/rejected_tab_section.dart';
// // class ReceiverTabSection extends StatefulWidget {
// //   const ReceiverTabSection({super.key});
// //   @override
// //   State<ReceiverTabSection> createState() => _ReceiverTabSectionState();
// // }
// //
// // class _ReceiverTabSectionState extends State<ReceiverTabSection> with TickerProviderStateMixin {
// //   late TabController _tabController;
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     _tabController = TabController(length: 3, vsync: this);
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Column(
// //       children: [
// //         Container(
// //           decoration: BoxDecoration(
// //             color: Colors.white,
// //             borderRadius: BorderRadius.circular(12),
// //             boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
// //           ),
// //           child: TabBar(
// //             controller: _tabController,
// //             // tabAlignment: TabAlignment.start,
// //             labelColor: AppColor.green,
// //             unselectedLabelColor: Colors.grey,
// //             indicatorSize: TabBarIndicatorSize.label,
// //             indicatorColor: AppColor.green,
// //             labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
// //             tabs: const [
// //               Tab(text: "Pending"),
// //               Tab(text: "Approved"),
// //               Tab(text: "Rejected"),
// //             ],
// //           ),
// //         ),
// //         const SizedBox(height: 10),
// //         SizedBox(
// //           height: 380, // 🔹 ফিক্সড হাইট যাতে স্ক্রল স্মুথ থাকে
// //           child: TabBarView(
// //             controller: _tabController,
// //             children: const [
// //               PendingTab(),
// //               ApprovedTab(),
// //               RejectedTab(),
// //             ],
// //           ),
// //         ),
// //       ],
// //     );
// //   }
// // }
//
// import 'package:flutter/material.dart';
// import '../../../../../../../../core/constants/app_colors.dart';
// import '../widgets/pending_tab_section.dart';
// import '../widgets/approved_tab_section.dart';
// import '../widgets/rejected_tab_section.dart';
//
// class ReceiverTabSection extends StatefulWidget {
//   const ReceiverTabSection({super.key});
//   @override
//   State<ReceiverTabSection> createState() => _ReceiverTabSectionState();
// }
//
// class _ReceiverTabSectionState extends State<ReceiverTabSection> with TickerProviderStateMixin {
//   late TabController _tabController;
//
//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: 3, vsync: this);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final bool isDark = Theme.of(context).brightness == Brightness.dark;
//
//     return Expanded( // 🔹 পুরো হাইট পাওয়ার জন্য Expanded ব্যবহার করুন
//       child: Column(
//         children: [
//           Container(
//             margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
//             decoration: BoxDecoration(
//               color: isDark ? Colors.grey[900] : Colors.white,
//               borderRadius: BorderRadius.circular(12),
//               boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
//             ),
//             child: TabBar(
//               controller: _tabController,
//               labelColor: AppColor.green,
//               unselectedLabelColor: Colors.grey,
//               indicatorSize: TabBarIndicatorSize.label,
//               indicatorColor: AppColor.green,
//               labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
//               tabs: const [
//                 Tab(text: "Pending"),
//                 Tab(text: "Approved"),
//                 Tab(text: "Rejected"),
//               ],
//             ),
//           ),
//           const SizedBox(height: 10),
//           Expanded( // 🔹 ফিক্সড হাইটের বদলে Expanded যাতে সব ডেটা দেখা যায়
//             child: TabBarView(
//               controller: _tabController,
//               children: const [
//                 PendingTab(),
//                 ApprovedTab(),
//                 RejectedTab(),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }



import 'package:flutter/material.dart';
import '../../../../../../../../core/constants/app_colors.dart';
import '../widgets/pending_tab_section.dart';
import '../widgets/approved_tab_section.dart';
import '../widgets/rejected_tab_section.dart';

class ReceiverTabSection extends StatefulWidget {
  const ReceiverTabSection({super.key});
  @override
  State<ReceiverTabSection> createState() => _ReceiverTabSectionState();
}

class _ReceiverTabSectionState extends State<ReceiverTabSection> with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    // 🔹 সমাধান ১: Parent থেকে Expanded সরিয়ে এখানে সরাসরি Column ব্যবহার করা হয়েছে
    return Column(
      mainAxisSize: MainAxisSize.min, // 🔹 কন্টেন্ট অনুযায়ী সাইজ নিবে
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: isDark ? Colors.grey[900] : Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
          ),
          child: TabBar(
            controller: _tabController,
            labelColor: AppColor.green,
            unselectedLabelColor: Colors.grey,
            indicatorSize: TabBarIndicatorSize.label,
            indicatorColor: AppColor.green,
            labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            tabs: const [
              Tab(text: "Pending"),
              Tab(text: "Approved"),
              Tab(text: "Rejected"),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // 🔹 সমাধান ২: যদি এটি স্ক্রলভিউ এর ভেতরে থাকে, তবে একটি নির্দিষ্ট উচ্চতা দিতে হবে।
        // আর যদি আপনি পুরো স্ক্রিন জুড়ে দেখাতে চান, তবে নিচের অংশটি সরাসরি ব্যবহার করুন।
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.6, // 🔹 স্ক্রিনের ৬০% জায়গা নিবে
          child: TabBarView(
            controller: _tabController,
            children: const [
              PendingTab(),
              ApprovedTab(),
              RejectedTab(),
            ],
          ),
        ),
      ],
    );
  }
}