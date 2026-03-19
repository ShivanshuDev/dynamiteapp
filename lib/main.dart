import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'Components/Dashboard.dart';
import 'Components/SplashScreen.dart';
import 'Providers/CreateNoteProviders.dart';
import 'Providers/FileProvider.dart';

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
      ],
      child: MaterialApp(
        title: 'studymaterial',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        home: SplashScreen(),
        // Define your routes here if you have any
        routes: {
          // Example route definitions
          '/dashboard': (context) => const Dashboard(),
          // Add other routes here
        },
      ),
    ),
  );
}

