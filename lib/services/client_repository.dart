import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../models.dart';

class ClientRepository {
  static const _host = 'http://172.20.227.53/api';
  static const _user = 'admin';
  static const _pass = 'AdhYvkZyOEQ548';

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dir = await getApplicationDocumentsDirectory();
    final path = join(dir.path, 'geoloc_clients.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE clients (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            dataCrCivId TEXT UNIQUE,
            customerNumber TEXT,
            nameCustomer TEXT,
            surnameCustomer TEXT,
            gpcrNumber INTEGER,
            gpcrName TEXT,
            sexeCustomer TEXT,
            businessSector TEXT,
            homeLatitude REAL,
            homeLongitude REAL,
            busLatitude REAL,
            busLongitude REAL,
            datePriseHome INTEGER,
            datePriseBus INTEGER,
            phoneNumber TEXT,
            outstBalanceToBeRecovery REAL
          )
        ''');
        await db.execute('''
          CREATE TABLE login (
            loginId TEXT PRIMARY KEY,
            password TEXT,
            name TEXT
          )
        ''');
      },
    );
    return _db!;
  }

  Future<void> saveLoginData(
      String loginId, String password, String? name) async {
    final db = await database;
    await db.insert(
      'login',
      {
        'loginId': loginId,
        'password': password,
        'name': name,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> clearLoginData() async {
    final db = await database;
    await db.delete('login');
  }

  Future<void> deleteAllClients() async {
    final db = await database;
    await db.delete('clients');
  }

  Future<void> upsertClient(Client client) async {
    final db = await database;
    await db.insert(
      'clients',
      client.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Client>> fetchAllClients() async {
    /*final db = await database;
    final rows = await db.query(
      'clients',
      orderBy: 'nameCustomer ASC',
    );
    return rows.map((row) => Client.fromMap(row)).toList();*/

    return [
      Client(
        dataCrCivId: '001',
        customerNumber: 'C001',
        nameCustomer: 'John',
        surnameCustomer: 'Doe',
        gpcrNumber: 1001,
        gpcrName: 'GPCR001',
        sexeCustomer: 'M',
        businessSector: 'Technology',
        homeLatitude: 36.7372,
        homeLongitude: 3.0869,
        busLatitude: 36.7500,
        busLongitude: 3.0500,
        phoneNumber: '+213123456789',
      ),
      Client(
        dataCrCivId: '002',
        customerNumber: 'C002',
        nameCustomer: 'Jane',
        surnameCustomer: 'Smith',
        gpcrNumber: 1002,
        gpcrName: 'GPCR002',
        sexeCustomer: 'F',
        businessSector: 'Finance',
        homeLatitude: 36.7400,
        homeLongitude: 3.0900,
        busLatitude: 36.7520,
        busLongitude: 3.0600,
        phoneNumber: '+213123456790',
      ),
      Client(
        dataCrCivId: '003',
        customerNumber: 'C003',
        nameCustomer: 'Ahmed',
        surnameCustomer: 'Ben',
        gpcrNumber: 1003,
        gpcrName: 'GPCR003',
        sexeCustomer: 'M',
        businessSector: 'Retail',
        homeLatitude: 36.7350,
        homeLongitude: 3.0850,
        busLatitude: 36.7480,
        busLongitude: 3.0480,
        phoneNumber: '+213123456791',
      )
    ];
  }

  Future<Client?> fetchClientById(int id) async {
    final db = await database;
    final rows = await db.query('clients', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return Client.fromMap(rows.first);
  }

  Future<void> saveHomePoint(int id, double lat, double lon) async {
    final db = await database;
    await db.update(
      'clients',
      {
        'homeLatitude': lat,
        'homeLongitude': lon,
        'datePriseHome': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> saveBusinessPoint(int id, double lat, double lon) async {
    final db = await database;
    await db.update(
      'clients',
      {
        'busLatitude': lat,
        'busLongitude': lon,
        'datePriseBus': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<bool> synchronizeClientList(String loginId) async {
    final uri = Uri.parse('$_host/clients/$loginId');
    final response = await http.get(
      uri,
      headers: {
        'Authorization': 'Basic ${base64Encode(utf8.encode('$_user:$_pass'))}',
        'Accept': 'application/json',
      },
    );
    if (response.statusCode != 200) return false;
    final list = json.decode(response.body) as List<dynamic>;
    for (final item in list) {
      final dto = item as Map<String, dynamic>;
      final client = Client(
        dataCrCivId: dto['dataCrCivId'] as String? ?? '',
        customerNumber: dto['customerNumber'] as String? ?? '',
        nameCustomer: dto['nameCustomer'] as String? ?? '',
        surnameCustomer: dto['surnameCustomer'] as String? ?? '',
        gpcrNumber: dto['gpcrNumber'] as int? ?? 0,
        gpcrName: dto['gpcrName'] as String? ?? '',
        sexeCustomer: dto['sexeCustomer'] as String? ?? '',
        businessSector: dto['businessSector'] as String? ?? '',
        homeLatitude: dto['homeLatitude'] != null
            ? (dto['homeLatitude'] as num).toDouble()
            : null,
        homeLongitude: dto['homeLongitude'] != null
            ? (dto['homeLongitude'] as num).toDouble()
            : null,
        busLatitude: dto['busLatitude'] != null
            ? (dto['busLatitude'] as num).toDouble()
            : null,
        busLongitude: dto['busLongitude'] != null
            ? (dto['busLongitude'] as num).toDouble()
            : null,
        datePriseHome: dto['datePriseHome'] != null
            ? DateTime.parse(dto['datePriseHome'] as String)
            : null,
        datePriseBus: dto['datePriseBus'] != null
            ? DateTime.parse(dto['datePriseBus'] as String)
            : null,
        phoneNumber: dto['phoneNumber'] as String? ?? '',
        outstBalanceToBeRecovery: dto['outstBalanceToBeRecovery'] != null
            ? (dto['outstBalanceToBeRecovery'] as num).toDouble()
            : null,
      );
      await upsertClient(client);
    }
    return true;
  }

  Future<bool> uploadGeolocationChanges() async {
    final db = await database;
    final result = await db.query(
      'clients',
      where:
          'homeLatitude IS NOT NULL OR homeLongitude IS NOT NULL OR busLatitude IS NOT NULL OR busLongitude IS NOT NULL',
    );
    final list = result.map((row) => Client.fromMap(row)).toList();
    final uri = Uri.parse('$_host/clients/geolocation');
    final response = await http.put(
      uri,
      headers: {
        'Authorization': 'Basic ${base64Encode(utf8.encode('$_user:$_pass'))}',
        'Content-Type': 'application/json',
      },
      body: json.encode(list.map((c) => c.toMap()).toList()),
    );
    return response.statusCode == 200;
  }

  Future<void> uploadPendingData() async {
    final dir = await getApplicationDocumentsDirectory();
    final files = dir
        .listSync()
        .whereType<File>()
        .where((file) => file.path.contains('Data'))
        .toList();
    for (final file in files) {
      final uri = Uri.parse('$_host/Recover_prev_data/');
      final request = http.MultipartRequest('POST', uri)
        ..headers['Authorization'] =
            'Basic ${base64Encode(utf8.encode('$_user:$_pass'))}'
        ..files.add(await http.MultipartFile.fromPath('file', file.path));
      final response = await request.send();
      if (response.statusCode != 200) {
        throw Exception('Impossible d\'envoyer les données.');
      }
    }
  }
}
