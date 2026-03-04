import 'package:flutter/material.dart';
import 'pages/login_page.dart';

void main() {
  runApp(NagishIndiaApp());
}

class NagishIndiaApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nagish India',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: LoginPage(),
      routes: {
        '/login': (context) => LoginPage(),
        // Add other routes here if needed
      },
      debugShowCheckedModeBanner: false,
    );
  }
}
