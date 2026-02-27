import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:waste_food_management/features/home/presentation/screens/receiver/presentation/screens/section/myreceive_tab_section.dart';
import 'package:waste_food_management/features/home/presentation/screens/receiver/presentation/screens/section/receiver_notification_screen.dart';
import 'package:waste_food_management/features/home/presentation/screens/receiver/presentation/screens/section/recent_receiver_section.dart';
import '../../../../../../../core/constants/app_colors.dart';
import '../../../../../../auth/data/model/faq_item_model.dart';
import '../../../../../../auth/provider/generic_auth_provider.dart';
import '../../../../sections/base_screen.dart';
import '../../../../sections/faq_section.dart';
import '../../../../sections/header_section.dart';
import '../../../../sections/info_cards_section.dart';
import '../provider/receiver_provider.dart';

class ReceiverHomeScreen extends StatefulWidget {
  static String routeName = "receiver-home";
  const ReceiverHomeScreen({super.key});

  @override
  State<ReceiverHomeScreen> createState() => _ReceiverHomeScreenState();
}

class _ReceiverHomeScreenState extends State<ReceiverHomeScreen> {
  @override
  void initState() {
    super.initState();
    _fetchInitialData();
  }

  void _fetchInitialData() {
    Future.microtask(() {
      if (mounted) {
        context.read<GenericAuthProvider>().fetchUserData();
        context.read<ReceiverProvider>().fetchAllPosts();
      }
    });
  }

  final List<FaqItem> faqList = [
    FaqItem(
      question: "Who will pick up the food?",
      answer: "Verified volunteers or nearby receivers will pick up the food directly from the donor's location.",
    ),
    FaqItem(
      question: "Is there any cost for the Receiver?",
      answer: "No, the food is completely free.",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<GenericAuthProvider>();
    final receiver = context.watch<ReceiverProvider>();
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final userData = auth.userData ?? {};
    final profile = userData['profile'] as Map<String, dynamic>? ?? {};

    final displayName = profile['contactPerson'] ?? profile['businessOrFullName'] ?? "User";
    final int points = profile['points'] ?? 0;
    final int totalReceives = profile['totalReceives'] ?? 0;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColor.primary,
          onRefresh: () async {
            await auth.fetchUserData();
            receiver.fetchAllPosts();
          },
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: BaseScreen(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Header Section ---
                  HeaderSection(
                    name: displayName,
                    role: (auth.selectedRole ?? "Receiver").toUpperCase(),
                    notificationCount: auth.notificationCount,
                    noticicationOnActionTap: () {
                      // auth.resetNotificationCount();
                      Navigator.pushNamed(context, ReceiverNotificationScreen.routeName);
                    },
                  ),
                  const SizedBox(height: 20),

                  // --- Info Cards Section (Matching Volunteer Style) ---
                  InfoCardsSection(
                    title1: "Pending",
                    value1: receiver.pendingPosts.length,
                    // Soft amber for Night Mode, pastel for Light Mode
                    color1: isDark
                        ? const Color(0xFFFFECB3) : AppColor.soft_green,

                    title2: "Received",
                    value2: totalReceives,
                    // Signature Green with Night Mode tint
                    color2: isDark
                        ? AppColor.green
                        : AppColor.green,

                    title3: "Points",
                    value3: points,
                    // Soft blue for Night Mode
                    color3: isDark
                        ? const Color(0xFFFFECB3) : AppColor.soft_green,
                  ),

                  const SizedBox(height: 30),

                  /// --- Tab Section ---
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isDark ? AppColor.gray.withOpacity(0.1) : Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: isDark ? [] : [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: const ReceiverTabSection(),
                    ),
                  ),

                  const SizedBox(height: 25),
                  const ReceiverRecentSection(),
                  const SizedBox(height: 10),

                  /// --- FAQ SECTION ---
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Help & Guidelines",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColor.white : AppColor.black,
                          ),
                        ),
                        const SizedBox(height: 15),
                        FaqSection(faqs: faqList),
                      ],
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}