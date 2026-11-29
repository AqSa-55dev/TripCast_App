
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SavedJourneysController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  RxList<Map<String, dynamic>> savedJourneys =
      <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadSavedJourneys();
  }

  // Get the current user's journeys collection
  CollectionReference<Map<String, dynamic>> get _journeysCollection {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please log in to access saved journeys.');
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('journeys');
  }

  // 1. Load journeys from Firestore
  Future<void> loadSavedJourneys() async {
    try {
      final snapshot = await _journeysCollection
          .orderBy('createdAt', descending: true)
          .get();

      savedJourneys.value = snapshot.docs.map((doc) {
        return {
          ...doc.data(),
          'id': doc.id,
        };
      }).toList();
    } catch (e) {
      debugPrint('Error loading saved journeys: $e');
    }
  }

  // 2. Save a journey to Firestore
  Future<void> saveJourney(Map<String, dynamic> journey) async {
    try {
      // Check whether this route already exists
      final existingJourney = await _journeysCollection
          .where('from', isEqualTo: journey['from'])
          .where('to', isEqualTo: journey['to'])
          .limit(1)
          .get();

      if (existingJourney.docs.isNotEmpty) {
        // Update the existing journey
        final doc = existingJourney.docs.first;

        await doc.reference.set({
          ...journey,
          'createdAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        final updatedJourney = {
          ...journey,
          'id': doc.id,
        };

        final index = savedJourneys.indexWhere(
              (item) => item['id'] == doc.id,
        );

        if (index >= 0) {
          savedJourneys[index] = updatedJourney;
        } else {
          savedJourneys.insert(0, updatedJourney);
        }
      } else {
        // Create a new journey
        final doc = await _journeysCollection.add({
          ...journey,
          'createdAt': FieldValue.serverTimestamp(),
        });

        savedJourneys.insert(0, {
          ...journey,
          'id': doc.id,
        });
      }
    } catch (e) {
      debugPrint('Error saving journey: $e');
      rethrow;
    }
  }

  // 3. Delete a journey by index
  Future<void> deleteJourney(int index) async {
    if (index < 0 || index >= savedJourneys.length) return;

    try {
      final journey = savedJourneys[index];
      final journeyId = journey['id'];

      if (journeyId != null) {
        await _journeysCollection.doc(journeyId).delete();
      }

      savedJourneys.removeAt(index);
    } catch (e) {
      debugPrint('Error deleting journey: $e');
      rethrow;
    }
  }

  // 4. Check whether a route is already saved
  bool isJourneySaved(String from, String to) {
    return savedJourneys.any(
          (item) => item['from'] == from && item['to'] == to,
    );
  }
}
