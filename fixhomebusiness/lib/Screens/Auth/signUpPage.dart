import 'package:flutter/material.dart';
import 'package:fixhomebusiness/Constant/appAssets.dart';
import 'package:fixhomebusiness/Constant/sizeConfig.dart';
import 'package:fixhomebusiness/l10n/app_localizations.dart';
import 'package:fixhomebusiness/Screens/Utils/loadingInicator.dart';
import 'package:flutter_intl_phone_field/flutter_intl_phone_field.dart';
import 'package:fixhomebusiness/Services/ServiceLogic/userServices.dart';

class BusinessRegisterPage extends StatefulWidget {
  const BusinessRegisterPage({super.key});

  @override
  State<BusinessRegisterPage> createState() => _BusinessRegisterPageState();
}

class _BusinessRegisterPageState extends State<BusinessRegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _shopNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _pincodeController = TextEditingController();

  String _completePhoneNumber = "";
  String _selectedServiceType = "Plumber";
  bool _obscurePassword = true;
  bool _isLoading = false;

  final List<String> _serviceTypes = [
    "Plumber",
    "Electrician",
    "Carpenter",
    "Mechanic",
    "Painter",
    "Other",
  ];

  void _register() {
    if (_formKey.currentState!.validate()) {
      AuthService.registerUser(
        context : context,
        name: _nameController.text,
        email: _emailController.text,
        phone: _completePhoneNumber,
        shopName: _shopNameController.text,
        password: _passwordController.text,
        address: _addressController.text,
        pincode: _pincodeController.text,
        serviceType: _selectedServiceType.toLowerCase(),
         setLoading : (loading) {
          setState(() {
            _isLoading = loading;
          });
        },
      );
    }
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
                  padding: EdgeInsets.symmetric(
                    horizontal: SizeConfig.imageSizeMultiplier * 8,
                    vertical: SizeConfig.heightMultiplier * 2,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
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
                          loc.createAccount,
                          style: TextStyle(
                            fontSize: SizeConfig.textMultiplier * 3,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: SizeConfig.heightMultiplier * 4),

                        /// Full Name
                        TextFormField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: loc.fullName,
                            prefixIcon: const Icon(Icons.person),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                SizeConfig.imageSizeMultiplier * 3,
                              ),
                            ),
                          ),
                          validator: (v) =>
                              v == null || v.isEmpty ? loc.enterNameError : null,
                        ),
                        SizedBox(height: SizeConfig.heightMultiplier * 2),

                        /// Shop Name
                        TextFormField(
                          controller: _shopNameController,
                          decoration: InputDecoration(
                            labelText: "Shop Name",
                            prefixIcon: const Icon(Icons.store),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                SizeConfig.imageSizeMultiplier * 3,
                              ),
                            ),
                          ),
                          validator: (v) =>
                              v == null || v.isEmpty ? "Enter shop name" : null,
                        ),
                        SizedBox(height: SizeConfig.heightMultiplier * 2),

                        /// Phone
                        IntlPhoneField(
                          decoration: InputDecoration(
                            labelText: loc.phone,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                SizeConfig.imageSizeMultiplier * 3,
                              ),
                            ),
                          ),
                          initialCountryCode: 'IN',
                          onChanged: (phone) {
                            _completePhoneNumber = phone.completeNumber;
                          },
                          validator: (phone) {
                            if (phone == null || phone.number.isEmpty) {
                              return loc.phone;
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: SizeConfig.heightMultiplier * 2),

                        /// Email
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            labelText: loc.email,
                            prefixIcon: const Icon(Icons.email),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                SizeConfig.imageSizeMultiplier * 3,
                              ),
                            ),
                          ),
                          validator: (v) =>
                              v == null || v.isEmpty ? loc.email : null,
                        ),
                        SizedBox(height: SizeConfig.heightMultiplier * 2),

                        /// Password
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
                          validator: (v) =>
                              v == null || v.isEmpty ? loc.password : null,
                        ),
                        SizedBox(height: SizeConfig.heightMultiplier * 2),

                        /// Address
                        TextFormField(
                          controller: _addressController,
                          decoration: InputDecoration(
                            labelText: "Address",
                            prefixIcon: const Icon(Icons.location_on),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                SizeConfig.imageSizeMultiplier * 3,
                              ),
                            ),
                          ),
                          validator: (v) =>
                              v == null || v.isEmpty ? "Enter address" : null,
                        ),
                        SizedBox(height: SizeConfig.heightMultiplier * 2),

                        /// Pincode
                        TextFormField(
                          controller: _pincodeController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: "Pincode",
                            prefixIcon: const Icon(Icons.local_post_office),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                SizeConfig.imageSizeMultiplier * 3,
                              ),
                            ),
                          ),
                          validator: (v) =>
                              v == null || v.isEmpty ? "Enter pincode" : null,
                        ),
                        SizedBox(height: SizeConfig.heightMultiplier * 2),

                        /// Service Type Dropdown
                        DropdownButtonFormField<String>(
                          value: _selectedServiceType,
                          items: _serviceTypes
                              .map((type) => DropdownMenuItem(
                                    value: type,
                                    child: Text(type),
                                  ))
                              .toList(),
                          onChanged: (val) {
                            setState(() {
                              _selectedServiceType = val!;
                            });
                          },
                          decoration: InputDecoration(
                            labelText: "Service Type",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                SizeConfig.imageSizeMultiplier * 3,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: SizeConfig.heightMultiplier * 2),
                        SizedBox(height: SizeConfig.heightMultiplier * 2),

                        /// Register Button
                        SizedBox(
                          width: double.infinity,
                          height: SizeConfig.heightMultiplier * 7,
                          child: ElevatedButton(
                            onPressed: _register,
                            style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  SizeConfig.imageSizeMultiplier * 3,
                                ),
                              ),
                            ),
                            child: Text(
                              loc.register,
                              style: TextStyle(
                                fontSize: SizeConfig.textMultiplier * 2.2,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: SizeConfig.heightMultiplier * 2),

                        /// Already have account
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              loc.alreadyHaveAccount,
                              style: TextStyle(
                                fontSize: SizeConfig.textMultiplier * 1.8,
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              child: Text(
                                loc.login,
                                style: TextStyle(
                                  fontSize: SizeConfig.textMultiplier * 2,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        )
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
