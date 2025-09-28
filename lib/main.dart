import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Core
import 'core/services/mistral_ai_service.dart';
import 'core/services/weather_service.dart';
import 'core/services/government_schemes_service.dart';
import 'core/services/language_service.dart';
import 'core/utils/app_colors.dart';
import 'l10n/app_localizations.dart';

// Features
import 'features/home/home_screen.dart';
import 'features/crop_ai/crop_ai_screen.dart';
import 'features/pest_detection/pest_detection_screen.dart';
import 'features/weather/weather_screen.dart';
import 'features/government_schemes/government_schemes_screen.dart';
import 'features/soil_health/soil_health_screen.dart';
import 'features/irrigation/irrigation_screen.dart';
import 'features/equipment/equipment_screen.dart';
import 'features/fertilizers/fertilizers_screen.dart';
import 'features/insecticides/insecticides_screen.dart';
import 'features/pesticides/pesticides_screen.dart';
import 'features/crop_recommendation/crop_recommendation_screen.dart';

class MyApp extends StatefulWidget {
  final String initialLanguage;

  const MyApp({super.key, required this.initialLanguage});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late Locale _locale;

  @override
  void initState() {
    super.initState();
    _locale = Locale(widget.initialLanguage);
  }

  void _changeLanguage(Locale newLocale) {
    setState(() {
      _locale = newLocale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CropAdvisor',
      debugShowCheckedModeBanner: false,
      locale: _locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: LanguageService.supportedLocales,
      theme: ThemeData(
        primarySwatch: AppColors.primarySwatch,
        primaryColor: AppColors.primaryColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryColor,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Poppins',
      ),
      home: MainNavigationScreen(onLanguageChanged: _changeLanguage),
      routes: {
        '/home': (context) => const HomeScreen(),
        '/crop-ai': (context) => const CropAIScreen(),
        '/pest-detection': (context) => const PestDetectionScreen(),
        '/crop-recommendation': (context) => const CropRecommendationScreen(),
        '/weather': (context) => const WeatherScreen(),
        '/government-schemes': (context) => const GovernmentSchemesScreen(),
        '/soil-health': (context) => const SoilHealthScreen(),
        '/irrigation': (context) => const IrrigationScreen(),
        '/equipment': (context) => const EquipmentScreen(),
        '/pesticides': (context) => const PesticidesScreen(),
        '/fertizilers': (context) => const FertilizersScreen(),
        '/insecticides': (context) => const InsecticidesScreen(),
      },
    );
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set default error handler
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.dumpErrorToConsole(details);
    debugPrint(details.stack.toString());
  };

  try {
    // Load environment variables
    debugPrint('Loading .env file...');
    
    try {
      // Look for .env in the root directory
      final envFile = File('${Directory.current.path}/.env');
      if (await envFile.exists()) {
        await dotenv.load(fileName: envFile.path);
        debugPrint('Successfully loaded .env file from: ${envFile.path}');
      } else {
        debugPrint('Warning: .env file not found at ${envFile.path}');
      }
      
      // Verify that required environment variables are loaded
      final openAIApiKey = dotenv.env['OPENAI_API_KEY'];
      if (openAIApiKey == null || openAIApiKey.isEmpty) {
        debugPrint('Warning: OPENAI_API_KEY is not set in .env file');
      } else {
        debugPrint('OPENAI_API_KEY is set');
      }
    } catch (e) {
      debugPrint('Error loading .env file: $e');
      // Continue with default values if .env loading fails
    }

    // Initialize services
    await _initializeServices();

    // Get saved language with fallback
    String savedLanguage;
    try {
      savedLanguage = LanguageService.getCurrentLanguage();
      debugPrint('Current language: $savedLanguage');
    } catch (e, stack) {
      debugPrint('Error getting saved language: $e\n$stack');
      savedLanguage = 'en'; // Fallback to English
    }

    runApp(
      MultiProvider(
        providers: [
          Provider<MistralAIService>(
            create: (_) => MistralAIService(),
          ),
          Provider<WeatherService>(
            create: (_) => WeatherService(),
          ),
          Provider<GovernmentSchemesService>(
            create: (_) => GovernmentSchemesService(),
          ),
        ],
        child: MyApp(initialLanguage: savedLanguage),
      ),
    );
  } catch (e, stack) {
    debugPrint('Error initializing app: $e\n$stack');
    runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 20),
                  const Text(
                    'App Initialization Error',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'An error occurred while starting the app. Please try again later.\n\nError: $e',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _initializeServices() async {
  // Initialize LanguageService
  await LanguageService.init();
  // Add any other service initializations here
}

class MainNavigationScreen extends StatefulWidget {
  final Function(Locale) onLanguageChanged;

  const MainNavigationScreen({
    super.key,
    required this.onLanguageChanged,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  List<Widget> get _screens => [
        HomeScreen(
            onLanguageChanged: widget.onLanguageChanged), // Pass the callback
        const CropAIScreen(),
        const PestDetectionScreen(),
        const WeatherScreen(),
        const GovernmentSchemesScreen(),
      ];

  void _onItemTapped(int index) {
    if (_currentIndex == index) return;

    setState(() {
      _currentIndex = index;
    });

    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        physics: const NeverScrollableScrollPhysics(),
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: _onItemTapped,
        selectedItemColor: AppColors.primaryColor,
        unselectedItemColor: AppColors.textSecondary,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home),
            label: localizations.home,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.psychology_outlined),
            activeIcon: const Icon(Icons.psychology),
            label: localizations.aiAssistant,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.bug_report_outlined),
            activeIcon: const Icon(Icons.bug_report),
            label: localizations.pestDetection,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.cloud_outlined),
            activeIcon: const Icon(Icons.cloud),
            label: localizations.weather,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.account_balance_outlined),
            activeIcon: const Icon(Icons.account_balance),
            label: localizations.schemes,
          ),
        ],
      ),
    );
  }
}
