@'
import 'package:flutter/material.dart';

class RequestsScreen extends StatelessWidget {
  const RequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Service Requests'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search requests...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildRequestItem('REQ-1245', 'Laptop repair needed', 'IT Support', 'High Priority'),
                _buildRequestItem('REQ-1244', 'Office cleaning service', 'Cleaning', 'Medium Priority'),
                _buildRequestItem('REQ-1243', 'AC maintenance required', 'Maintenance', 'Completed'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestItem(String id, String title, String category, String priority) {
    Color priorityColor;
    if (priority == 'High Priority') {
      priorityColor = Colors.red;
    } else if (priority == 'Medium Priority') {
      priorityColor = Colors.orange;
    } else {
      priorityColor = Colors.green;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(
          id,
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title),
            Text(category, style: const TextStyle(fontSize: 12)),
          ],
        ),
        trailing: Chip(
          label: Text(priority.split(' ')[0]),
          backgroundColor: priorityColor.withOpacity(0.1),
          labelStyle: TextStyle(color: priorityColor),
        ),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Viewing $id')),
          );
        },
      ),
    );
  }
}
'@ | Out-File -FilePath lib\screens\requests_screen.dart -Encoding UTF8