import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fixhomebusiness/Services/Models/requestModels.dart';

class RequestProvider with ChangeNotifier {
  final List<RequestModel> _serviceRequests = [];
  List<RequestModel> get serviceRequests => List.unmodifiable(_serviceRequests);

  Future<void> addNewReq(dynamic data) async {
    final jsonData = data is String ? jsonDecode(data) : data;
    final newRequest = RequestModel.fromJson(jsonData);
    _serviceRequests.insert(0, newRequest);
    notifyListeners();
  }

  Future<void> addListReq(dynamic data) async {
    final List<dynamic> jsonList = data is String ? jsonDecode(data) : data;
    for (var item in jsonList) {
      final request = RequestModel.fromJson(item);
      _serviceRequests.add(request);
    }
    notifyListeners();
  }

  RequestModel? getRequestById(int id) {
    try {
      return _serviceRequests.firstWhere((req) => req.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> acceptRequest(int id, {int? acceptedUserId}) async {
    final index = _serviceRequests.indexWhere((r) => r.id == id);
    if (index == -1) return;

    final old = _serviceRequests[index];
    final updated = old.copyWith(
      isAccepted: true,
      acceptedUserId: acceptedUserId ?? old.acceptedUserId,
      acceptedAt: DateTime.now(),
    );

    _serviceRequests[index] = updated;
    notifyListeners();
  }

  Future<void> completeRequest(int id) async {
    final index = _serviceRequests.indexWhere((r) => r.id == id);
    if (index == -1) return;

    final old = _serviceRequests[index];
    final updated = old.copyWith(
      isCompleted: true,
    );

    _serviceRequests[index] = updated;
    notifyListeners();
  }

  void removeRequest(int id) {
    _serviceRequests.removeWhere((r) => r.id == id);
    notifyListeners();
  }

  void clearRequests() {
    _serviceRequests.clear();
    notifyListeners();
  }
}