import 'dart:async';
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:fixhomebusiness/Constant/appUrls.dart';
import 'package:fixhomebusiness/Constant/getLocation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:fixhomebusiness/Screens/Utils/loadingInicator.dart';
import 'package:fixhomebusiness/Services/Models/requestModels.dart';
import 'package:fixhomebusiness/Services/Providers/servicesProvider.dart';

class ServicePage extends StatefulWidget {
  final int requestId;
  const ServicePage({super.key, required this.requestId});

  @override
  State<ServicePage> createState() => _ServicePageState();
}

class _ServicePageState extends State<ServicePage> {
  GoogleMapController? _mapController;
  LatLng? _userLocation;
  LatLng? _businessLocation;

  Map<String, dynamic>? userData;

  final DraggableScrollableController _sheetController =
      DraggableScrollableController();

  // UI / state
  bool _loadingInit = true;
  bool _loadingUser = false;
  bool _accepting = false;
  final bool _rejecting = false;
  String? _errorText;

  // Map assets
  // BitmapDescriptor? _userIcon;
  // BitmapDescriptor? _businessIcon;
  final Set<Polyline> _polylines = {};

  @override
  void initState() {
    super.initState();
    _bootstrap();
    _sheetController.addListener(() {
      setState(() {}); 
    });
  }

  Future<void> _bootstrap() async {
    try {
      await Future.wait([
        _loadLocations(),
      ]);
      if (mounted) setState(() => _loadingInit = false);
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorText = 'Failed to initialize: $e';
          _loadingInit = false;
        });
      }
    }
  }

 

  Future<void> _loadLocations() async {
    final pos = await LocationServices.getLocation(context);
    if (!mounted) return;

    setState(() {
      _businessLocation = LatLng(pos!.latitude, pos.longitude);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) => _fitBounds());
  }

  Future<void> _getUserById(int userId) async {
    setState(() => _loadingUser = true);
    final url = Uri.parse(
        '${AppUrls.backendUrl}/fixhomeBusiness/details/getUser?id=$userId');
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 12));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (!mounted) return;
        setState(() {
          userData = data['user'];
        });
      } else {
        _showSnack('Could not load user info. (${response.statusCode})');
      }
    } catch (e) {
      _showSnack('Error fetching user: $e');
    } finally {
      if (mounted) setState(() => _loadingUser = false);
    }
  }

  void _fitBounds() async {
    if (_mapController == null ||
        _userLocation == null ||
        _businessLocation == null) return;

     _drawRoute();

    final southWest = LatLng(
      (_userLocation!.latitude < _businessLocation!.latitude)
          ? _userLocation!.latitude
          : _businessLocation!.latitude,
      (_userLocation!.longitude < _businessLocation!.longitude)
          ? _userLocation!.longitude
          : _businessLocation!.longitude,
    );

    final northEast = LatLng(
      (_userLocation!.latitude > _businessLocation!.latitude)
          ? _userLocation!.latitude
          : _businessLocation!.latitude,
      (_userLocation!.longitude > _businessLocation!.longitude)
          ? _userLocation!.longitude
          : _businessLocation!.longitude,
    );

    if (southWest == northEast) {
      _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: southWest, zoom: 15),
        ),
      );
      return;
    }

    final bounds = LatLngBounds(southwest: southWest, northeast: northEast);
    await _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 80),
    );
  }

  Future<void> _callUser() async {
    final phone = userData?['phone'];
    if (phone == null || phone.toString().isEmpty) {
      _showSnack('User phone not available');
      return;
    }
    final uri = Uri(scheme: 'tel', path: phone.toString());
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      _showSnack('Call not supported on this device');
    }
  }

  Future<void> _smsUser() async {
    final phone = userData?['phone'];
    if (phone == null || phone.toString().isEmpty) {
      _showSnack('User phone not available');
      return;
    }
    final uri = Uri(scheme: 'sms', path: phone.toString());
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      _showSnack('SMS not supported on this device');
    }
  }


  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final requestData =
        context.watch<RequestProvider>().getRequestById(widget.requestId);

    if (requestData != null && _userLocation == null) {
      _userLocation = LatLng(requestData.latitude, requestData.longitude);
      unawaited(_getUserById(requestData.userId));
    }

    return Scaffold(
      body: Stack(
        children: [
          if (!_loadingInit &&
              _userLocation != null &&
              _businessLocation != null)
            GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _userLocation!,
                zoom: 12,
              ),
              markers: {
                Marker(
                  markerId: const MarkerId('user'),
                  position: _userLocation!,
                  infoWindow: const InfoWindow(title: 'Customer'),
                  icon: 
                      BitmapDescriptor.defaultMarkerWithHue(
                          BitmapDescriptor.hueRed),
                ),
                Marker(
                  markerId: const MarkerId('business'),
                  position: _businessLocation!,
                  infoWindow: const InfoWindow(title: 'Your Location'),
                  icon:
                      BitmapDescriptor.defaultMarkerWithHue(
                          BitmapDescriptor.hueBlue),
                ),
              },
              polylines: _polylines,
              onMapCreated: (controller) {
                _mapController = controller;
                _fitBounds();
              },
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
              mapToolbarEnabled: true,
              compassEnabled: true,
              padding: const EdgeInsets.only(
                  bottom: 220, top: 16, right: 16, left: 16),
            ),

          if (!_loadingInit && _errorText != null)
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_errorText!, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () {
                      setState(() {
                        _errorText = null;
                        _loadingInit = true;
                      });
                      _bootstrap();
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.white.withOpacity(0.95),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.black),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (!_loadingInit && requestData != null)
            Align(
              alignment: Alignment.bottomCenter,
              child: DraggableScrollableSheet(
                controller: _sheetController,
                initialChildSize: 0.35,
                minChildSize: 0.35,
                maxChildSize:
                    requestData.isAccepted ? 0.7 : 0.35,
                expand: false,
                builder: (context, scrollController) {
                  return _buildSheet(
                      context, requestData, scrollController, theme);
                },
              ),
            ),
            if (_loadingInit)  LoadingIndicatorWidget(),
        ],
      ),
    );
  }

  Widget _buildSheet(BuildContext context, RequestModel requestData,
      ScrollController scrollController, ThemeData theme) {
    final currentSize =
        _sheetController.isAttached ? _sheetController.size : 0.35;

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(24),
        ),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, -3)),
        ],
      ),
      child: ListView(
        controller: scrollController,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        children: [
          Center(
            child: Container(
              width: 48,
              height: 5,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  requestData.serviceType.toUpperCase(),
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              _StatusChip(accepted: requestData.isAccepted),
              const SizedBox(width: 20),
              Row(children: [
                const Icon(Icons.straighten, size: 18),
                const SizedBox(width: 4),
                Text('${requestData.distance.toStringAsFixed(2)} km', style: theme.textTheme.bodyLarge,),
              ])
            ],
          ),
          const SizedBox(height: 10),
          _InfoTile(
            icon: Icons.location_on,
            title: 'Address',
            subtitle: requestData.address ?? 'Unknown',
          ),

          if (currentSize > 0.5)... [
          const SizedBox(height: 12),
          _InfoTile(
              icon: Icons.schedule,
              title: 'Requested At',
              subtitle: requestData.requestedAt != null
                  ? DateFormat('dd MMM yyyy, hh:mm a')
                      .format(requestData.requestedAt as DateTime)
                  : 'Unknown',
          ),
          _InfoTile(
              icon: Icons.description,
              title: 'Description',
              subtitle: (requestData.description == null ||
                      requestData.description!.isEmpty)
                  ? 'No description provided'
                  : requestData.description!,
          ),
          const SizedBox(height: 8),
          ],
          if(requestData.isAccepted)
          Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Row(
                  children: [
                    const CircleAvatar(child: Icon(Icons.person)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            userData?['name'] ?? 'Customer',
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 2),
                          if (_loadingUser)
                            const Text('Loading contact...')
                          else
                            Text(
                              userData?['phone'] ?? 'Phone unavailable',
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(color: Colors.grey[700]),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Call',
                      onPressed: _callUser,
                      icon: const Icon(Icons.call),
                    ),
                    IconButton(
                      tooltip: 'SMS',
                      onPressed: _smsUser,
                      icon: const Icon(Icons.sms),
                    ),
                  ],
                ),
              ),
          ),
          const SizedBox(height: 16),
          if (!requestData.isAccepted) ...[
            _PrimaryButton(
              label: _accepting ? 'Accepting...' : 'Accept & Navigate',
              icon: Icons.check_circle,
              onPressed:
                _accepting ? null : () async  {
                  setState(() => _accepting = true);
                  await Provider.of<RequestProvider>(context, listen: false)
                      .acceptRequest(requestData.id!);
                  setState(() => _accepting = false);
                },
              color: Colors.green,
            ),
            const SizedBox(height: 8),
            _PrimaryButton(
              label: _rejecting ? 'Rejecting...' : 'Reject',
              icon: Icons.close,
              onPressed:
                  _rejecting ? null : (){},
              color: Colors.red,
            ),
          ] else ...[
            const SizedBox(height: 8),
            _PrimaryButton(
              label: 'Start Direction',
              icon: Icons.directions_outlined,
              onPressed: () {
                
              },
              color: Colors.blue,
            ),
             const SizedBox(height: 8),
            _PrimaryButton(
              label: 'Info',
              icon: Icons.info_outline,
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: Text('Request #${requestData.id}'),
                    content: Text(
                      'Location: ${requestData.address}\n'
                      'Service: ${requestData.serviceType}\n'
                      'Description: ${requestData.description ?? 'N/A'}\n'
                      'Requested At: ${requestData.requestedAt ?? 'Unknown'}',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _drawRoute() async {
    if (_userLocation == null || _businessLocation == null) return;

    final url = Uri.parse(
          'https://maps.googleapis.com/maps/api/directions/json'
          '?origin=${_businessLocation!.latitude},${_businessLocation!.longitude}'
          '&destination=${_userLocation!.latitude},${_userLocation!.longitude}'
          '&key=AIzaSyB3M8eenXfc_MGstDZvbcBxZwGLSi7L0yY');

      try {
        final response = await http.get(url);
        final data = jsonDecode(response.body);
        print('Response data :  $data');

        if (data['routes'].isNotEmpty) {
          final points = _decodePolyline(data['routes'][0]['overview_polyline']['points']);
          setState(() {
            _polylines.clear();
            _polylines.add(
              Polyline(
                polylineId: const PolylineId('route'),
                points: points,
                color: Colors.blue,
                width: 5,
              ),
            );
          });
        }
      } catch (e) {
        _showSnack('Failed to fetch route: $e');
      }
    }

    /// Decode polyline from Google Directions API
    List<LatLng> _decodePolyline(String encoded) {
      List<LatLng> points = [];
      int index = 0, len = encoded.length;
      int lat = 0, lng = 0;

      while (index < len) {
        int shift = 0, result = 0;
        int b;
        do {
          b = encoded.codeUnitAt(index++) - 63;
          result |= (b & 0x1f) << shift;
          shift += 5;
        } while (b >= 0x20);
        int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
        lat += dlat;

        shift = 0;
        result = 0;
        do {
          b = encoded.codeUnitAt(index++) - 63;
          result |= (b & 0x1f) << shift;
          shift += 5;
        } while (b >= 0x20);
        int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
        lng += dlng;

        points.add(LatLng(lat / 1e5, lng / 1e5));
      }
      return points;
    }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.accepted});
  final bool accepted;
  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(accepted ? Icons.verified : Icons.hourglass_top, size: 18),
      label: Text(accepted ? 'ACCEPTED' : 'PENDING'),
      backgroundColor:
          accepted ? Colors.green.withOpacity(.15) : Colors.orange.withOpacity(.15),
      side: BorderSide(color: accepted ? Colors.green : Colors.orange),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Icon(icon, color: theme.colorScheme.onPrimaryContainer),
        ),
        title: Text(title, style: theme.textTheme.titleMedium),
        subtitle: Text(subtitle),
        trailing: trailing,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.color,
  });
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: color != null ? Colors.white : null,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
  
}
