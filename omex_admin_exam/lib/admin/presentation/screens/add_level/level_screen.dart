import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:omex_admin_exam/core/constants/color.dart';
import 'package:omex_admin_exam/core/constants/strings.dart';
import 'package:omex_admin_exam/core/utils/custom_snackbar.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../common/responsive_helper.dart';
import '../../../controller/data_mode_controller.dart';
import 'controller/level_controller.dart';
import 'widgets/add_level_widget.dart';
import 'widgets/view_level_widget.dart';

class LevelScreen extends StatefulWidget {
  const LevelScreen({super.key});

  @override
  State<LevelScreen> createState() => _LevelScreenState();
}

class _LevelScreenState extends State<LevelScreen> {
  final LevelController levelController = Get.put(LevelController());

  late final responsive = ResponsiveHelper(context);
  @override
  void dispose() {
    levelController.levelFieldController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: false,
        title: Text(
          addLevelText,
          style: TextStyle(
            fontSize: responsive.isTablet ? 24 : 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: appBarColor,
        foregroundColor: appBarTextColor,
        elevation: 0,
        actions: [
          Obx(
            () => Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white, width: 1),
                  ),
                  child: Text(
                    levelController.dataModeAdminPanelController.isAdminMode
                        ? 'DEVELOPMENT'
                        : 'LIVE',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: Container(
          width: double.infinity,
          constraints: BoxConstraints(maxWidth: responsive.cardMaxWidth),
          child: Column(children: [AddLevelWidget(), ViewLevelWidget()]),
        ),
      ),
    );
  }
}
