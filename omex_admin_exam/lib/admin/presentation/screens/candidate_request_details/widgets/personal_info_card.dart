import 'package:flutter/material.dart';
import 'common_info_widgets.dart';

class PersonalInfoCard extends StatelessWidget {
  final Map<String, dynamic> userData;

  const PersonalInfoCard({super.key, required this.userData});

  @override
  Widget build(BuildContext context) {
    return CommonInfoCard(
      title: 'Personal Information',
      icon: Icons.person,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InfoRowWidget(icon: Icons.person, label: 'Full Name', value: userData['name']),
                    InfoRowWidget(icon: Icons.email, label: 'Email', value: userData['email']),
                    InfoRowWidget(icon: Icons.phone, label: 'Mobile', value: userData['mobile']),
                    InfoRowWidget(icon: Icons.location_on, label: 'Address', value: userData['address']),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InfoRowWidget(icon: Icons.cake, label: 'Date of Birth', value: userData['dob']),
                    InfoRowWidget(icon: Icons.wc, label: 'Gender', value: userData['gender']),
                    InfoRowWidget(icon: Icons.access_time_filled, label: 'Registered On', value: userData['created_at']),
                    InfoRowWidget(icon: Icons.vpn_key, label: 'Secret Key', value: userData['secret_key']),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}