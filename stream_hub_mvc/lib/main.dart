import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'controllers/auth_controller.dart';
import 'controllers/catalog_controller.dart';
import 'controllers/review_controller.dart';
import 'views/auth/login_view.dart';
import 'views/home/home_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController()),
        ChangeNotifierProvider(create: (_) => CatalogController()..initCatalog()),
        ChangeNotifierProvider(create: (_) => ReviewController()..initReviews()),
      ],
      child: const StreamHubApp(),
    ),
  );
}

class StreamHubApp extends StatelessWidget {
  const StreamHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = context.watch<AuthController>().currentUser;

    return MaterialApp(
      title: 'StreamHub MVC',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: currentUser == null ? const LoginView() : const HomeView(),
    );
  }
}