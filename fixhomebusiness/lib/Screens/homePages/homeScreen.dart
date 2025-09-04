import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fixhomebusiness/Constant/sizeConfig.dart';
import 'package:fixhomebusiness/l10n/app_localizations.dart';
import 'package:fixhomebusiness/Screens/Utils/customAppBar.dart';
import 'package:fixhomebusiness/Screens/homePages/requestPage.dart';
import 'package:fixhomebusiness/Services/Providers/servicesProvider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: CustomAppBar(title: loc.appTitle),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Recent Service Requests",
              style: theme.textTheme.headlineMedium?.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 2 * SizeConfig.blockHeight),

            Expanded(
              child: Consumer<RequestProvider>(
                builder: (context, socketProvider, _) {
                  final requests = socketProvider.serviceRequests;

                  if (requests.isEmpty) {
                    return Center(
                      child: Text(
                        'No service requests yet',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontStyle: FontStyle.italic,
                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: requests.length,
                    itemBuilder: (context, index) {
                      final request = requests[index];
                      final statusText = request.isCompleted
                          ? "Completed"
                          : request.isAccepted
                              ? "Accepted"
                              : "Pending";

                      final statusColor = request.isCompleted
                          ? Colors.grey
                          : request.isAccepted
                              ? Colors.green
                              : Colors.orange.withOpacity(0.7);

                      return GestureDetector(
                        onTap : (){
                            Navigator.push(context, MaterialPageRoute(builder: (context)=> ServicePage(requestId: request.id ?? 0)));
                        },
                        child: Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 4,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: statusColor, width: 1.5),
                              color: statusColor.withOpacity(0.05),
                            ),
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // LEFT SIDE (Details)
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text("Location: ${request.address}",
                                          style: theme.textTheme.bodyLarge),
                                      const SizedBox(height: 6),
                                      Text("Service Type: ${request.serviceType}",
                                          style: theme.textTheme.bodyLarge),
                                      if ((request.description ?? '').isNotEmpty)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 6.0),
                                          child: Text(
                                            "Description: ${request.description}",
                                            style: theme.textTheme.bodyMedium,
                                          ),
                                        ),
                                      const SizedBox(height: 6),
                                      Text(
                                        "Requested At: ${request.requestedAt != null 
                                            ? DateFormat('dd/MM/yyyy hh:mm a').format(request.requestedAt!.toLocal()) 
                                            : "Unknown"}",
                                        style: theme.textTheme.bodySmall,
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        "Distance At: ${request.distance.toStringAsFixed(2)?? "Unknown"} Km",
                                        style: theme.textTheme.bodyLarge,
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        statusText,
                                        style: theme.textTheme.bodyLarge?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: statusColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                        
                                // RIGHT SIDE (Buttons)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    if (!request.isAccepted) ...[
                                      ElevatedButton(
                                        onPressed: () {
                                          debugPrint("Accepted request: ${request.id}");
                                          
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green.withOpacity(0.7),
                                          foregroundColor: Colors.white,
                                          minimumSize: const Size(100, 40),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                        ),
                                        child: const Text("Accept"),
                                      ),
                                      const SizedBox(height: 8),
                                      ElevatedButton(
                                        onPressed: () {
                                          debugPrint("Rejected request: ${request.id}");
                                          Provider.of<RequestProvider>(context, listen: false)
                                              .removeRequest(request.id ?? 0);
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.red.withOpacity(0.7),
                                          foregroundColor: Colors.white,
                                          minimumSize: const Size(100, 40),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                        ),
                                        child: const Text("Reject"),
                                      ),
                                    ],
                        
                                    const SizedBox(height: 8),
                                    ElevatedButton(
                                      onPressed: () {
                                        showDialog(
                                          context: context,
                                          builder: (_) => AlertDialog(
                                            title: Text("Request #${request.id}"),
                                            content: Text(
                                              "Location: ${request.address}\n"
                                              "Service: ${request.serviceType}\n"
                                              "Description: ${request.description ?? "N/A"}\n"
                                              "Requested At: ${request.requestedAt ?? "Unknown"}",
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.pop(context),
                                                child: const Text("Close"),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.blue.withOpacity(0.7),
                                        foregroundColor: Colors.white,
                                        minimumSize: const Size(100, 40),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                      ),
                                      child: const Text("Info"),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
