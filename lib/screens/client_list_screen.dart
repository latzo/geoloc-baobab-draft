import 'package:flutter/material.dart';
import '../services/client_repository.dart';
import '../models.dart';
import 'client_detail_screen.dart';

class ClientListScreen extends StatefulWidget {
  static const routeName = '/clients';
  const ClientListScreen({super.key});

  @override
  State<ClientListScreen> createState() => _ClientListScreenState();
}

class _ClientListScreenState extends State<ClientListScreen> {
  final _repo = ClientRepository();
  List<Client> _clients = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadClients();
  }

  Future<void> _loadClients() async {
    final clients = await _repo.fetchAllClients();
    if (!mounted) return;
    setState(() {
      _clients = clients;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Liste clients')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _clients.length,
              itemBuilder: (context, index) {
                final client = _clients[index];
                return ListTile(
                  title:
                      Text('${client.nameCustomer} ${client.surnameCustomer}'),
                  subtitle: Text(
                      'GPCR ${client.gpcrNumber} — ${client.businessSector}'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      ClientDetailScreen.routeName,
                      arguments: {'clientId': 1},
                    );
                  },
                );
              },
            ),
    );
  }
}
