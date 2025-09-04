import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fixhomebusiness/Constant/appRoutes.dart';
import 'package:fixhomebusiness/Constant/sizeConfig.dart';
import 'package:fixhomebusiness/l10n/app_localizations.dart';
import 'package:fixhomebusiness/Screens/Utils/customAppBar.dart';
import 'package:fixhomebusiness/Services/Providers/userProvider.dart';

class BusinessProfilePage extends StatefulWidget {
  const BusinessProfilePage({super.key});

  @override
  State<BusinessProfilePage> createState() => _BusinessProfilePageState();
}

class _BusinessProfilePageState extends State<BusinessProfilePage> {
  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    final businessUser = Provider.of<BusinessUserProvider>(context); 
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: CustomAppBar(title: loc.profileTitle),
      body: Container(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const SizedBox(height: 20),
              // Business Avatar
              CircleAvatar(
                radius: 55,
                backgroundColor: Colors.white,
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.blueAccent,
                  child: Text(
                    businessUser.user!.shopName!.isNotEmpty
                        ? businessUser.user!.shopName![0].toUpperCase()
                        : loc.guestInitial,
                    style: const TextStyle(
                        fontSize: 40,
                        color: Colors.white,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                businessUser.user!.shopName!.isNotEmpty
                    ? businessUser.user!.shopName ?? 'Unkown'
                    : loc.guestName  ,
                style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              const SizedBox(height: 6),
              Text(
                businessUser.user!.email,
                style: const TextStyle(fontSize: 16, color: Colors.white70),
              ),
              const SizedBox(height: 30),

              // Business Profile Card
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 6,
                shadowColor: Colors.black54,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Column(
                    children: [
                      _infoTile(Icons.store, loc.shopName, businessUser.user!.shopName ?? 'UnKown'),
                      const Divider(),
                      _infoTile(Icons.phone, loc.phone, businessUser.user!.phone),
                      const Divider(),
                      _infoTile(Icons.build, loc.serviceType, businessUser.user!.serviceType!.toUpperCase()),
                      const Divider(),
                      _infoTile(Icons.location_on, loc.address, businessUser.user!.address ?? 'Unkown'),
                      const Divider(),
                      _infoTile(Icons.pin_drop, loc.pincode, businessUser.user!.pincode ?? 'Unkown'),
                      const Divider(),
                      _infoTile(Icons.verified, loc.verified, businessUser.user!.isVerified ? "YES" : "NO"),
                      const Divider(),
                      _infoTile(Icons.perm_identity, loc.userId, businessUser.user!.id.toString()),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // Logout Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                     Navigator.pushNamedAndRemoveUntil(context, Routes.login,(_)=>false);
                    Provider.of<BusinessUserProvider>(context, listen: false)
                        .clearUser();
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.logout),
                      SizedBox(width: SizeConfig.blockWidth * 2),
                      Text(
                        loc.logout,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoTile(IconData icon, String title, String value) {
    return ListTile(
      leading: Icon(icon, color: Colors.blueAccent),
      title: Text(
        '$title :',
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
      trailing: Text(
        value,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    );
  }
}
