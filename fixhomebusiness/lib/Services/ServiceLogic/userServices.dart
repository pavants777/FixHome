import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:fixhomebusiness/Constant/appRoutes.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fixhomebusiness/Screens/Auth/otpScreen.dart';
import 'package:fixhomebusiness/Services/httpErrorHandle.dart';
import 'package:fixhomebusiness/Services/Models/userModels.dart';
import 'package:fixhomebusiness/Services/Providers/userProvider.dart';
import 'package:fixhomebusiness/Services/Providers/servicesProvider.dart';
import 'package:fixhomebusiness/Services/ServiceLogic/socketService.dart';

class AuthService {
  static const String baseUrl = "http://192.168.31.227:3000";

  /// Check if user is logged in
  static Future<void> checkUser(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('fhbusinesstoken');

    if (token == null || token.isEmpty) {
      Navigator.pushReplacementNamed(context, Routes.login);
      return;
    }

    await _setUserByToken(context, token);
  }

  /// Central user + socket setup
  static Future<void> _setupUserAndSocket(
      BuildContext context, Map<String, dynamic> userJson) async {
    final user = BusinessUser.fromJson(userJson);
    final userProvider =
        Provider.of<BusinessUserProvider>(context, listen: false);
    userProvider.setUser(user);

    // Socket setup
    final socketService = SocketService();
    final socketProvider =
        Provider.of<RequestProvider>(context, listen: false);
    socketService.connect();
    socketService.setProvider(socketProvider);

    if (userProvider.user!.isAvailable) {
      socketService.getNearBusiness(
        id: user.id ?? 0,
      );
    }
  }

  /// Validate token with backend
  static Future<void> _setUserByToken(
      BuildContext context, String token) async {
    final url = Uri.parse('$baseUrl/fixhomeBusiness/validate');

    try {
      final res = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
      );

      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () async {
          final data = jsonDecode(res.body);
          await _setupUserAndSocket(context, data['user']);

          final userProvider =
              Provider.of<BusinessUserProvider>(context, listen: false);

          if (userProvider.user?.isVerified ?? false) {
            Navigator.pushNamedAndRemoveUntil(
                context, Routes.home, (_) => false);
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => OtpScreen(
                  email: userProvider.user!.email,
                  id: userProvider.user!.id ?? 0,
                ),
              ),
            );
          }
        },
        onFail: () async {
          final prefs = await SharedPreferences.getInstance();
          await prefs.remove('fhbusinesstoken');
          Navigator.pushReplacementNamed(context, Routes.login);
        },
      );
    } catch (error, stack) {
      debugPrint("AuthService error: $error\n$stack");
      Navigator.pushNamedAndRemoveUntil(context, Routes.error, (_) => false);
    }
  }

  /// Save JWT token and set user
  static Future<void> _saveAndSetUser(
      BuildContext context, String responseBody) async {
    try {
      final data = jsonDecode(responseBody);
      final token = data['token'];

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('fhbusinesstoken', token);

      await _setUserByToken(context, token);
    } catch (e) {
      debugPrint("Save & Set User Error: $e");
    }
  }

  /// Register new user
  static Future<void> registerUser({
    required BuildContext context,
    required String name,
    required String email,
    required String phone,
    required String shopName,
    required String password,
    required String address,
    required String pincode,
    required String serviceType,
    required Function(bool) setLoading,
  }) async {
    final url = Uri.parse('$baseUrl/fixhomeBusiness/register');

    try {
      setLoading(true);
      final fcmToken = await FirebaseMessaging.instance.getToken();

      final res = await http.post(
        url,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({
          "name": name,
          "email": email,
          "phone": phone,
          "shopName": shopName,
          "password": password,
          "address": address,
          "pincode": pincode,
          "serviceType": serviceType,
          "fcm_token": fcmToken,
        }),
      );

      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () => _saveAndSetUser(context, res.body),
        onFail: () async {
          final prefs = await SharedPreferences.getInstance();
          await prefs.remove('fhbusinesstoken');
          Navigator.pushReplacementNamed(context, Routes.login);
        },
      );
    } catch (error, stack) {
      debugPrint("Register Error: $error\n$stack");
      Navigator.pushNamedAndRemoveUntil(context, Routes.error, (_) => false);
    } finally {
      setLoading(false);
    }
  }

  /// Login existing user
  static Future<void> login(BuildContext context, String identifier,
      String password, Function(bool) setLoading) async {
    final url = Uri.parse('$baseUrl/fixhomeBusiness/login');

    try {
      setLoading(true);
      final fcmToken = await FirebaseMessaging.instance.getToken();
      print('My Token : $fcmToken');

      final res = await http.post(
        url,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({
          "identifier": identifier,
          "password": password,
          "fcm_token": fcmToken,
        }),
      );

      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () => _saveAndSetUser(context, res.body),
        onFail: () async {
          final prefs = await SharedPreferences.getInstance();
          await prefs.remove('fhbusinesstoken');
          Navigator.pushReplacementNamed(context, Routes.login);
        },
      );
    } catch (error, stack) {
      debugPrint("Login Error: $error\n$stack");
      Navigator.pushNamedAndRemoveUntil(context, Routes.error, (_) => false);
    } finally {
      setLoading(false);
    }
  }

  /// Verify OTP
  static Future<bool> verifyOtp(
      int userId, String otp, Function(bool) setLoading) async {
    final url = Uri.parse('$baseUrl/fixhomeBusiness/otp/verifyOTP');
    try {
      setLoading(true);
      final res = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"userId": userId, "otp": otp}),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return data["success"] ?? false;
      }
    } catch (e) {
      debugPrint("OTP Verify Error: $e");
    } finally {
      setLoading(false);
    }
    return false;
  }

  /// Resend OTP
  static Future<bool> resendOtp(
      int userId, String email, Function(bool) setLoading) async {
    final url = Uri.parse('$baseUrl/fixhomeBusiness/otp/sendOTP');
    try {
      setLoading(true);
      final res = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"userId": userId, "email": email}),
      );

      return res.statusCode == 200;
    } catch (e) {
      debugPrint("Resend OTP Error: $e");
    } finally {
      setLoading(false);
    }
    return false;
  }

  /// Change location
  static Future<void> changeLocation(
      {
        required BuildContext context,
        required int id, 
        required Position? position, 
        required Function(bool) setLoading
        }) async {
          setLoading(true);
    if (position == null) return;

    final url = Uri.parse('$baseUrl/fixhomeBusiness/location');

    try {
      final res = await http.post(
        url,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({
          "id": id,
          "latitude": position.latitude,
          "longitude": position.longitude,
        }),
      );

      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () async {
          final data = jsonDecode(res.body);
          await _setupUserAndSocket(context, data['user']);

          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Location updated successfully ✅")),
          );
        },
        onFail: () async {
          Navigator.pop(context);
          final data = jsonDecode(res.body);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Failed: ${data['error'] ?? 'Unknown error'}")),
          );
        },
      );
    } catch (e) {
      debugPrint("Change Location Error: $e");
    }finally{
      setLoading(false);
    }
  }
}
