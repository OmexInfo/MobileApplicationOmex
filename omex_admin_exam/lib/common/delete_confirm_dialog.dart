import 'package:flutter/material.dart';
import 'package:get/get.dart';
class DeleteConfirmDialog extends StatelessWidget {
  final VoidCallback onConfirm;

  const DeleteConfirmDialog({super.key, required this.onConfirm});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(children: [const Icon(Icons.warning_amber, color: Colors.red, size: 28), const SizedBox(width: 12), const Text("Confirm Delete")]),
      content: const Text("Are you sure you want to delete this question? This action cannot be undone."),
      actions: [
        TextButton(child: const Text("Cancel",style: TextStyle(color:
        Colors.black),), onPressed: () => Get.back()),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: () {
            Get.back();
            onConfirm();
          },
          child: const Text("Delete"),
        ),
      ],
    );
  }
}
