// import 'package:flutter/material.dart';
// import '../../../auth/data/model/profile_option_model.dart';
// import '../widgets/logout_button.dart';
// import '../widgets/profile_header.dart';
// import '../widgets/profile_options.dart';
//
// class GenericProfileWidget extends StatelessWidget {
//   final List<ProfileOptionItem> options;
//   final VoidCallback onSignOut;
//
//   const GenericProfileWidget({
//     super.key,
//     required this.options,
//     required this.onSignOut,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         ProfileHeader(),
//         const SizedBox(height: 20),
//         ProfileOptions(options: options),
//         const SizedBox(height: 30),
//         LogoutButton(onSignOut: onSignOut),
//       ],
//     );
//   }
// }


//
// import 'package:flutter/material.dart';
// import '../../../auth/data/model/profile_option_model.dart';
// import '../widgets/logout_button.dart';
// import '../widgets/profile_header.dart';
// import '../widgets/profile_options.dart';
//
// class GenericProfileWidget extends StatelessWidget {
//   final List<ProfileOptionItem> options;
//   final VoidCallback onSignOut;
//
//   // ✅ নতুন প্যারামিটার যোগ করা হয়েছে
//   final String userName;
//   final String userEmail;
//
//   const GenericProfileWidget({
//     super.key,
//     required this.options,
//     required this.onSignOut,
//     this.userName = "User", // ডিফল্ট ভ্যালু
//     this.userEmail = "",
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         // ✅ ProfileHeader-এ ডাটা পাস করা হচ্ছে
//         ProfileHeader(
//           name: userName,
//           email: userEmail,
//         ),
//         const SizedBox(height: 20),
//         ProfileOptions(options: options),
//         const SizedBox(height: 30),
//         LogoutButton(onSignOut: onSignOut),
//       ],
//     );
//   }
// }


import 'package:flutter/material.dart';
import '../../../auth/data/model/profile_option_model.dart';
import '../widgets/logout_button.dart';
import '../widgets/profile_header.dart';
import '../widgets/profile_options.dart';

class GenericProfileWidget extends StatelessWidget {
  final List<ProfileOptionItem> options;
  final VoidCallback onSignOut;

  const GenericProfileWidget({
    super.key,
    required this.options,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ✅ ProfileHeader এখন নিজেই Consumer দিয়ে ডাটা ম্যানেজ করবে
        const ProfileHeader(),

        const SizedBox(height: 20),

        // প্রোফাইল অপশনস (যেমন: Settings, Help ইত্যাদি)
        ProfileOptions(options: options),

        const SizedBox(height: 30),

        // লগআউট বাটন
        LogoutButton(onSignOut: onSignOut),
      ],
    );
  }
}