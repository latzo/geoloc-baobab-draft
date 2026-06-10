import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/menu_screen.dart';
import 'screens/client_list_screen.dart';
import 'screens/client_detail_screen.dart';
import 'screens/map_picker_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GeolocApp());
}

class GeolocApp extends StatelessWidget {
  const GeolocApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Baobab Geoloc',
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: const Color(0xFFF4F5F2),
      ),
      initialRoute: LoginScreen.routeName,
      routes: {
        LoginScreen.routeName: (_) => const LoginScreen(),
        MenuScreen.routeName: (_) => const MenuScreen(),
        ClientListScreen.routeName: (_) => const ClientListScreen()
      },
      onGenerateRoute: (settings) {
        if (settings.name == ClientDetailScreen.routeName) {
          final args = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(
            builder: (_) =>
                ClientDetailScreen(clientId: args['clientId'] as int),
          );
        }
        if (settings.name == MapPickerScreen.routeName) {
          final args = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(
            builder: (_) => MapPickerScreen(
              clientId: args['clientId'] as int,
              mode: args['mode'] as MapMode,
            ),
          );
        }
        return null;
      },
    );
  }
}
