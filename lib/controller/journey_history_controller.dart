
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class JourneyHistoryController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  RxList<Map<String, dynamic>> historyList =
      <Map<String, dynamic>>[].obs;

  // Get the current user's history collection
  CollectionReference<Map<String, dynamic>> get _historyCollection {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please log in to access journey history.');
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('journey_history');
  }

  @override
  void onInit() {
    super.onInit();
    loadHistory();
  }

  // 1. Load journey history from Firestore
  Future<void> loadHistory() async {
    try {
      final snapshot = await _historyCollection
          .orderBy('createdAt', descending: true)
          .get();

      historyList.value = snapshot.docs.map((doc) {
        return {
          ...doc.data(),
          'id': doc.id,
        };
      }).toList();
    } catch (e) {
      debugPrint('Error loading journey history: $e');
    }
  }

// 2. Add a newly generated journey to history
  Future<String> addHistory(Map<String, dynamic> entry) async {
    try {
      final doc = await _historyCollection.add({
        ...entry,
        'createdAt': FieldValue.serverTimestamp(),
      });

      historyList.insert(0, {
        ...entry,
        'id': doc.id,
        'createdAt': DateTime.now(),
      });

      return doc.id;
    } catch (e) {
      debugPrint('Error adding journey history: $e');
      rethrow;
    }
  }

// 3. Update an existing journey in history
  Future<void> updateHistory(
      String historyId,
      Map<String, dynamic> updates,
      ) async {
    try {
      // Update the Firestore document
      await _historyCollection.doc(historyId).update(updates);

      // Update the local reactive list
      final index = historyList.indexWhere(
            (item) => item['id'] == historyId,
      );

      if (index != -1) {
        historyList[index] = {
          ...historyList[index],
          ...updates,
        };
      }
    } catch (e) {
      debugPrint('Error updating journey history: $e');
      rethrow;
    }
  }

  // 4. Delete a journey from history by index
  Future<void> deleteHistory(int index) async {
    if (index < 0 || index >= historyList.length) return;

    try {
      final journey = historyList[index];
      final journeyId = journey['id'];

      if (journeyId != null) {
        await _historyCollection.doc(journeyId).delete();
      }

      historyList.removeAt(index);
    } catch (e) {
      debugPrint('Error deleting journey history: $e');
      rethrow;
    }
  }
}
