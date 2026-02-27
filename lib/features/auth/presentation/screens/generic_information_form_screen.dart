// import 'package:flutter/material.dart';
//
// import '../../../home/presentation/sections/information_details_page.dart';
// import '../sections/dynamic_screen_wrapper.dart';
// class GenericInformationFormScreen extends StatefulWidget {
//   const GenericInformationFormScreen({super.key});
//   static String routeName = "/generic-information-form";
//
//   @override
//   State<GenericInformationFormScreen> createState() => _GenericInformationFormScreenState();
// }
//
// class _GenericInformationFormScreenState extends State<GenericInformationFormScreen> {
//     @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: DynamicScreenWrapper(
//         child: EasyInformationForm(),
//       ),
//     );
//   }
// }



import 'package:flutter/material.dart';
// আপনার প্রজেক্টের পাথ অনুযায়ী EasyInformationForm ইমপোর্ট করুন
import '../../../home/presentation/sections/information_details_page.dart';
import '../sections/dynamic_screen_wrapper.dart';

class GenericInformationFormScreen extends StatefulWidget {
  const GenericInformationFormScreen({super.key});

  // রাউট নেমটি নিশ্চিত করুন AppRoutes এর সাথে মিল আছে
  static const String routeName = "/generic-information-form";

  @override
  State<GenericInformationFormScreen> createState() => _GenericInformationFormScreenState();
}

class _GenericInformationFormScreenState extends State<GenericInformationFormScreen> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      // SafeArea ব্যবহার করা ভালো যাতে কন্টেন্ট স্ক্রিনের ভেতরে থাকে
      body: SafeArea(
        child: DynamicScreenWrapper(
          child: EasyInformationForm(),
        ),
        // child: Center(child: Text("data"),),
      ),
    );
  }
}