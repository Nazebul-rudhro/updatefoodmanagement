// import 'package:flutter/material.dart';
// import 'package:waste_food_management/core/constants/app_colors.dart';
//
// class GetInformationForm extends StatelessWidget {
//   // 🔹 Field Labels
//   final String consumerNameLabel;
//   final String contactNameLabel;
//   final String phoneNumberLabel;
//   final String emailLabel;
//   final String addressLabel;
//   final String postCodeLabel;
//   final String cityLabel;
//
//   // 🔹 Controllers
//   final TextEditingController consumerNameController;
//   final TextEditingController contactNameController;
//   final TextEditingController phoneNumberController;
//   final TextEditingController emailController;
//   final TextEditingController addressController;
//   final TextEditingController postCodeController;
//   final TextEditingController cityController;
//
//   // 🔹 Keyboard Types
//   final TextInputType consumerKeyboard;
//   final TextInputType contactKeyboard;
//   final TextInputType phoneKeyboard;
//   final TextInputType emailKeyboard;
//   final TextInputType addressKeyboard;
//   final TextInputType postCodeKeyboard;
//   final TextInputType cityKeyboard;
//
//   // 🔹 Callbacks
//   final VoidCallback onSubmit;
//   final VoidCallback onPinLocation;
//
//   // 🔹 Validators
//   final String? Function(String?)? consumerValidator;
//   final String? Function(String?)? contactValidator;
//   final String? Function(String?)? phoneValidator;
//   final String? Function(String?)? emailValidator;
//   final String? Function(String?)? addressValidator;
//   final String? Function(String?)? postCodeValidator;
//   final String? Function(String?)? cityValidator;
//
//   const GetInformationForm({
//     super.key,
//     required this.consumerNameLabel,
//     required this.contactNameLabel,
//     required this.phoneNumberLabel,
//     required this.emailLabel,
//     required this.addressLabel,
//     required this.postCodeLabel,
//     required this.cityLabel,
//     required this.consumerNameController,
//     required this.contactNameController,
//     required this.phoneNumberController,
//     required this.emailController,
//     required this.addressController,
//     required this.postCodeController,
//     required this.cityController,
//     required this.consumerKeyboard,
//     required this.contactKeyboard,
//     required this.phoneKeyboard,
//     required this.emailKeyboard,
//     required this.addressKeyboard,
//     required this.postCodeKeyboard,
//     required this.cityKeyboard,
//     required this.onSubmit,
//     required this.onPinLocation,
//     required this.consumerValidator,
//     required this.contactValidator,
//     required this.phoneValidator,
//     required this.emailValidator,
//     required this.addressValidator,
//     required this.postCodeValidator,
//     required this.cityValidator,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         // 🔹 Consumer Name
//         TextFormField(
//           controller: consumerNameController,
//           keyboardType: consumerKeyboard,
//           validator: consumerValidator,
//           decoration: InputDecoration(labelText: consumerNameLabel),
//         ),
//         const SizedBox(height: 12),
//
//         // 🔹 Contact Person
//         TextFormField(
//           controller: contactNameController,
//           keyboardType: contactKeyboard,
//           validator: contactValidator,
//           decoration: InputDecoration(labelText: contactNameLabel),
//         ),
//         const SizedBox(height: 12),
//
//         // 🔹 Phone
//         TextFormField(
//           controller: phoneNumberController,
//           keyboardType: phoneKeyboard,
//           validator: phoneValidator,
//           decoration: InputDecoration(labelText: phoneNumberLabel),
//         ),
//         const SizedBox(height: 12),
//
//         // 🔹 Email (read-only)
//         TextFormField(
//           controller: emailController,
//           keyboardType: emailKeyboard,
//           validator: emailValidator,
//           readOnly: true,
//           decoration: InputDecoration(labelText: emailLabel),
//         ),
//         const SizedBox(height: 12),
//
//         // 🔹 Address
//         TextFormField(
//           controller: addressController,
//           keyboardType: addressKeyboard,
//           validator: addressValidator,
//           decoration: InputDecoration(labelText: addressLabel),
//         ),
//         const SizedBox(height: 12),
//
//         // 🔹 Post Code
//         TextFormField(
//           controller: postCodeController,
//           keyboardType: postCodeKeyboard,
//           validator: postCodeValidator,
//           decoration: InputDecoration(labelText: postCodeLabel),
//         ),
//         const SizedBox(height: 12),
//
//         // 🔹 City
//         TextFormField(
//           controller: cityController,
//           keyboardType: cityKeyboard,
//           validator: cityValidator,
//           decoration: InputDecoration(labelText: cityLabel),
//         ),
//         const SizedBox(height: 12),
//
//         // 🔹 Pin Location Button
//         // TextButton(
//         //   onPressed: onPinLocation,
//         //   child: const Text(
//         //     "Pin Location by map",
//         //     style: TextStyle(color: Colors.blueAccent),
//         //   ),
//         // ),
//         // const SizedBox(height: 20),
//
//         // 🔹 Submit Button
//         SizedBox(
//           width: double.infinity,
//           height: 48,
//           child: ElevatedButton(
//             onPressed: onSubmit,
//             style: ElevatedButton.styleFrom(
//               backgroundColor: AppColor.green,
//               foregroundColor: AppColor.white,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),
//             ),
//             child: const Text("Submit", style: TextStyle(fontSize: 16)),
//           ),
//         ),
//       ],
//     );
//   }
// }





//
// import 'package:flutter/material.dart';
//
// import '../../../../core/constants/app_colors.dart';
// class GetInformationForm extends StatelessWidget {
//   final String consumerNameLabel;
//   final Map<String, TextEditingController> controllers;
//   final VoidCallback onSubmit;
//
//   const GetInformationForm({super.key, required this.consumerNameLabel, required this.controllers, required this.onSubmit});
//
//   Widget _input(String label, TextEditingController ctrl, {bool req = true, TextInputType type = TextInputType.text, bool readOnly = false}) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 12),
//       child: TextFormField(
//         controller: ctrl,
//         keyboardType: type,
//         readOnly: readOnly,
//         validator: req ? (v) => (v == null || v.isEmpty) ? 'Required' : null : null,
//         decoration: InputDecoration(labelText: label, border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         _input(consumerNameLabel, controllers['name']!),
//         _input("Contact Person", controllers['contact']!),
//         _input("Phone Number", controllers['phone']!, type: TextInputType.phone),
//         _input("Email Address", controllers['email']!, readOnly: true),
//         _input("Full Address", controllers['address']!),
//         Row(children: [
//           Expanded(child: _input("Post Code", controllers['postCode']!, type: TextInputType.number)),
//           const SizedBox(width: 10),
//           Expanded(child: _input("City", controllers['city']!)),
//         ]),
//         const SizedBox(height: 20),
//         SizedBox(width: double.infinity, height: 45, child: ElevatedButton(onPressed: onSubmit, style: ElevatedButton.styleFrom(backgroundColor: AppColor.green), child: const Text("Save Profile", style: TextStyle(color: Colors.white)))),
//       ],
//     );
//   }
// }



//
//
// import 'package:flutter/material.dart';
// //
// import '../../../../core/constants/app_colors.dart';
//
// class GetInformationForm extends StatelessWidget {
//   final String consumerNameLabel;
//   final Map<String, TextEditingController> controllers;
//   final VoidCallback onSubmit;
//
//   const GetInformationForm({super.key, required this.consumerNameLabel, required this.controllers, required this.onSubmit});
//
//   Widget _input(String label, TextEditingController ctrl, {bool req = true, TextInputType type = TextInputType.text, bool readOnly = false}) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 16),
//       child: TextFormField(
//         controller: ctrl,
//         keyboardType: type,
//         readOnly: readOnly,
//         style: const TextStyle(fontSize: 14),
//         validator: req ? (v) => (v == null || v.isEmpty) ? 'Required' : null : null,
//         decoration: InputDecoration(
//           labelText: label,
//           filled: true,
//           fillColor: Colors.grey[50],
//           labelStyle: const TextStyle(fontSize: 13, color: Colors.grey),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//           border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey[300]!)),
//           enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey[200]!)),
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         _input(consumerNameLabel, controllers['name']!),
//         _input("Contact Person", controllers['contact']!),
//         _input("Phone Number", controllers['phone']!, type: TextInputType.phone),
//         _input("Email Address", controllers['email']!, readOnly: true),
//         _input("Full Address", controllers['address']!),
//         Row(
//           crossAxisAlignment: CrossAxisAlignment.start, // এরর মেসেজ আসলে যাতে এলাইনমেন্ট ঠিক থাকে
//           children: [
//             Expanded(child: _input("Post Code", controllers['postCode']!, type: TextInputType.number)),
//             const SizedBox(width: 12),
//             Expanded(child: _input("City", controllers['city']!)),
//           ],
//         ),
//         const SizedBox(height: 10),
//         SizedBox(
//             width: double.infinity,
//             height: 50,
//             child: ElevatedButton(
//                 onPressed: onSubmit,
//                 style: ElevatedButton.styleFrom(
//                     backgroundColor: AppColor.green,
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                     elevation: 0
//                 ),
//                 child: const Text("Complete Registration", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16))
//             )
//         ),
//         const SizedBox(height: 30), // নিচের দিকে একটু গ্যাপ যাতে স্ক্রল করা যায়
//       ],
//     );
//   }
// }


//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart'; // ইনপুট লিমিট করার জন্য প্রয়োজনীয়
// import '../../../../core/constants/app_colors.dart';
//
// class GetInformationForm extends StatelessWidget {
//   final String consumerNameLabel;
//   final Map<String, TextEditingController> controllers;
//   final VoidCallback onSubmit;
//
//   const GetInformationForm({
//     super.key,
//     required this.consumerNameLabel,
//     required this.controllers,
//     required this.onSubmit
//   });
//
//   // 🔹 কাস্টম ইনপুট উইজেট উইথ ভ্যালিডেশন
//   Widget _input(
//       String label,
//       TextEditingController ctrl, {
//         bool req = true,
//         TextInputType type = TextInputType.text,
//         bool readOnly = false,
//         int? maxLength,
//         String? Function(String?)? customValidator,
//         List<TextInputFormatter>? formatters,
//       }) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 16),
//       child: TextFormField(
//         controller: ctrl,
//         keyboardType: type,
//         readOnly: readOnly,
//         maxLength: maxLength,
//         inputFormatters: formatters,
//         style: const TextStyle(fontSize: 14),
//         // বিল্ট-ইন ম্যাক্স-লেংথ কাউন্টার নিচে শো না করার জন্য
//         buildCounter: (context, {required currentLength, required isFocused, maxLength}) => null,
//         validator: (value) {
//           if (req && (value == null || value.trim().isEmpty)) {
//             return 'This field is required';
//           }
//           if (customValidator != null) {
//             return customValidator(value);
//           }
//           return null;
//         },
//         decoration: InputDecoration(
//           labelText: label,
//           filled: true,
//           fillColor: Colors.grey[50],
//           labelStyle: const TextStyle(fontSize: 13, color: Colors.grey),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//           border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(10),
//               borderSide: BorderSide(color: Colors.grey[300]!)
//           ),
//           enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(10),
//               borderSide: BorderSide(color: Colors.grey[200]!)
//           ),
//           errorBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(10),
//               borderSide: const BorderSide(color: Colors.redAccent)
//           ),
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         // ১. অর্গানাইজেশন/ফুল নেম (সর্বোচ্চ ৩০ অক্ষর)
//         _input(
//           consumerNameLabel,
//           controllers['name']!,
//           maxLength: 30,
//         ),
//
//         // ২. কন্টাক্ট পারসন (সর্বোচ্চ ৩০ অক্ষর)
//         _input(
//           "Contact Person",
//           controllers['contact']!,
//           maxLength: 30,
//         ),
//
//         // ৩. ফোন নম্বর ভ্যালিডেশন (১১ ডিজিট এবং নির্দিষ্ট কোড)
//         _input(
//           "Phone Number",
//           controllers['phone']!,
//           type: TextInputType.phone,
//           maxLength: 11,
//           formatters: [FilteringTextInputFormatter.digitsOnly],
//           customValidator: (value) {
//             if (value!.length != 11) return 'Must be exactly 11 digits';
//             // নির্দিষ্ট অপারেটর কোড চেক (013, 014, 015, 016, 017, 018, 019)
//             Pattern pattern = r'^(013|014|015|016|017|018|019)';
//             RegExp regex = RegExp(pattern.toString());
//             if (!regex.hasMatch(value)) return 'Invalid operator code';
//             return null;
//           },
//         ),
//
//         // ৪. ইমেইল (রিড অনলি)
//         _input("Email Address", controllers['email']!, readOnly: true),
//
//         // ৫. ফুল এড্রেস (সর্বোচ্চ ৪০০ অক্ষর)
//         _input(
//           "Full Address",
//           controllers['address']!,
//           maxLength: 400,
//         ),
//
//         Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // ৬. পোস্ট কোড (ঠিক ৪ ডিজিট)
//             Expanded(
//               child: _input(
//                 "Post Code",
//                 controllers['postCode']!,
//                 type: TextInputType.number,
//                 maxLength: 4,
//                 formatters: [FilteringTextInputFormatter.digitsOnly],
//                 customValidator: (value) {
//                   if (value!.length != 4) return 'Exactly 4 digits';
//                   return null;
//                 },
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(child: _input("City", controllers['city']!)),
//           ],
//         ),
//
//         const SizedBox(height: 10),
//
//         // সাবমিট বাটন
//         SizedBox(
//             width: double.infinity,
//             height: 55,
//             child: ElevatedButton(
//                 onPressed: onSubmit,
//                 style: ElevatedButton.styleFrom(
//                     backgroundColor: AppColor.green,
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                     elevation: 0
//                 ),
//                 child: const Text(
//                     "Complete Registration",
//                     style: TextStyle(
//                         color: Colors.white,
//                         fontWeight: FontWeight.bold,
//                         fontSize: 16
//                     )
//                 )
//             )
//         ),
//         const SizedBox(height: 30),
//       ],
//     );
//   }
// }



import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';

class GetInformationForm extends StatelessWidget {
  final String consumerNameLabel;
  final Map<String, TextEditingController> controllers;
  final VoidCallback onSubmit;

  const GetInformationForm({
    super.key,
    required this.consumerNameLabel,
    required this.controllers,
    required this.onSubmit
  });

  // 🔹 প্রফেশনাল কাস্টম ইনপুট উইজেট
  Widget _input(
      String label,
      TextEditingController ctrl, {
        bool req = true,
        TextInputType type = TextInputType.text,
        bool readOnly = false,
        int? maxLength,
        String? Function(String?)? customValidator,
        List<TextInputFormatter>? formatters,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: ctrl,
        keyboardType: type,
        readOnly: readOnly,
        maxLength: maxLength,
        inputFormatters: formatters,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        // ম্যাক্স-লেংথ কাউন্টারটি হাইড রাখা হয়েছে ক্লিন ডিজাইনের জন্য
        buildCounter: (context, {required currentLength, required isFocused, maxLength}) => null,
        validator: (value) {
          if (req && (value == null || value.trim().isEmpty)) {
            return 'This field is required';
          }
          if (customValidator != null) {
            return customValidator(value);
          }
          return null;
        },
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.grey[50],
          labelStyle: const TextStyle(fontSize: 13, color: Colors.grey),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          // বর্ডার ডিজাইন
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey[300]!)
          ),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey[200]!)
          ),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColor.green, width: 1.5)
          ),
          errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.redAccent)
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ১. অর্গানাইজেশন বা ফুল নেম (সর্বোচ্চ ৩০ অক্ষর)
        _input(
          consumerNameLabel,
          controllers['name']!,
          maxLength: 30,
        ),

        // ২. কন্টাক্ট পারসন (সর্বোচ্চ ৩০ অক্ষর)
        _input(
          "Contact Person",
          controllers['contact']!,
          maxLength: 30,
        ),

        // ৩. ফোন নম্বর (ঠিক ১১ ডিজিট এবং কোড ভ্যালিডেশন)
        _input(
          "Phone Number",
          controllers['phone']!,
          type: TextInputType.phone,
          maxLength: 11,
          formatters: [FilteringTextInputFormatter.digitsOnly],
          customValidator: (value) {
            if (value!.length != 11) return 'Must be exactly 11 digits';
            Pattern pattern = r'^(013|014|015|016|017|018|019)';
            RegExp regex = RegExp(pattern.toString());
            if (!regex.hasMatch(value)) return 'Invalid operator (use 013-019)';
            return null;
          },
        ),

        // ৪. ইমেইল (লগইন থেকে আসা, তাই রিড-অনলি)
        _input("Email Address", controllers['email']!, readOnly: true),

        // ৫. ফুল এড্রেস (সর্বোচ্চ ৪০০ অক্ষর)
        _input(
          "Full Address",
          controllers['address']!,
          maxLength: 50,
        ),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ৬. পোস্ট কোড (ঠিক ৪ ডিজিট হতে হবে)
            Expanded(
              child: _input(
                "Post Code",
                controllers['postCode']!,
                type: TextInputType.number,
                maxLength: 4,
                formatters: [FilteringTextInputFormatter.digitsOnly],
                customValidator: (value) {
                  if (value!.length != 4) return 'Must be 4 digits';
                  return null;
                },
              ),
            ),
            const SizedBox(width: 12),
            // ৭. সিটি (সর্বোচ্চ ২০ অক্ষর)
            Expanded(
              child: _input(
                "City",
                controllers['city']!,
                maxLength: 20,
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        // ৮. সাবমিট বাটন
        SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
                onPressed: onSubmit,
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.green,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                    shadowColor: AppColor.green.withOpacity(0.3)
                ),
                child: const Text(
                    "Complete Registration",
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        letterSpacing: 0.5
                    )
                )
            )
        ),
        const SizedBox(height: 30),
      ],
    );
  }
}