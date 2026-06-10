class LoginInfo {
  final String loginId;
  final String password;
  final String? name;
  final bool firstConnect;

  LoginInfo({
    required this.loginId,
    required this.password,
    this.name,
    required this.firstConnect,
  });

  Map<String, dynamic> toMap() {
    return {
      'loginId': loginId,
      'password': password,
      'name': name,
      'firstConnect': firstConnect ? 1 : 0,
    };
  }

  factory LoginInfo.fromMap(Map<String, dynamic> map) {
    return LoginInfo(
      loginId: map['loginId'] as String,
      password: map['password'] as String,
      name: map['name'] as String?,
      firstConnect: (map['firstConnect'] as int) == 1,
    );
  }
}

class Client {
  final int? id;
  final String dataCrCivId;
  final String customerNumber;
  final String nameCustomer;
  final String surnameCustomer;
  final int gpcrNumber;
  final String gpcrName;
  final String sexeCustomer;
  final String businessSector;
  final double? homeLatitude;
  final double? homeLongitude;
  final double? busLatitude;
  final double? busLongitude;
  final DateTime? datePriseHome;
  final DateTime? datePriseBus;
  final String phoneNumber;
  final double? outstBalanceToBeRecovery;

  Client({
    this.id,
    required this.dataCrCivId,
    required this.customerNumber,
    required this.nameCustomer,
    required this.surnameCustomer,
    required this.gpcrNumber,
    required this.gpcrName,
    required this.sexeCustomer,
    required this.businessSector,
    this.homeLatitude,
    this.homeLongitude,
    this.busLatitude,
    this.busLongitude,
    this.datePriseHome,
    this.datePriseBus,
    required this.phoneNumber,
    this.outstBalanceToBeRecovery,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'dataCrCivId': dataCrCivId,
      'customerNumber': customerNumber,
      'nameCustomer': nameCustomer,
      'surnameCustomer': surnameCustomer,
      'gpcrNumber': gpcrNumber,
      'gpcrName': gpcrName,
      'sexeCustomer': sexeCustomer,
      'businessSector': businessSector,
      'homeLatitude': homeLatitude,
      'homeLongitude': homeLongitude,
      'busLatitude': busLatitude,
      'busLongitude': busLongitude,
      'datePriseHome': datePriseHome?.millisecondsSinceEpoch,
      'datePriseBus': datePriseBus?.millisecondsSinceEpoch,
      'phoneNumber': phoneNumber,
      'outstBalanceToBeRecovery': outstBalanceToBeRecovery,
    };
  }

  factory Client.fromMap(Map<String, dynamic> map) {
    return Client(
      id: map['id'] as int?,
      dataCrCivId: map['dataCrCivId'] as String,
      customerNumber: map['customerNumber'] as String,
      nameCustomer: map['nameCustomer'] as String,
      surnameCustomer: map['surnameCustomer'] as String,
      gpcrNumber: map['gpcrNumber'] as int,
      gpcrName: map['gpcrName'] as String,
      sexeCustomer: map['sexeCustomer'] as String,
      businessSector: map['businessSector'] as String,
      homeLatitude: map['homeLatitude'] as double?,
      homeLongitude: map['homeLongitude'] as double?,
      busLatitude: map['busLatitude'] as double?,
      busLongitude: map['busLongitude'] as double?,
      datePriseHome: map['datePriseHome'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['datePriseHome'] as int)
          : null,
      datePriseBus: map['datePriseBus'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['datePriseBus'] as int)
          : null,
      phoneNumber: map['phoneNumber'] as String,
      outstBalanceToBeRecovery:
          (map['outstBalanceToBeRecovery'] as num?)?.toDouble(),
    );
  }
}
