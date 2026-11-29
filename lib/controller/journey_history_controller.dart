import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/local_storage/local_storage.dart';

class JourneyHistoryController extends GetxController {
  static const String storageKey = "journey_history_list";

  RxList<Map<String, dynamic>> historyList = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadHistory();
  }

  // Load journey history from LocalStorage
  void loadHistory() {
    try {
      final data = LocalStorage.getData(key: storageKey);
      if (data != null && data is List) {
        historyList.value = List<Map<String, dynamic>>.from(
          data.map((item) => Map<String, dynamic>.from(item)),
        );
      } else {
        historyList.clear();
      }
    } catch (e) {
      debugPrint("Error loading journey history: $e");
      historyList.clear();
    }
  }

  // Add a new journey to history (newest first)
  Future<void> addHistory(Map<String, dynamic> entry) async {
    historyList.insert(0, entry);
    await LocalStorage.saveData(
      key: storageKey,
      value: historyList.toList(),
    );
  }

  // Delete a journey from history by index
  Future<void> deleteHistory(int index) async {
    if (index >= 0 && index < historyList.length) {
      historyList.removeAt(index);
      await LocalStorage.saveData(
        key: storageKey,
        value: historyList.toList(),
      );
    }
  }
}
