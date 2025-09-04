import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fixhomebusiness/Constant/sizeConfig.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fixhomebusiness/Constant/appTextStyle.dart';
import 'package:fixhomebusiness/Screens/Utils/customAppBar.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';


class NetworkHandler extends StatefulWidget {
  final Widget child;
  const NetworkHandler({super.key, required this.child});

  @override
  State<NetworkHandler> createState() => _NetworkHandlerState();
}

class _NetworkHandlerState extends State<NetworkHandler> {
  late StreamSubscription subscription;
  bool hasInternet = true;

  @override
  void initState() {
    super.initState();
    _checkInternet();

    subscription = Connectivity().onConnectivityChanged.listen((results) async {
      final result =
          results.isNotEmpty ? results.first : ConnectivityResult.none;

      if (result == ConnectivityResult.none) {
        setState(() => hasInternet = false);
      } else {
        final active = await InternetConnection().hasInternetAccess;
        setState(() => hasInternet = active);
      }
    });
  }

  Future<void> _checkInternet() async {
    final active = await InternetConnection().hasInternetAccess;
    setState(() {
      hasInternet = active;
    });
  }

  @override
  void dispose() {
    subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!hasInternet) {
      return NoInternetPage(); 
    }
    return widget.child;
  }
}

class NoInternetPage extends StatelessWidget {
  const NoInternetPage({super.key});

  @override
  Widget build(BuildContext context) {
   SizeConfig.init(context);

    return Scaffold(
      appBar: CustomAppBar(title: 'Oops!..'),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Theme.of(context).colorScheme.primary.withOpacity(0.08),
                Theme.of(context).colorScheme.surface,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: SizeConfig.widthMultplier * 6,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Icon
                  Icon(
                    Icons.wifi_off_rounded,
                    size: SizeConfig.heightMultiplier * 12,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  SizedBox(height: SizeConfig.heightMultiplier * 3),

                  // Title
                  Text(
                    "Oops!",
                    style: AppTextStyles.heading.copyWith(
                      fontSize: SizeConfig.textMultiplier * 4.5,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  SizedBox(height: SizeConfig.heightMultiplier * 1.5),

                  // Subtitle
                  Text(
                    "You're offline.\nPlease check your internet connection.",
                    style: AppTextStyles.subheading.copyWith(
                      fontSize: SizeConfig.textMultiplier * 2,
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: SizeConfig.heightMultiplier * 4),

                  // Retry button
                  ElevatedButton.icon(
                    onPressed: () async {
                      final active = await InternetConnection().hasInternetAccess;
                      if (active && context.mounted) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const Placeholder(),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.refresh, size: 20),
                    label: Text(
                      "Retry",
                      style: AppTextStyles.button.copyWith(
                        fontSize: SizeConfig.textMultiplier * 2,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: SizeConfig.widthMultplier * 10,
                        vertical: SizeConfig.heightMultiplier * 2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                      elevation: 3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
