import 'package:flutter/material.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerts'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildAlertItem(
            'Request #1042 Updated',
            'Your HVAC maintenance request has been assigned',
            '2 hours ago',
          ),
          _buildAlertItem(
            'Scheduled Maintenance',
            'Elevator B offline for maintenance on June 5',
            '5 hours ago',
          ),
          _buildAlertItem(
            'Request #1038 Resolved',
            'Lighting issue in Conference Room 3 resolved',
            'Yesterday',
          ),
        ],
      ),
    );
  }

  Widget _buildAlertItem(String title, String message, String time) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const Icon(Icons.notifications, color: Colors.blue),
        title: Text(title),
        subtitle: Text(message),
        trailing: Text(
          time,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ),
    );
  }
}

