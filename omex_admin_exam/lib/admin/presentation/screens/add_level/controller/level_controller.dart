import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/utils/custom_snackbar.dart';
import '../../../../controller/data_mode_controller.dart';

class LevelController extends GetxController {
  final DataModeAdminPanelController dataModeAdminPanelController = Get.put(
    DataModeAdminPanelController(),
  );

  CollectionReference get levelCollection => FirebaseFirestore.instance
      .collection(dataModeAdminPanelController.mainAdminRootName)
      .doc("experience_levels")
      .collection("levels");

  final TextEditingController levelFieldController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  void addLevel() {
    FocusScope.of(Get.context!).unfocus();

    if (formKey.currentState!.validate()) {
      final newLevelRef = levelCollection.doc();

      newLevelRef
          .set({
            'level_id': newLevelRef.id,
            'add_levels': levelFieldController.text.trim(),
            'added_by': FirebaseAuth.instance.currentUser?.email ?? 'Anonymous',
            'created_at': FieldValue.serverTimestamp(),
            'updated_at': FieldValue.serverTimestamp(),
          })
          .then((_) {
            levelFieldController.clear();
            SnackbarUtil.show(
              title: "Success",
              message: "Experience level added successfully!",
              backgroundColor: Colors.green,
              textColor: Colors.white,
            );
          })
          .catchError((error) {
            SnackbarUtil.show(
              title: "Error",
              message: "Failed to add level: $error",
              backgroundColor: Colors.red,
              textColor: Colors.white,
            );
          });
    }
  }

  Future<void> updateLevel(String id, String newLevel, String oldLevel)async{
    try {
      final now = DateTime.now();
      final date =
          "${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}";
      final time =
          "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}";

      await levelCollection.doc(id).update({
        'add_levels': newLevel,
        'updated_at': "$date $time",
        'updated_by':
        FirebaseAuth.instance.currentUser?.email ?? 'Anonymous',
      });

      await FirebaseFirestore.instance
          .collection(
                   dataModeAdminPanelController
            .mainAdminRootName,
      )
          .doc('questions')
          .collection('question')
          .where('levels', arrayContains: oldLevel)
          .get()
          .then((snapshot) {
        for (var doc in snapshot.docs) {
          doc.reference.update({
            'levels': FieldValue.arrayRemove([oldLevel]),
          });
          doc.reference.update({
            'levels': FieldValue.arrayUnion([
              newLevel
            ]),
          });
        }
      });

      Get.back();
      SnackbarUtil.show(
        title: "Success",
        message: "Experience level updated successfully!",
        backgroundColor: Colors.green,
        textColor: Colors.white,
      );
    } catch (error) {
      SnackbarUtil.show(
        title: "Error",
        message: "Failed to update level: $error",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }

  Future<void> deleteLevel(String id) async {
    try {
      await levelCollection.doc(id).delete();
      SnackbarUtil.show(
        title: "Success",
        message: "Experience level deleted successfully!",
        backgroundColor: Colors.green,
        textColor: Colors.white,
      );
    } catch (error) {
      SnackbarUtil.show(
        title: "Error",
        message: "Failed to delete level: $error",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }
}
