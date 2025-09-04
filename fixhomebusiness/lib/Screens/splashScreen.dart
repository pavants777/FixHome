import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fixhomebusiness/Constant/appAssets.dart';
import 'package:fixhomebusiness/Constant/sizeConfig.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fixhomebusiness/Services/ServiceLogic/userServices.dart';
import 'package:fixhomebusiness/Services/Providers/servicesProvider.dart';
import 'package:fixhomebusiness/Services/ServiceLogic/socketService.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainLogoController;
  late AnimationController _companyLogoController;
  late Animation<double> _mainLogoFade;
  late Animation<double> _companyLogoFade;
  String? _token;

   @override
  void initState() {
    super.initState();
    _loadToken();

    _mainLogoController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _mainLogoFade = CurvedAnimation(
      parent: _mainLogoController,
      curve: Curves.easeInOut,
    );

    _companyLogoController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );
    _companyLogoFade = CurvedAnimation(
      parent: _companyLogoController,
      curve: Curves.easeInOut,
    );

    // Start animations
    _mainLogoController.forward();

    _mainLogoController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _companyLogoController.forward();
      }
    });

    _companyLogoController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        Future.delayed(const Duration(seconds: 1), () {
          AuthService.checkUser(context);
        });
        SocketService socketService = SocketService();
        final socketProvider = Provider.of<RequestProvider>(context, listen: false);
        socketService.connect();
        socketService.setProvider(socketProvider);
      }
    });
  }

  Future<void> _loadToken() async {
    final pref = await SharedPreferences.getInstance();
    setState(() {
      _token = pref.getString('fixHomeToken');
    });
  }

  @override
  void dispose() {
    _mainLogoController.dispose();
    _companyLogoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Theme.of(context).colorScheme.primary.withOpacity(0.1),
              Theme.of(context).colorScheme.surface,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(height: 20),
              FadeTransition(
                opacity: _mainLogoFade,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      AppAssets.translogo,
                      width: 40 * SizeConfig.blockWidth,
                    ),
                    const SizedBox(height: 8),
                    Image.asset(
                      AppAssets.appName,
                      width: 50 * SizeConfig.blockWidth,
                    ),
                  ],
                ),
              ),
              FadeTransition(
                opacity: _companyLogoFade,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 40.0),
                      child: Image.asset(
                        AppAssets.madeInIndia,
                        width: 15 * SizeConfig.blockWidth,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 40.0),
                      child: Image.asset(
                        AppAssets.companyLogo,
                        width: 30 * SizeConfig.blockWidth,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
