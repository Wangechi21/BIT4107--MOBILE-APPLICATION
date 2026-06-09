import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
    
      title: 'Hello Flutter App',
      theme: ThemeData(
     
        scaffoldBackgroundColor: Colors.blue[100],
        useMaterial3: true,
      ),
      home: const HelloFlutterPage(),
    );
  }
}

class HelloFlutterPage extends StatefulWidget {
  const HelloFlutterPage({super.key});

  @override
  State<HelloFlutterPage> createState() => _HelloFlutterPageState();
}

class _HelloFlutterPageState extends State<HelloFlutterPage> {
  // Button color starts as blue
  Color _buttonColor = Colors.blue;
  int _clickCount = 0;

  void _changeColor() {
    setState(() {
      _clickCount++;
      // Cycle through different colors
      switch (_clickCount % 5) {
        case 0:
          _buttonColor = Colors.blue;
          break;
        case 1:
          _buttonColor = Colors.red;
          break;
        case 2:
          _buttonColor = Colors.green;
          break;
        case 3:
          _buttonColor = Colors.orange;
          break;
        case 4:
          _buttonColor = Colors.purple;
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Welcome Page',
          style: TextStyle(
            // CHANGE 3: Font Size (AppBar title)
            fontSize: 22,
          ),
        ),
        backgroundColor: Colors.blue[800],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Removed the bird icon
            Text(
              'Hello Flutter!',
              style: TextStyle(
                // CHANGE 3: Font Size (Main text)
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.blue[900],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Welcome to Flutter Development',
              style: TextStyle(
                // CHANGE 3: Font Size (Subtitle)
                fontSize: 18,
                color: Colors.blue[700],
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _changeColor,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(200, 50),
                backgroundColor: _buttonColor,
              ),
              child: const Text(
                'Click Me',
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Click count: $_clickCount',
              style: TextStyle(
                fontSize: 16,
                color: Colors.blue[800],
              ),
            ),
          ],
        ),
      ),
    );
  }
}