import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models.dart';
import 'map_picker_screen.dart';

class ClientDetailScreen extends StatefulWidget {
  static const routeName = '/client-detail';
  final int clientId;

  const ClientDetailScreen({super.key, required this.clientId});

  @override
  State<ClientDetailScreen> createState() => _ClientDetailScreenState();
}

class _ClientDetailScreenState extends State<ClientDetailScreen> {
  Client? _client;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadClient();
  }

  Future<void> _loadClient() async {
    /*final client = await _repo.fetchClientById(widget.clientId);
    if (!mounted) return;*/
    var client = Client(
      nameCustomer: 'John Doe',
      surnameCustomer: 'Smith',
      gpcrNumber: 1001,
      businessSector: 'Technology',
      phoneNumber: '+213123456789',
      dataCrCivId: '001',
      customerNumber: '',
      gpcrName: '',
      sexeCustomer: '',
      homeLatitude: null,
      homeLongitude: null,
      busLatitude: null,
      busLongitude: null,
      datePriseHome: null,
      datePriseBus: null,
      outstBalanceToBeRecovery: null,
    );
    setState(() {
      _client = client;
      _loading = false;
    });
  }

  Future<void> _openMaps(double lat, double lon) async {
    final uri = Uri.parse('google.navigation:q=$lat,$lon');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw 'Impossible d’ouvrir Google Maps.';
    }
  }

  Widget _sectionTile(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Expanded(
              child: Text(title,
                  style: const TextStyle(fontWeight: FontWeight.w600))),
          Expanded(child: Text(value, textAlign: TextAlign.right)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _client ??= Client(
      nameCustomer: 'John Doe',
      surnameCustomer: 'Smith',
      gpcrNumber: 1001,
      businessSector: 'Technology',
      phoneNumber: '+213123456789',
      dataCrCivId: '001',
      customerNumber: '',
      gpcrName: '',
      sexeCustomer: '',
      homeLatitude: null,
      homeLongitude: null,
      busLatitude: null,
      busLongitude: null,
      datePriseHome: null,
      datePriseBus: null,
      outstBalanceToBeRecovery: null,
    );
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_client == null) {
      return const Scaffold(body: Center(child: Text('Client introuvable')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Détails client')),
      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: ListView(
          children: [
            Text('${_client!.nameCustomer} ${_client!.surnameCustomer}',
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _sectionTile('GPCR', '${_client!.gpcrNumber}'),
            _sectionTile('Secteur', _client!.businessSector),
            _sectionTile('Téléphone', _client!.phoneNumber),
            _sectionTile('Solde',
                _client!.outstBalanceToBeRecovery?.toStringAsFixed(0) ?? '-'),
            const Divider(height: 28),
            ElevatedButton.icon(
              icon: const Icon(Icons.home),
              label: const Text('Voir domicile'),
              onPressed: _client!.homeLatitude != null &&
                      _client!.homeLongitude != null
                  ? () =>
                      _openMaps(_client!.homeLatitude!, _client!.homeLongitude!)
                  : null,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.business),
              label: const Text('Voir business'),
              onPressed: _client!.busLatitude != null &&
                      _client!.busLongitude != null
                  ? () =>
                      _openMaps(_client!.busLatitude!, _client!.busLongitude!)
                  : null,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.add_location),
              label: const Text('Ajouter/modifier domicile'),
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  MapPickerScreen.routeName,
                  arguments: {'clientId': 1, 'mode': MapMode.home},
                ).then((_) => _loadClient());
              },
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.business_center),
              label: const Text('Ajouter/modifier business'),
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  MapPickerScreen.routeName,
                  arguments: {'clientId': 1, 'mode': MapMode.business},
                ).then((_) => _loadClient());
              },
            ),
          ],
        ),
      ),
    );
  }
}
