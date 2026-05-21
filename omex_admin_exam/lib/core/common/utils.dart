import 'dart:ui';

import 'package:flutter/material.dart';

const double spaceBWField = 8;
const double spaceBWSection = 16;

class Utils {
  static Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'in_progress':
        return Color(0xFF00B0F0);
      case 'in_review':
        return Color(0xFF928200);
      case 'in_exam':
        return Color(0xFF009688);
      case 'complete':
        return Color(0xFF4CAF50);
      case 'approved':
        return Color(0xFF388E3C);
      case 'rejected':
        return Color(0xFFF44336);
      case 'pending':
        return Colors.black;
      default:
        return Colors.black;
    }
  }
}
