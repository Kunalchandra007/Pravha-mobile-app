import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'src/app.dart';
import 'src/services/api_client.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  final discoveredBaseUrl = await ApiClient.discoverBaseUrl();
  runApp(MultiProvider(providers: [
    Provider<ApiClient>(create: (_) => ApiClient(baseUrl: discoveredBaseUrl)),
  ], child: const PravhaApp()));
}

class PravhaApp extends StatelessWidget {
  const PravhaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const PravhaRootApp();
  }
}
