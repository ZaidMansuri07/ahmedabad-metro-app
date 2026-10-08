import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_state.dart';
import 'colors.dart';
import 'splash.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const MetroAhmedabadApp());
}

class MetroAhmedabadApp extends StatelessWidget {
  const MetroAhmedabadApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: globalAppState,
      builder: (context, child) {
        return MaterialApp(
          title: 'Metro Ahmedabad',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            primaryColor: MetroColors.primaryOrange,
            scaffoldBackgroundColor: MetroColors.screenBg,
            fontFamily: 'Roboto',
            colorScheme: ColorScheme.fromSeed(
              seedColor: MetroColors.primaryOrange,
              primary: MetroColors.primaryOrange,
              secondary: MetroColors.ewBlue,
              surface: MetroColors.cardBg,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: MetroColors.primaryOrange,
              foregroundColor: Colors.white,
              elevation: 0,
              centerTitle: false,
              titleTextStyle: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
          ),
          home: const SplashScreen(),
        );
      },
    );
  }
}
