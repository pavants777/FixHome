import 'package:flutter/material.dart';
import 'package:fixhomebusiness/Constant/appAssets.dart';

class ErrorScreen extends StatelessWidget {
  const ErrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Oops!",
                  style: theme.textTheme.headlineLarge?.copyWith(
                    color: theme.primaryColor,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "An unexpected error occurred!",
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                Text(
                  "Error Code: 500",
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "An error has occurred and we're working to fix the problem!",
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListTile(
                      dense: true,
                      leading: Icon(Icons.timer_outlined, color: theme.primaryColor),
                      title: Text("Try again in 30 minutes.", style: theme.textTheme.bodyMedium),
                    ),
                    ListTile(
                      dense: true,
                      leading: Icon(Icons.support_agent, color: theme.primaryColor),
                      title: Text("Contact Support Team", style: theme.textTheme.bodyMedium),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Image.asset(AppAssets.errorImage, height: width * 0.6),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
