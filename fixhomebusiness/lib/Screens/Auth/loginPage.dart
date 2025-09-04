import 'package:flutter/material.dart';
import 'package:fixhomebusiness/Constant/appRoutes.dart';
import 'package:fixhomebusiness/Constant/appAssets.dart';
import 'package:fixhomebusiness/Constant/sizeConfig.dart';
import 'package:fixhomebusiness/l10n/app_localizations.dart';
import 'package:fixhomebusiness/Screens/Utils/loadingInicator.dart';
import 'package:fixhomebusiness/Services/ServiceLogic/userServices.dart';

class BusinessLoginPage extends StatefulWidget {
  const BusinessLoginPage({super.key});

  @override
  State<BusinessLoginPage> createState() => _BusinessLoginPageState();
}

class _BusinessLoginPageState extends State<BusinessLoginPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _identifierController = TextEditingController();

  bool _obscurePassword = true;

  void _login() {
    AuthService.login(
      context,
      _identifierController.text.trim(),
      _passwordController.text.trim(),
      (loading) {
        setState(() {
          _isLoading = loading;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Stack(
          children: [
            Container(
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
              child: Center(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    horizontal: SizeConfig.imageSizeMultiplier * 8,
                    vertical: SizeConfig.heightMultiplier * 2,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        /// App Logo
                        Image.asset(
                          AppAssets.translogo,
                          width: SizeConfig.imageSizeMultiplier * 20,
                        ),
                        Image.asset(
                          AppAssets.appName,
                          width: SizeConfig.imageSizeMultiplier * 20,
                        ),
                        SizedBox(height: SizeConfig.heightMultiplier * 4),

                        Text(
                          loc.welcomeBack,
                          style: TextStyle(
                            fontSize: SizeConfig.textMultiplier * 3,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: SizeConfig.heightMultiplier * 4),

                        /// Email or Phone field
                        TextFormField(
                          controller: _identifierController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            labelText: loc.emailOrPhone,
                            prefixIcon: const Icon(Icons.person),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                SizeConfig.imageSizeMultiplier * 3,
                              ),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return loc.enterEmailOrPhoneError;
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: SizeConfig.heightMultiplier * 2),

                        /// Password field
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            labelText: loc.password,
                            prefixIcon: const Icon(Icons.lock),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                SizeConfig.imageSizeMultiplier * 3,
                              ),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return loc.enterPasswordError;
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: SizeConfig.heightMultiplier * 3),

                        /// Login button
                        SizedBox(
                          width: double.infinity,
                          height: SizeConfig.heightMultiplier * 7,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  SizeConfig.imageSizeMultiplier * 3,
                                ),
                              ),
                            ),
                            onPressed: () {
                              if (_formKey.currentState!.validate()) {
                                _login();
                              }
                            },
                            child: Text(
                              loc.login,
                              style: TextStyle(
                                fontSize: SizeConfig.textMultiplier * 2.2,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: SizeConfig.heightMultiplier * 2),

                        /// Signup link
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              loc.dontHaveAccount,
                              style: TextStyle(
                                fontSize: SizeConfig.textMultiplier * 1.8,
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pushNamed(context, Routes.register);
                              },
                              child: Text(
                                loc.signUp,
                                style: TextStyle(
                                  fontSize: SizeConfig.textMultiplier * 2,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (_isLoading) LoadingIndicatorWidget(),
          ],
        ),
      ),
    );
  }
}
