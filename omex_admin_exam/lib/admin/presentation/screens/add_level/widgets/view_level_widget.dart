import 'package:cloud_firestore/cloud_firestore.dart';
 import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../../common/responsive_helper.dart';
import '../../../../../core/utils/custom_snackbar.dart';
 import '../controller/level_controller.dart';

class ViewLevelWidget extends StatefulWidget {
  const ViewLevelWidget({super.key});

  @override
  State<ViewLevelWidget> createState() => _ViewLevelWidgetState();
}

class _ViewLevelWidgetState extends State<ViewLevelWidget> {
  final TextEditingController levelFieldController = TextEditingController();
  final LevelController levelController = Get.put(LevelController());

  late final responsive = ResponsiveHelper(context);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: StreamBuilder(
          stream:
              levelController.levelCollection
                  .orderBy('created_at', descending: true)
                  .snapshots(),
          builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: responsive.isTablet ? 80 : 64,
                      color: Colors.red,
                    ),
                    SizedBox(height: responsive.isTablet ? 24 : 16),
                    Text(
                      "Something went wrong!",
                      style: TextStyle(
                        fontSize: responsive.isTablet ? 20 : 16,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              );
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Shimmer.fromColors(
                baseColor: Colors.grey.shade300,
                highlightColor: Colors.grey.shade100,
                child: ListView.builder(
                  itemCount: 10,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: responsive.isTablet ? 16 : 12,
                      ),
                      child: Card(
                        elevation: responsive.isTablet ? 4 : 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: ListTile(
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: responsive.isTablet ? 24 : 20,
                            vertical: responsive.isTablet ? 16 : 8,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: Colors.white,
                            radius: responsive.isTablet ? 28 : 24,
                          ),
                          title: Container(
                            width: double.infinity,
                            height: responsive.isTablet ? 20 : 16,
                            color: Colors.white,
                          ),
                          subtitle: Padding(
                            padding: EdgeInsets.only(
                              top: responsive.isTablet ? 8 : 4,
                            ),
                            child: Container(
                              width: double.infinity,
                              height: responsive.isTablet ? 16 : 12,
                              color: Colors.white,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: responsive.isTablet ? 28 : 20,
                                height: responsive.isTablet ? 28 : 20,
                                color: Colors.white,
                              ),
                              SizedBox(width: responsive.isTablet ? 8 : 4),
                              Container(
                                width: responsive.isTablet ? 28 : 20,
                                height: responsive.isTablet ? 28 : 20,
                                color: Colors.white,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            }

            final data = snapshot.data!.docs;
            if (data.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.trending_up_outlined,
                      size: responsive.isTablet ? 80 : 64,
                      color: Colors.red.shade300,
                    ),
                    SizedBox(height: responsive.isTablet ? 24 : 16),
                    Text(
                      "No experience levels added yet!",
                      style: TextStyle(
                        fontSize: responsive.isTablet ? 20 : 16,
                        color: Colors.red.shade600,
                      ),
                    ),
                    SizedBox(height: responsive.isTablet ? 12 : 8),
                    Text(
                      "Add your first experience level above",
                      style: TextStyle(
                        fontSize: responsive.isTablet ? 16 : 14,
                        color: Colors.red.shade400,
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              itemCount: data.length,
              padding: EdgeInsets.only(bottom: responsive.isTablet ? 20 : 16),
              itemBuilder: (context, index) {
                var levelData = data[index].data() as Map<String, dynamic>;
                var levelName = levelData['add_levels'] ?? '';
                var addedBy = levelData['added_by'] ?? '';
                var id = data[index].id;
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: responsive.isTablet ? 16 : 12,
                  ),
                  child: Card(
                    elevation: responsive.isTablet ? 4 : 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ListTile(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: responsive.isTablet ? 24 : 20,
                        vertical: responsive.isTablet ? 16 : 8,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: Colors.red.withValues(alpha: 0.15),
                        radius: responsive.isTablet ? 28 : 24,
                        child: Icon(
                          Icons.trending_up,
                          color: Colors.red,
                          size: responsive.isTablet ? 28 : 20,
                        ),
                      ),
                      title: Text(
                        levelName,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: responsive.isTablet ? 20 : 16,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (addedBy.isNotEmpty)
                            Padding(
                              padding: EdgeInsets.only(
                                top: responsive.isTablet ? 8 : 4,
                              ),
                              child: Text(
                                "Added by: $addedBy",
                                style: TextStyle(
                                  color: Colors.red.shade400,
                                  fontSize: responsive.isTablet ? 14 : 12,
                                ),
                              ),
                            ),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () => editLevel(id, levelName),
                            icon: Icon(
                              Icons.edit,
                              color: Colors.red.shade600,
                              size: responsive.isTablet ? 28 : 20,
                            ),
                            tooltip: "Edit Level",
                            iconSize: responsive.isTablet ? 28 : 20,
                          ),
                          SizedBox(width: responsive.isTablet ? 8 : 4),
                          IconButton(
                            onPressed: () => deleteLevel(id, levelName),
                            icon: Icon(
                              Icons.delete,
                              color: Colors.red.shade800,
                              size: responsive.isTablet ? 28 : 20,
                            ),
                            tooltip: "Delete Level",
                            iconSize: responsive.isTablet ? 28 : 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  void editLevel(String id, String currentLevel) {
    late final responsive = ResponsiveHelper(context);

    TextEditingController editController = TextEditingController(
      text: currentLevel,
    );

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          title: Row(
            children: [
              Icon(
                Icons.edit,
                color: Colors.red,
                size: responsive.isTablet ? 32 : 24,
              ),
              SizedBox(width: responsive.isTablet ? 12 : 8),
              Text(
                "Edit Experience Level",
                style: TextStyle(fontSize: responsive.isTablet ? 22 : 18),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Update the experience level name:",
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: responsive.isTablet ? 16 : 14,
                ),
              ),
              SizedBox(height: responsive.isTablet ? 24 : 16),
              TextFormField(
                controller: editController,
                style: TextStyle(fontSize: responsive.isTablet ? 18 : 16),
                decoration: InputDecoration(
                  hintText: "Enter level name",
                  hintStyle: TextStyle(fontSize: responsive.isTablet ? 16 : 14),
                  prefixIcon: Icon(
                    Icons.code,
                    color: Colors.red,
                    size: responsive.isTablet ? 28 : 24,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.red),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.red),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.red, width: 2),
                  ),
                  filled: true,
                  fillColor: Colors.red.shade50,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: responsive.isTablet ? 20 : 16,
                    vertical: responsive.isTablet ? 20 : 16,
                  ),
                ),
                autofocus: true,
              ),
            ],
          ),
          actions: [
            TextButton(
              child: Text(
                "Cancel",
                style: TextStyle(fontSize: responsive.isTablet ? 16 : 14,color: Colors.black),
              ),
              onPressed: () {
                Get.back();
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: responsive.isTablet ? 24 : 16,
                  vertical: responsive.isTablet ? 16 : 12,
                ),
              ),
              child: Text(
                "Update",
                style: TextStyle(fontSize: responsive.isTablet ? 16 : 14),
              ),
              onPressed: () async {
                if (editController.text.trim().isEmpty) {
                  SnackbarUtil.show(
                    title: "Error",
                    message: "Please enter a level name",
                    backgroundColor: Colors.red,
                    textColor: Colors.white,
                  );
                  return;
                }
                if (editController.text.trim().length < 3) {
                  SnackbarUtil.show(
                    title: "Error",
                    message: "Level name must be at least 3 characters",
                    backgroundColor: Colors.red,
                    textColor: Colors.white,
                  );
                  return;
                }
                levelController.updateLevel(
                  id,
                  editController.text.trim(),
                  currentLevel,
                );
              },
            ),
          ],
        );
      },
    );
  }

  void deleteLevel(String id, String levelName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          title: Row(
            children: [
              Icon(
                Icons.warning,
                color: Colors.red,
                size: responsive.isTablet ? 32 : 24,
              ),
              SizedBox(width: responsive.isTablet ? 12 : 8),
              Text(
                "Confirm Delete",
                style: TextStyle(fontSize: responsive.isTablet ? 22 : 18),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Are you sure you want to delete this experience level?",
                style: TextStyle(fontSize: responsive.isTablet ? 16 : 14),
              ),
              SizedBox(height: responsive.isTablet ? 16 : 8),
              Container(
                padding: EdgeInsets.all(responsive.isTablet ? 16 : 12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.trending_up,
                      color: Colors.red,
                      size: responsive.isTablet ? 28 : 24,
                    ),
                    SizedBox(width: responsive.isTablet ? 12 : 8),
                    Expanded(
                      child: Text(
                        levelName,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                          fontSize: responsive.isTablet ? 18 : 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: responsive.isTablet ? 16 : 8),
              Text(
                "This action cannot be undone.",
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: responsive.isTablet ? 14 : 12,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              child: Text(
                "Cancel",
                style: TextStyle(
                  fontSize: responsive.isTablet ? 16 : 14,
                  color: Colors.black,
                ),
              ),
              onPressed: () {
                Get.back();
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: responsive.isTablet ? 24 : 16,
                  vertical: responsive.isTablet ? 16 : 12,
                ),
              ),
              child: Text(
                "Delete",
                style: TextStyle(fontSize: responsive.isTablet ? 16 : 14),
              ),
              onPressed: () async {
                try {
                  await levelController.deleteLevel(id);
                  Get.back();
                } catch (e) {
                  Get.back();
                }
              },
            ),
          ],
        );
      },
    );
  }
}
