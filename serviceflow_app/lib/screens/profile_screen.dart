import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          const SizedBox(height: 32),
          const CircleAvatar(
            radius: 50,
            backgroundColor: Colors.blue,
            child: Icon(Icons.person, size: 50, color: Colors.white),
          ),
          const SizedBox(height: 16),
          const Text(
            'Sarah Johnson',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const Text('Operations Manager'),
          const SizedBox(height: 32),
          const ListTile(
            leading: Icon(Icons.email),
            title: Text('sarah.johnson@company.com'),
          ),
          const ListTile(
            leading: Icon(Icons.business),
            title: Text('Operations Department'),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              // Logout
              Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              minimumSize: const Size(200, 48),
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}