import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../services/client_repository.dart';

enum MapMode { home, business }

class MapPickerScreen extends StatefulWidget {
  static const routeName = '/map-picker';
  final int clientId;
  final MapMode mode;

  const MapPickerScreen(
      {super.key, required this.clientId, required this.mode});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  final _repo = ClientRepository();
  final Completer<GoogleMapController> _controller = Completer();
  LatLng? _currentPosition;
  LatLng? _selectedMarker;
  bool _loading = true;
  String _message = '';
  static const _distanceMaxAllowed = 500.0;

  @override
  void initState() {
    super.initState();
    _initializeLocation();
  }

  Future<void> _initializeLocation() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever ||
        permission == LocationPermission.denied) {
      setState(() {
        _message = 'Autorisation de localisation refusée.';
        _loading = false;
      });
      return;
    }

    final pos = await Geolocator.getCurrentPosition();
    final latLng = LatLng(pos.latitude, pos.longitude);
    if (!mounted) return;
    setState(() {
      _currentPosition = latLng;
      _selectedMarker = latLng;
      _loading = false;
    });
  }

  Future<void> _savePoint() async {
    if (_selectedMarker == null) return;
    if (_currentPosition == null) {
      setState(() {
        _message = 'Position actuelle introuvable.';
      });
      return;
    }
    final distance = Geolocator.distanceBetween(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
      _selectedMarker!.latitude,
      _selectedMarker!.longitude,
    );
    if (distance > _distanceMaxAllowed) {
      setState(() {
        _message =
            'Vous devez être à une distance ≤ ${_distanceMaxAllowed.toInt()} m. Actuellement ${distance.toInt()} m.';
      });
      return;
    }

    if (widget.mode == MapMode.home) {
      await _repo.saveHomePoint(widget.clientId, _selectedMarker!.latitude,
          _selectedMarker!.longitude);
    } else {
      await _repo.saveBusinessPoint(widget.clientId, _selectedMarker!.latitude,
          _selectedMarker!.longitude);
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final title =
        widget.mode == MapMode.home ? 'Point domicile' : 'Point business';
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                GoogleMap(
                  initialCameraPosition:
                      CameraPosition(target: _currentPosition!, zoom: 17),
                  myLocationEnabled: true,
                  onMapCreated: (controller) =>
                      _controller.complete(controller),
                  markers: {
                    if (_currentPosition != null)
                      Marker(
                        markerId: const MarkerId('current'),
                        position: _currentPosition!,
                        icon: BitmapDescriptor.defaultMarkerWithHue(
                            BitmapDescriptor.hueAzure),
                        infoWindow: const InfoWindow(title: 'Votre position'),
                      ),
                    if (_selectedMarker != null)
                      Marker(
                        markerId: const MarkerId('selected'),
                        position: _selectedMarker!,
                        infoWindow: InfoWindow(
                          title: widget.mode == MapMode.home
                              ? 'Domicile'
                              : 'Business',
                          snippet: 'Validez pour enregistrer',
                        ),
                      ),
                  },
                  onTap: (latLng) {
                    setState(() {
                      _selectedMarker = latLng;
                      _message = '';
                    });
                  },
                ),
                Positioned(
                  bottom: 18,
                  left: 18,
                  right: 18,
                  child: Column(
                    children: [
                      if (_message.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.amber.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(_message),
                        ),
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.check),
                        label: const Text('Enregistrer le point'),
                        onPressed: _savePoint,
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
