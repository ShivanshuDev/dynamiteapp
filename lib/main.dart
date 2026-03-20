import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'Components/Dashboard.dart';
import 'Components/SplashScreen.dart';
import 'Providers/CreateNoteProviders.dart';
import 'Providers/FileProvider.dart';
import 'Providers/ThemeProvider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => FileProvider(), // Initialize FileProvider
        ),
        ChangeNotifierProvider(
          create: (context) => NoteProvider(), // Initialize NoteProvider
        ),
        ChangeNotifierProvider(
          create: (context) => ThemeProvider(),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'studymaterial',
            debugShowCheckedModeBanner: false,
            themeMode: themeProvider.themeMode,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.light),
              useMaterial3: true,
            ),
            darkTheme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.dark),
              useMaterial3: true,
            ),
            home: SplashScreen(),
            routes: {
              '/dashboard': (context) => const Dashboard(),
            },
          );
        },
      ),
    ),
  );
}

