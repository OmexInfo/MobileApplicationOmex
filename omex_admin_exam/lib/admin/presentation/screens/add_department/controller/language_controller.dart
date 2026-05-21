import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/utils/custom_snackbar.dart';
import '../../../../controller/data_mode_controller.dart';

class LanguageController extends GetxController {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController languageFieldController = TextEditingController();
  final DataModeAdminPanelController dataModeAdminPanelController = Get.put(
    DataModeAdminPanelController(),
  );
  CollectionReference get languagesCollection => FirebaseFirestore.instance
      .collection(dataModeAdminPanelController.mainAdminRootName)
      .doc("programming_languages")
      .collection("languages");

  void addLanguage() {
    FocusScope.of(Get.context!).unfocus();

    if (formKey.currentState!.validate()) {
      final newLanguageRef = languagesCollection.doc();

      newLanguageRef
          .set({
            'language_id': newLanguageRef.id,
            'name': languageFieldController.text.trim(),
            'added_by': FirebaseAuth.instance.currentUser?.email ?? 'Anonymous',
            'created_at': FieldValue.serverTimestamp(),
            'updated_at': FieldValue.serverTimestamp(),
          })
          .then((_) {
            languageFieldController.clear();
            SnackbarUtil.show(
              title: "Success",
              message: "Programming language added successfully!",
              backgroundColor: Colors.green,
              textColor: Colors.white,
            );
          })
          .catchError((error) {
            SnackbarUtil.show(
              title: "Error",
              message: "Failed to add language: $error",
              backgroundColor: Colors.red,
              textColor: Colors.white,
            );
          });
    }
  }

  Future<void> updateLanguage(String id, String newName, String oldName) async {
    try {
      final now = DateTime.now();
      final date =
          "${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}";
      final time =
          "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}";

      await languagesCollection.doc(id).update({
        'name': newName,
        'updated_at': "$date $time",
        'updated_by': FirebaseAuth.instance.currentUser?.email ?? 'Anonymous',
      });

      await FirebaseFirestore.instance
          .collection(dataModeAdminPanelController.mainAdminRootName)
          .doc('questions')
          .collection('question')
          .where('language', isEqualTo: oldName)
          .get()
          .then((snapshot) {
            for (var doc in snapshot.docs) {
              doc.reference.update({'language': newName});
            }
          });
      SnackbarUtil.show(
        title: "Success",
        message: "Programming language updated successfully!",
        backgroundColor: Colors.green,
        textColor: Colors.white,
      );
    } catch (e) {
      SnackbarUtil.show(
        title: "Error",
        message: "Failed to update language: $e",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }
  Future<void> deleteLanguage(String id) async {
    try {
      await languagesCollection.doc(id).delete();
      SnackbarUtil.show(
        title: "Success",
        message: "Programming language deleted successfully!",
        backgroundColor: Colors.green,
        textColor: Colors.white,
      );
    } catch (error) {
      SnackbarUtil.show(
        title: "Error",
        message: "Failed to delete language: $error",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }

}
