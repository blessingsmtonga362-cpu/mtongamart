import 'package:flutter/material.dart';
import 'features/authentication/presentation/providers/auth_provider.dart';
import 'landingscreen.dart';
import 'theme/app_theme.dart';
import 'features/authentication/presentation/widgets/mtonga_mart_logo.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const Home());
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final AuthProvider _authProvider = AuthProvider();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _authProvider,
      builder: (context, child) {
        if (_authProvider.isInitializing) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            themeMode: ThemeMode.light,
            home: Scaffold(
              backgroundColor: authBackground,
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const MtongaMartLogo(iconSize: 64, fontSize: 30),
                    const SizedBox(height: 20),
                    const CircularProgressIndicator(color: authGreen),
                  ],
                ),
              ),
            ),
          );
        }

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          themeMode: ThemeMode.light,
          home: Landingscreen(),
        );
      },
    );
  }
}
