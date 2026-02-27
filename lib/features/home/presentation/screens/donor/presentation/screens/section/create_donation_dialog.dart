// import 'dart:io';
// import 'package:intl/intl.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:provider/provider.dart';
// import 'package:waste_food_management/core/constants/app_colors.dart';
// import 'package:waste_food_management/features/auth/provider/generic_auth_provider.dart';
// import '../../../../../../../../services/notification_service.dart'; // পাথ ঠিক করে নিন
// import '../../provider/donor_provider.dart';
//
// class CreateDonationDialog extends StatefulWidget {
//   const CreateDonationDialog({super.key});
//
//   @override
//   State<CreateDonationDialog> createState() => _CreateDonationDialogState();
// }
//
// class _CreateDonationDialogState extends State<CreateDonationDialog> {
//   final _formKey = GlobalKey<FormState>();
//
//   final foodCtrl = TextEditingController();
//   final qtyCtrl = TextEditingController();
//   final personCountCtrl = TextEditingController();
//   final pickupTimeCtrl = TextEditingController();
//   final addressCtrl = TextEditingController();
//   final descCtrl = TextEditingController();
//
//   DateTime? selectedExpiryDateTime;
//   String? selectedFoodType;
//   String? selectedCondition;
//   String? selectedIsPartial;
//
//   final List<String> foodTypes = ["Vegetarian", "Non-Vegetarian"];
//   final List<String> conditions = ["Freshly Cooked", "Leftover Food"];
//   final List<String> partialOptions = ["Yes", "No"];
//
//   void _submit() async {
//     final donorProvider = context.read<DonorProvider>();
//     final authProvider = context.read<GenericAuthProvider>();
//
//     if (!_formKey.currentState!.validate()) return;
//
//     if (selectedFoodType == null || selectedCondition == null || selectedIsPartial == null) {
//       _showError("Please select all options");
//       return;
//     }
//
//     if (selectedExpiryDateTime == null) {
//       _showError("Please select pickup time");
//       return;
//     }
//
//     if (donorProvider.selectedImages.isEmpty) {
//       _showError("Please upload food images");
//       return;
//     }
//
//     try {
//       final String donorId = authProvider.user?.uid ?? "";
//       final String contactPerson = authProvider.userData?['contactPerson'] ?? "Unknown User";
//       final String donorPhone = authProvider.userData?['phone'] ?? "";
//       final String donorEmail = authProvider.user?.email ?? "";
//       bool isPartialBool = selectedIsPartial == "Yes";
//
//       // ১. পোস্ট সাবমিট করে আইডি রিসিভ করা
//       await donorProvider.submitPost(
//         donorId: donorId,
//         contactPerson: contactPerson,
//         donorPhone: donorPhone,
//         donorEmail: donorEmail,
//         foodName: foodCtrl.text.trim(),
//         foodType: selectedFoodType!,
//         foodCondition: selectedCondition!,
//         isPartial: isPartialBool,
//         estimatePersons: personCountCtrl.text.trim(),
//         quantity: qtyCtrl.text.trim(),
//         pickupTime: pickupTimeCtrl.text.trim(),
//         pickupAddress: addressCtrl.text.trim(),
//         description: descCtrl.text.trim(),
//         expiryDate: selectedExpiryDateTime!,
//       );
//
//       // ২. যদি পোস্ট সফল হয় (আইডি পাওয়া যায়), তবে নোটিফিকেশন পাঠানো
//       if (newPostId != null) {
//         await NotificationService.sendGlobalDonationNotification(
//           foodName: foodCtrl.text.trim(),
//           address: addressCtrl.text.trim(),
//           postId: newPostId,
//         );
//       }
//
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
//             content: Text("Donation posted and Notification sent!"),
//             backgroundColor: AppColor.green));
//         Navigator.pop(context);
//       }
//     } catch (e) {
//       debugPrint("Submit Error: $e");
//       _showError("Something went wrong. Try again.");
//     }
//   }
//
//   void _showError(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(message), backgroundColor: Colors.red));
//   }
//
//   // --- UI Helpers (Date Picker, Build Methods) ---
//   Future<void> _selectDateTime(BuildContext context) async {
//     final now = DateTime.now();
//     final DateTime? pickedDate = await showDatePicker(
//       context: context, initialDate: now, firstDate: now, lastDate: now.add(const Duration(days: 2)),
//     );
//     if (pickedDate != null) {
//       final TimeOfDay? pickedTime = await showTimePicker(context: context, initialTime: TimeOfDay.now());
//       if (pickedTime != null) {
//         setState(() {
//           selectedExpiryDateTime = DateTime(pickedDate.year, pickedDate.month, pickedDate.day, pickedTime.hour, pickedTime.minute);
//           pickupTimeCtrl.text = DateFormat('MMM d, h:mm a').format(selectedExpiryDateTime!);
//         });
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final donorProvider = context.watch<DonorProvider>();
//     final bool isDark = Theme.of(context).brightness == Brightness.dark;
//
//     return Dialog(
//       insetPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
//       backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Form(
//           key: _formKey,
//           child: SingleChildScrollView(
//             physics: const BouncingScrollPhysics(),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Container(height: 4, width: 40, decoration: BoxDecoration(color: isDark ? Colors.white24 : Colors.grey[300], borderRadius: BorderRadius.circular(10))),
//                 const SizedBox(height: 15),
//                 const Text("Create Donation", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColor.green)),
//                 const SizedBox(height: 20),
//                 _buildField("Food Name", foodCtrl, icon: Icons.fastfood_outlined, isDark: isDark, validator: (v) => _v(v, "Food name", min: 3, max: 40)),
//                 Row(
//                   children: [
//                     Expanded(child: _buildDropdown("Food Type", foodTypes, selectedFoodType, (v) => setState(() => selectedFoodType = v), isDark)),
//                     const SizedBox(width: 10),
//                     Expanded(child: _buildDropdown("Condition", conditions, selectedCondition, (v) => setState(() => selectedCondition = v), isDark)),
//                   ],
//                 ),
//                 _buildDropdown("Allow Partial Donation?", partialOptions, selectedIsPartial, (v) => setState(() => selectedIsPartial = v), isDark),
//                 Row(
//                   children: [
//                     Expanded(child: _buildField("Est. Persons", personCountCtrl, icon: Icons.people_outline, isDark: isDark, keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly], validator: (v) => _v(v, "Count", max: 4))),
//                     const SizedBox(width: 10),
//                     Expanded(child: _buildField("Quantity (Kg/Pkt)", qtyCtrl, icon: Icons.scale_outlined, isDark: isDark, keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly], validator: (v) => _v(v, "Quantity", min: 1, max: 5))),
//                   ],
//                 ),
//                 _buildLabel("Pickup Date & Time", isDark: isDark),
//                 TextFormField(
//                   controller: pickupTimeCtrl, readOnly: true, onTap: () => _selectDateTime(context),
//                   style: TextStyle(fontSize: 14, color: isDark ? Colors.white : Colors.black),
//                   decoration: _inputStyle("Select time", isDark).copyWith(prefixIcon: const Icon(Icons.event_available, color: AppColor.green, size: 20)),
//                   validator: (v) => (v == null || v.isEmpty) ? "Required" : null,
//                 ),
//                 _buildField("Pickup Address", addressCtrl, icon: Icons.location_on_outlined, isDark: isDark, validator: (v) => _v(v, "Address", min: 10, max: 100)),
//                 _buildField("Special Note", descCtrl, maxLines: 2, isDark: isDark, icon: Icons.note_add_outlined, maxLength: 50, isRequired: false),
//                 const SizedBox(height: 20),
//                 _buildImageSection(donorProvider, isDark),
//                 const SizedBox(height: 25),
//                 SizedBox(
//                   width: double.infinity, height: 50,
//                   child: ElevatedButton(
//                     onPressed: donorProvider.isLoading ? null : _submit,
//                     style: ElevatedButton.styleFrom(backgroundColor: AppColor.green, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
//                     child: donorProvider.isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("Post Donation", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   String? _v(String? value, String field, {int min = 1, int max = 100}) {
//     if (value == null || value.trim().isEmpty) return "$field required";
//     if (value.length < min) return "Min $min chars";
//     if (value.length > max) return "Max $max chars";
//     return null;
//   }
//
//   Widget _buildLabel(String label, {bool isRequired = true, required bool isDark}) {
//     return Padding(padding: const EdgeInsets.only(top: 12, bottom: 5), child: Row(children: [Text(label, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: isDark ? Colors.white70 : Colors.black87)), if (isRequired) const Text(" *", style: TextStyle(color: Colors.red))]));
//   }
//
//   Widget _buildField(String label, TextEditingController ctrl, {int maxLines = 1, IconData? icon, TextInputType? keyboardType, int? maxLength, String? Function(String?)? validator, bool isRequired = true, List<TextInputFormatter>? inputFormatters, required bool isDark}) {
//     return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_buildLabel(label, isRequired: isRequired, isDark: isDark), TextFormField(controller: ctrl, maxLines: maxLines, maxLength: maxLength, keyboardType: keyboardType, inputFormatters: inputFormatters, style: TextStyle(fontSize: 14, color: isDark ? Colors.white : Colors.black), decoration: _inputStyle("Enter $label", isDark).copyWith(prefixIcon: icon != null ? Icon(icon, color: AppColor.green, size: 18) : null, counterText: ""), validator: isRequired ? (validator ?? (v) => v!.isEmpty ? "Required" : null) : null)]);
//   }
//
//   Widget _buildDropdown(String label, List<String> items, String? value, Function(String?) onChanged, bool isDark) {
//     return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_buildLabel(label, isDark: isDark), DropdownButtonFormField<String>(value: value, isExpanded: true, dropdownColor: isDark ? const Color(0xFF2C2C2C) : Colors.white, style: TextStyle(fontSize: 14, color: isDark ? Colors.white : Colors.black), decoration: _inputStyle("Select", isDark), items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: onChanged, validator: (v) => v == null ? "Required" : null)]);
//   }
//
//   InputDecoration _inputStyle(String hint, bool isDark) => InputDecoration(hintText: hint, hintStyle: TextStyle(fontSize: 13, color: isDark ? Colors.white38 : Colors.grey), contentPadding: const EdgeInsets.all(12), filled: true, fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.grey[50], enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isDark ? Colors.white10 : Colors.grey[200]!)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColor.green, width: 1.5)), errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.redAccent)));
//
//   Widget _buildImageSection(DonorProvider provider, bool isDark) {
//     return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//       _buildLabel("Food Images", isDark: isDark),
//       if (provider.selectedImages.isNotEmpty) SizedBox(height: 80, child: ListView.builder(scrollDirection: Axis.horizontal, itemCount: provider.selectedImages.length, itemBuilder: (context, index) => Container(margin: const EdgeInsets.only(right: 8), width: 80, child: Stack(children: [ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.file(File(provider.selectedImages[index].path), width: 80, height: 80, fit: BoxFit.cover)), Positioned(right: 4, top: 4, child: InkWell(onTap: () => provider.removeImage(index), child: const CircleAvatar(radius: 10, backgroundColor: Colors.red, child: Icon(Icons.close, size: 12, color: Colors.white))))])))),
//       const SizedBox(height: 10),
//       InkWell(onTap: provider.pickImages, child: Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(border: Border.all(color: AppColor.green.withOpacity(0.3)), borderRadius: BorderRadius.circular(12), color: isDark ? AppColor.green.withOpacity(0.1) : AppColor.green.withOpacity(0.05)), child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.add_a_photo_outlined, color: AppColor.green, size: 20), SizedBox(width: 8), Text("Add Photos", style: TextStyle(color: AppColor.green, fontWeight: FontWeight.bold))]))),
//     ]);
//   }
//
//   @override
//   void dispose() { foodCtrl.dispose(); qtyCtrl.dispose(); personCountCtrl.dispose(); pickupTimeCtrl.dispose(); addressCtrl.dispose(); descCtrl.dispose(); super.dispose(); }
// }



import 'dart:io';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:waste_food_management/core/constants/app_colors.dart';
import 'package:waste_food_management/features/auth/provider/generic_auth_provider.dart';
import '../../../../../../../../services/notification_service.dart';
import '../../provider/donor_provider.dart';

class CreateDonationDialog extends StatefulWidget {
  const CreateDonationDialog({super.key});

  @override
  State<CreateDonationDialog> createState() => _CreateDonationDialogState();
}

class _CreateDonationDialogState extends State<CreateDonationDialog> {
  final _formKey = GlobalKey<FormState>();

  final foodCtrl = TextEditingController();
  final qtyCtrl = TextEditingController();
  final personCountCtrl = TextEditingController();
  final pickupTimeCtrl = TextEditingController();
  final addressCtrl = TextEditingController();
  final descCtrl = TextEditingController();

  DateTime? selectedExpiryDateTime;
  String? selectedFoodType;
  String? selectedCondition;
  String? selectedIsPartial;

  final List<String> foodTypes = ["Vegetarian", "Non-Vegetarian"];
  final List<String> conditions = ["Freshly Cooked", "Leftover Food"];
  final List<String> partialOptions = ["Yes", "No"];

  // --- Fixed Submit Method ---
  void _submit() async {
    final donorProvider = context.read<DonorProvider>();
    final authProvider = context.read<GenericAuthProvider>();

    if (!_formKey.currentState!.validate()) return;

    if (selectedFoodType == null || selectedCondition == null || selectedIsPartial == null) {
      _showError("Please select all options");
      return;
    }

    if (selectedExpiryDateTime == null) {
      _showError("Please select pickup time");
      return;
    }

    if (donorProvider.selectedImages.isEmpty) {
      _showError("Please upload food images");
      return;
    }

    try {
      final String donorId = authProvider.user?.uid ?? "";
      final String contactPerson = authProvider.userData?['contactPerson'] ?? "Unknown User";
      final String donorPhone = authProvider.userData?['phone'] ?? "";
      final String donorEmail = authProvider.user?.email ?? "";
      bool isPartialBool = selectedIsPartial == "Yes";

      // ১. আইডি রিসিভ করা (এটাই সমাধানের মূল লাইন)
      final String? newPostId = await donorProvider.submitPost(
        donorId: donorId,
        contactPerson: contactPerson,
        donorPhone: donorPhone,
        donorEmail: donorEmail,
        foodName: foodCtrl.text.trim(),
        foodType: selectedFoodType!,
        foodCondition: selectedCondition!,
        isPartial: isPartialBool,
        estimatePersons: personCountCtrl.text.trim(),
        quantity: qtyCtrl.text.trim(),
        pickupTime: pickupTimeCtrl.text.trim(),
        pickupAddress: addressCtrl.text.trim(),
        description: descCtrl.text.trim(),
        expiryDate: selectedExpiryDateTime!,
      );

      // ২. যদি পোস্ট সফল হয় (আইডি নাল না হয়), তবেই নোটিফিকেশন যাবে
      if (newPostId != null) {
        await NotificationService.sendGlobalDonationNotification(
          foodName: foodCtrl.text.trim(),
          address: addressCtrl.text.trim(),
          postId: newPostId,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text("Donation posted successfully!"),
              backgroundColor: AppColor.green));
          Navigator.pop(context);
        }
      } else {
        _showError("Failed to create post. Please try again.");
      }
    } catch (e) {
      debugPrint("Submit Error: $e");
      _showError("Something went wrong. Try again.");
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red));
  }

  Future<void> _selectDateTime(BuildContext context) async {
    final now = DateTime.now();
    final DateTime? pickedDate = await showDatePicker(
      context: context, initialDate: now, firstDate: now, lastDate: now.add(const Duration(days: 2)),
    );
    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(context: context, initialTime: TimeOfDay.now());
      if (pickedTime != null) {
        setState(() {
          selectedExpiryDateTime = DateTime(pickedDate.year, pickedDate.month, pickedDate.day, pickedTime.hour, pickedTime.minute);
          pickupTimeCtrl.text = DateFormat('MMM d, h:mm a').format(selectedExpiryDateTime!);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final donorProvider = context.watch<DonorProvider>();
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
      backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(height: 4, width: 40, decoration: BoxDecoration(color: isDark ? Colors.white24 : Colors.grey[300], borderRadius: BorderRadius.circular(10))),
                const SizedBox(height: 15),
                const Text("Create Donation", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColor.green)),
                const SizedBox(height: 20),
                _buildField("Food Name", foodCtrl, icon: Icons.fastfood_outlined, isDark: isDark, validator: (v) => _v(v, "Food name", min: 3, max: 40)),
                Row(
                  children: [
                    Expanded(child: _buildDropdown("Food Type", foodTypes, selectedFoodType, (v) => setState(() => selectedFoodType = v), isDark)),
                    const SizedBox(width: 10),
                    Expanded(child: _buildDropdown("Condition", conditions, selectedCondition, (v) => setState(() => selectedCondition = v), isDark)),
                  ],
                ),
                _buildDropdown("Allow Partial Donation?", partialOptions, selectedIsPartial, (v) => setState(() => selectedIsPartial = v), isDark),
                Row(
                  children: [
                    Expanded(child: _buildField("Est. Persons", personCountCtrl, icon: Icons.people_outline, isDark: isDark, keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly], validator: (v) => _v(v, "Count", max: 4))),
                    const SizedBox(width: 10),
                    Expanded(child: _buildField("Quantity (Kg/Pkt)", qtyCtrl, icon: Icons.scale_outlined, isDark: isDark, keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly], validator: (v) => _v(v, "Quantity", min: 1, max: 5))),
                  ],
                ),
                _buildLabel("Pickup Date & Time", isDark: isDark),
                TextFormField(
                  controller: pickupTimeCtrl, readOnly: true, onTap: () => _selectDateTime(context),
                  style: TextStyle(fontSize: 14, color: isDark ? Colors.white : Colors.black),
                  decoration: _inputStyle("Select time", isDark).copyWith(prefixIcon: const Icon(Icons.event_available, color: AppColor.green, size: 20)),
                  validator: (v) => (v == null || v.isEmpty) ? "Required" : null,
                ),
                _buildField("Pickup Address", addressCtrl, icon: Icons.location_on_outlined, isDark: isDark, validator: (v) => _v(v, "Address", min: 10, max: 100)),
                _buildField("Special Note", descCtrl, maxLines: 2, isDark: isDark, icon: Icons.note_add_outlined, maxLength: 50, isRequired: false),
                const SizedBox(height: 20),
                _buildImageSection(donorProvider, isDark),
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity, height: 50,
                  child: ElevatedButton(
                    onPressed: donorProvider.isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(backgroundColor: AppColor.green, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    child: donorProvider.isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("Post Donation", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- UI Helpers ---
  String? _v(String? value, String field, {int min = 1, int max = 100}) {
    if (value == null || value.trim().isEmpty) return "$field required";
    if (value.length < min) return "Min $min chars";
    if (value.length > max) return "Max $max chars";
    return null;
  }

  Widget _buildLabel(String label, {bool isRequired = true, required bool isDark}) {
    return Padding(padding: const EdgeInsets.only(top: 12, bottom: 5), child: Row(children: [Text(label, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: isDark ? Colors.white70 : Colors.black87)), if (isRequired) const Text(" *", style: TextStyle(color: Colors.red))]));
  }

  Widget _buildField(String label, TextEditingController ctrl, {int maxLines = 1, IconData? icon, TextInputType? keyboardType, int? maxLength, String? Function(String?)? validator, bool isRequired = true, List<TextInputFormatter>? inputFormatters, required bool isDark}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_buildLabel(label, isRequired: isRequired, isDark: isDark), TextFormField(controller: ctrl, maxLines: maxLines, maxLength: maxLength, keyboardType: keyboardType, inputFormatters: inputFormatters, style: TextStyle(fontSize: 14, color: isDark ? Colors.white : Colors.black), decoration: _inputStyle("Enter $label", isDark).copyWith(prefixIcon: icon != null ? Icon(icon, color: AppColor.green, size: 18) : null, counterText: ""), validator: isRequired ? (validator ?? (v) => v!.isEmpty ? "Required" : null) : null)]);
  }

  Widget _buildDropdown(String label, List<String> items, String? value, Function(String?) onChanged, bool isDark) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_buildLabel(label, isDark: isDark), DropdownButtonFormField<String>(value: value, isExpanded: true, dropdownColor: isDark ? const Color(0xFF2C2C2C) : Colors.white, style: TextStyle(fontSize: 14, color: isDark ? Colors.white : Colors.black), decoration: _inputStyle("Select", isDark), items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: onChanged, validator: (v) => v == null ? "Required" : null)]);
  }

  InputDecoration _inputStyle(String hint, bool isDark) => InputDecoration(hintText: hint, hintStyle: TextStyle(fontSize: 13, color: isDark ? Colors.white38 : Colors.grey), contentPadding: const EdgeInsets.all(12), filled: true, fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.grey[50], enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isDark ? Colors.white10 : Colors.grey[200]!)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColor.green, width: 1.5)), errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.redAccent)));

  Widget _buildImageSection(DonorProvider provider, bool isDark) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _buildLabel("Food Images", isDark: isDark),
      if (provider.selectedImages.isNotEmpty) SizedBox(height: 80, child: ListView.builder(scrollDirection: Axis.horizontal, itemCount: provider.selectedImages.length, itemBuilder: (context, index) => Container(margin: const EdgeInsets.only(right: 8), width: 80, child: Stack(children: [ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.file(File(provider.selectedImages[index].path), width: 80, height: 80, fit: BoxFit.cover)), Positioned(right: 4, top: 4, child: InkWell(onTap: () => provider.removeImage(index), child: const CircleAvatar(radius: 10, backgroundColor: Colors.red, child: Icon(Icons.close, size: 12, color: Colors.white))))])))),
      const SizedBox(height: 10),
      InkWell(onTap: provider.pickImages, child: Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(border: Border.all(color: AppColor.green.withOpacity(0.3)), borderRadius: BorderRadius.circular(12), color: isDark ? AppColor.green.withOpacity(0.1) : AppColor.green.withOpacity(0.05)), child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.add_a_photo_outlined, color: AppColor.green, size: 20), SizedBox(width: 8), Text("Add Photos", style: TextStyle(color: AppColor.green, fontWeight: FontWeight.bold))]))),
    ]);
  }

  @override
  void dispose() { foodCtrl.dispose(); qtyCtrl.dispose(); personCountCtrl.dispose(); pickupTimeCtrl.dispose(); addressCtrl.dispose(); descCtrl.dispose(); super.dispose(); }
}