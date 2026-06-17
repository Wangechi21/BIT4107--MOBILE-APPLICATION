// lib/screens/reports_screen.dart

import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../services/network_service.dart';
import '../utils/app_theme.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final _db = DatabaseService();
  final _network = NetworkService();

  bool _loading = true;
  int _total = 0;
  Map<String, int> _byCourse = {};
  Map<String, int> _byYear = {};
  String? _lastSyncMessage;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _loading = true);
    final students = await _db.getAllStudents();
    final total = students.length;
    final Map<String, int> courses = {};
    final Map<String, int> years = {};
    for (final s in students) {
      courses[s.course] = (courses[s.course] ?? 0) + 1;
      years[s.year] = (years[s.year] ?? 0) + 1;
    }
    setState(() {
      _total = total;
      _byCourse = courses;
      _byYear = years;
      _loading = false;
    });
  }

  Future<void> _sync() async {
    setState(() {
      _lastSyncMessage = null;
      _loading = true;
    });
    final result = await _network.syncRemoteStudentsToLocal();
    if (!mounted) return;
    if (result['success'] == true) {
      _lastSyncMessage = 'Added ${result['added']} new students';
    } else {
      _lastSyncMessage = 'Sync failed: ${result['message']}';
    }
    await _loadStats();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadStats,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Reports',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
            const VGap(12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 16,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      width: 150,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Total Students',
                              style: TextStyle(color: AppTheme.textSecondary)),
                          const VGap(8),
                          Text(_loading ? '...' : '$_total',
                              style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.primary)),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: _loading ? null : _sync,
                      icon: const Icon(Icons.sync_rounded),
                      label: const Text('Sync Remote'),
                    ),
                  ],
                ),
              ),
            ),
            const VGap(16),
            if (_lastSyncMessage != null)
              Text(_lastSyncMessage!,
                  style: const TextStyle(color: AppTheme.textSecondary)),
            const VGap(12),
            const Text('Students by Course',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const VGap(8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: _loading
                    ? const SizedBox(
                        height: 60,
                        child: Center(child: CircularProgressIndicator()))
                    : Column(
                        children: _byCourse.entries
                            .map((e) => ListTile(
                                  dense: true,
                                  title: Text(e.key),
                                  trailing: Text(e.value.toString()),
                                ))
                            .toList(),
                      ),
              ),
            ),
            const VGap(16),
            const Text('Students by Year',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const VGap(8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: _loading
                    ? const SizedBox(
                        height: 60,
                        child: Center(child: CircularProgressIndicator()))
                    : Column(
                        children: _byYear.entries
                            .map((e) => ListTile(
                                  dense: true,
                                  title: Text(e.key),
                                  trailing: Text(e.value.toString()),
                                ))
                            .toList(),
                      ),
              ),
            ),
            const VGap(60),
          ],
        ),
      ),
    );
  }
}
