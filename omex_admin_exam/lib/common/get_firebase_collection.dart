import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';

Future<List<String>> fetchStringListFromCollection({required String collectionPath, required String fieldName}) async {
  try {
    final snapshot = await FirebaseFirestore.instance.collection(collectionPath).get();

    return snapshot.docs.map((doc) => doc.get(fieldName) as String).toList();
  } catch (e) {
    debugPrint('Error fetching $fieldName from $collectionPath: $e');
    return [];
  }
}
