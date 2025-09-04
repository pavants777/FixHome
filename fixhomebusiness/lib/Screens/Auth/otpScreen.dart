import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fixhomebusiness/Constant/appAssets.dart';
import 'package:fixhomebusiness/Constant/appRoutes.dart';
import 'package:fixhomebusiness/Screens/Utils/loadingInicator.dart';
import 'package:fixhomebusiness/Services/ServiceLogic/userServices.dart';

class OtpScreen extends StatefulWidget {
  final String email;
  final int id;

  const OtpScreen({super.key, required this.email, required this.id});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());

  bool _loading = false;
  int _resendSeconds = 30;
  bool _canResend = false;
  bool _isLoading = false;

  Timer? _timer; // ✅ Added timer reference

  String get otpCode => _controllers.map((c) => c.text).join();

  @override
  void initState() {
    super.initState();
    _startResendTimer();
    _sendOtp();
  }

  void _sendOtp() async {
    await AuthService.resendOtp(widget.id, widget.email, (loading) {
      if (!mounted) return; // ✅ check before setState
      setState(() {
        _isLoading = loading;
      });
    });
  }

  void _startResendTimer() {
    _resendSeconds = 30;
    _canResend = false;
    _timer?.cancel(); // cancel any old timer

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_resendSeconds > 0) {
        setState(() => _resendSeconds--);
      } else {
        setState(() => _canResend = true);
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel(); // ✅ cancel timer when leaving screen
    for (var c in _controllers) c.dispose();
    for (var f in _focusNodes) f.dispose();
    super.dispose();
  }

  void _onOtpChanged(int index, String value) {
    if (value.length == 1 && index < 5) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
  }

  Future<void> _verifyOtp() async {
    if (otpCode.length != 6) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Enter 6-digit OTP")));
      return;
    }

    setState(() => _loading = true);
    final success =
        await AuthService.verifyOtp(widget.id, otpCode, (loading) {
      if (!mounted) return;
      setState(() {
        _isLoading = loading;
      });
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(success ? "✅ OTP Verified" : "❌ Invalid OTP")),
    );

    if (success) {
      Navigator.pushNamedAndRemoveUntil(
          context, Routes.home, (routes) => false);
    }

    if (mounted) setState(() => _loading = false);
  }

  Future<void> _resendOtp() async {
    if (!_canResend) return;

    setState(() => _loading = true);
    final success =
        await AuthService.resendOtp(widget.id, widget.email, (loading) {
      if (!mounted) return;
      setState(() {
        _isLoading = loading;
      });
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content:
              Text(success ? "📩 OTP Resent" : "❌ Failed to resend OTP")),
    );

    _startResendTimer();
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final theme = Theme.of(context);
    final brightness = theme.brightness;

    final cardColor =
        brightness == Brightness.dark ? Colors.grey[900] : Colors.white;
    final textColor = theme.colorScheme.onSurface;
    final otpFillColor =
        brightness == Brightness.dark ? Colors.grey[800] : Colors.grey[100];

    return Scaffold(
      body: Stack(
        children: [
          Container(
            width: size.width,
            height: size.height,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: brightness == Brightness.dark
                    ? [Colors.black87, Colors.black]
                    : [Colors.blue.shade100, Colors.white],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: size.width * 0.08),
                  child: Column(
                    children: [
                      SizedBox(height: size.height * 0.08),
                      Image.asset(
                        AppAssets.translogo,
                        height: size.height * 0.15,
                      ),
                      SizedBox(height: size.height * 0.05),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            )
                          ],
                        ),
                        child: Column(
                          children: [
                            Text(
                              "Verify Account",
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              "Enter the 6-digit OTP sent to ${widget.email}",
                              style:
                                  TextStyle(fontSize: 16, color: textColor),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: List.generate(6, (i) {
                                return SizedBox(
                                  width: size.width * 0.12,
                                  child: TextField(
                                    controller: _controllers[i],
                                    focusNode: _focusNodes[i],
                                    maxLength: 1,
                                    keyboardType: TextInputType.number,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: textColor),
                                    decoration: InputDecoration(
                                      counterText: '',
                                      filled: true,
                                      fillColor: otpFillColor,
                                      border: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                    ),
                                    onChanged: (v) =>
                                        _onOtpChanged(i, v),
                                  ),
                                );
                              }),
                            ),
                            const SizedBox(height: 25),
                            ElevatedButton(
                              onPressed: _loading ? null : _verifyOtp,
                              style: ElevatedButton.styleFrom(
                                minimumSize: Size(double.infinity, 50),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: _loading
                                  ? const CircularProgressIndicator(
                                      color: Colors.white)
                                  : const Text("Verify OTP",
                                      style: TextStyle(fontSize: 18)),
                            ),
                            const SizedBox(height: 15),
                            TextButton(
                              onPressed: _canResend && !_loading
                                  ? _resendOtp
                                  : null,
                              child: Text(
                                _canResend
                                    ? "Resend OTP"
                                    : "Resend OTP in $_resendSeconds s",
                                style: TextStyle(
                                    fontSize: 16, color: textColor),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: size.height * 0.1),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_isLoading) LoadingIndicatorWidget(),
        ],
      ),
    );
  }
}
