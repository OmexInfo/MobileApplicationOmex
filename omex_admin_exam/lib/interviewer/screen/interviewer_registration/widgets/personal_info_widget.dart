import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../core/common/utils.dart';
import '../../../controller/registration_controller.dart';
import 'registration_input_field.dart';
import 'section_card_widget.dart';

class PersonalInfoWidget extends StatefulWidget {
  const PersonalInfoWidget({super.key});

  @override
  State<PersonalInfoWidget> createState() => _PersonalInfoWidgetState();
}

class _PersonalInfoWidgetState extends State<PersonalInfoWidget> {
  final controller = Get.put(RegistrationController());

  @override
  Widget build(BuildContext context) {
    return SectionCardWidget(
      title: "Personal Information",
      icon: Icons.person,
      children: [
        RegistrationInputField(
          controller: controller.nameController,
          label: "Full Name",
          validator: _required,
          prefixIcon: Icons.person_outline,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r"[a-zA-Z\s]")),
          ],
          maxChar: 35,
        ),
        const SizedBox(height: spaceBWField * 2),
        RegistrationInputField(
          controller: controller.emailController,
          label: "Email Address",
          validator: _email,
          prefixIcon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          maxChar: 50,
        ),
        const SizedBox(height: spaceBWField * 2),
        RegistrationInputField(
          controller: controller.mobileController,
          label: "Mobile Number",
          keyboardType: TextInputType.phone,
          validator: _mobile,
          prefixIcon: Icons.phone_outlined,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
          maxChar: 10,
        ),
        const SizedBox(height: spaceBWField * 2),
        dropdown("Gender", controller.gender, [
          "Male",
          "Female",
        ], prefixIcon: Icons.person_3_outlined),
        const SizedBox(height: spaceBWField * 2),
        datePicker(controller),
        const SizedBox(height: spaceBWField * 2),
        RegistrationInputField(
          controller: controller.addressController,
          label: "Address",
          prefixIcon: Icons.location_on_outlined,
          maxLines: 3,
          maxChar: 250,
        ),
      ],
    );
  }

  Widget datePicker(RegistrationController controller) {
    return GestureDetector(
      onTap: () => controller.pickDate(Get.context!),
      child: AbsorbPointer(
        child: RegistrationInputField(
          prefixIcon: Icons.calendar_today,
          controller: controller.dobController,
          label: "Date of Birth",
        ),
      ),
    );
  }

  Widget dropdown(
    String label,
    RxString selected,
    List<String> items, {
    IconData? prefixIcon,
  }) {
    return DropdownButtonFormField<String>(
      value: selected.value.isEmpty ? null : selected.value,
      items:
          items
              .map(
                (e) => DropdownMenuItem(
                  value: e,
                  child: Text(e, style: const TextStyle(fontSize: 16)),
                ),
              )
              .toList(),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon:
            prefixIcon != null
                ? Icon(prefixIcon, color: Colors.grey[600])
                : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.red[600]!, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      onChanged: (val) => selected.value = val ?? '',
      validator:
          (val) => val == null || val.isEmpty ? 'Please select $label' : null,
      dropdownColor: Colors.white,
      style: const TextStyle(color: Colors.black87),
    );
  }

  String? _required(String? val) =>
      (val == null || val.isEmpty) ? 'This field is required' : null;

  String? _email(String? val) =>
      GetUtils.isEmail(val ?? '') ? null : 'Invalid email';

  String? _mobile(String? val) =>
      GetUtils.isNumericOnly(val ?? '') && (val?.length == 10)
          ? null
          : 'Invalid mobile';
}
