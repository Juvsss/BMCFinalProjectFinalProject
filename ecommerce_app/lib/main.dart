import 'package:ecommerce_app/providers/cart_provider.dart';
import 'package:ecommerce_app/screens/auth_wrapper.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'package:google_fonts/google_fonts.dart';


const Color kDarkBackgroundColor = Color(0xFF121212);
const Color kPrimaryColor = Colors.cyanAccent;


void main() async {
  // Ensure Flutter is ready
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  // Preserve the splash screen
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Create an instance of the provider
  final cartProvider = CartProvider();
  // Start listening for auth changes to load/clear the cart
  cartProvider.initializeAuthListener();

  // Run the app with the CartProvider available to all widgets
  runApp(
    ChangeNotifierProvider.value(
      value: cartProvider,
      child: const MyApp(),
    ),
  );

  // Remove the splash screen after the app is initialized
  FlutterNativeSplash.remove();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'High-End Tech Gadgets Store',


      theme: ThemeData(
        // 1. Set the main color scheme for a dark theme
        colorScheme: ColorScheme.fromSeed(
          seedColor: kPrimaryColor,
          brightness: Brightness.dark,
          background: kDarkBackgroundColor,
          primary: kPrimaryColor,
          onPrimary: Colors.black, // Color for text/icons on top of the primary color
        ),
        useMaterial3: true,

        // 2. Set the default background color for all screens
        scaffoldBackgroundColor: kDarkBackgroundColor,

        // 3. Apply the "Lato" font to all text in the app
        textTheme: GoogleFonts.latoTextTheme(
          Theme.of(context).textTheme.apply(
            bodyColor: Colors.white70, // Default text color
            displayColor: Colors.white,  // Headline text color
          ),
        ),

        // 4. Global style for all ElevatedButton widgets
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kPrimaryColor, // Cyan background
            foregroundColor: Colors.black,   // Black text for contrast
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),

        // 5. Global style for all text input fields
        inputDecorationTheme: InputDecorationTheme(
          labelStyle: const TextStyle(color: Colors.white70),
          // Border when the field is not focused
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.white24),
          ),
          // Border when the field is focused
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: kPrimaryColor, width: 2.0),
          ),
          prefixIconColor: kPrimaryColor,
        ),

        // 6. Global style for all Card widgets
        cardTheme: CardThemeData(
          elevation: 2,
          // A slightly lighter grey for cards to stand out
          color: Colors.white.withOpacity(0.05),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          clipBehavior: Clip.antiAlias,
        ),

        // 7. Global style for the AppBar
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: kPrimaryColor,
          elevation: 0,
        ),
      ),
      // --- End of New Theme ---

      // The AuthWrapper will decide whether to show the LoginScreen or HomeScreen
      home: const AuthWrapper(),
    );
  }
}