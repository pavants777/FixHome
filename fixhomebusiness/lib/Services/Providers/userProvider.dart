import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fixhomebusiness/Services/Models/userModels.dart';

class BusinessUserProvider with ChangeNotifier {
  BusinessUser? _user;

  BusinessUser? get user => _user;

  bool get isLoggedIn => _user != null;

  void setUser(BusinessUser user) {
    _user = user;
    notifyListeners();
  }

  void updateAvailability(bool availability) {
    if (_user != null) {
      _user = BusinessUser(
        id: _user!.id,
        name: _user!.name,
        email: _user!.email,
        phone: _user!.phone,
        shopName: _user!.shopName,
        password: _user!.password,
        address: _user!.address,
        pincode: _user!.pincode,
        isVerified: _user!.isVerified,
        isOverfied: _user!.isOverfied,
        createdAt: _user!.createdAt,
        latitude: _user!.latitude,
        longitude: _user!.longitude,
        serviceType: _user!.serviceType,
        isAvailable: availability,
        fcmToken: _user!.fcmToken,
        socketId: _user!.socketId,
      );
      notifyListeners();
    }
  }

  void clearUser() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    sharedPreferences.remove('fhbusinesstoken');

    _user = BusinessUser(
      id : 0,
      name: '',
      phone: '',
      email: '',
      shopName: '',
      password : '',
      isVerified: false,
      serviceType : '',
      address : '',
      pincode : '',
    );
    notifyListeners();
  }
}
