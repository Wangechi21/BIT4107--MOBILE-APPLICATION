// lib/screens/dashboard_screen.dart

import 'package:flutter/material.dart';
import '../models/student.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../utils/app_theme.dart';
import 'login_screen.dart';
import 'registration_screen.dart';
import 'student_detail_screen.dart';
import 'reports_screen.dart';
import '../services/network_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _dbService = DatabaseService();
  final _authService = AuthService();
  final _searchController = TextEditingController();

  List<Student> _students = [];
  List<Student> _filtered = [];
  bool _isLoading = true;
  int _currentIndex = 0; // Bottom nav index

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadStudents() async {
    setState(() => _isLoading = true);
    final all = await _dbService.getAllStudents();
    setState(() {
      _students = all;
      _filtered = all;
      _isLoading = false;
    });
  }

  void _onSearch(String query) {
    setState(() {
      _filtered = _students
          .where((s) =>
              s.name.toLowerCase().contains(query.toLowerCase()) ||
              s.regNumber.toLowerCase().contains(query.toLowerCase()) ||
              s.course.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Logout'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Logout')),
        ],
      ),
    );
    if (confirm == true) {
      await _authService.logout();
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Manager'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.sync_rounded),
            tooltip: 'Sync Remote',
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  title: const Text('Sync Remote Data'),
                  content: const Text(
                      'This will fetch demo student data from a public API and add any new entries into the local database. Continue?'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel')),
                    ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Sync')),
                  ],
                ),
              );
              if (confirm != true) return;

              setState(() => _isLoading = true);
              final result = await NetworkService().syncRemoteStudentsToLocal();
              await _loadStudents();
              setState(() => _isLoading = false);
              if (!mounted) return;
              final msg = result['success'] == true
                  ? 'Sync complete: added ${result['added']} students'
                  : 'Sync failed: ${result['message']}';
              messenger.showSnackBar(SnackBar(content: Text(msg)));
            },
          ),
          IconButton(
              icon: const Icon(Icons.logout_rounded),
              tooltip: 'Logout',
              onPressed: _logout),
        ],
      ),
      body: SafeArea(
        child: SizedBox.expand(
          child: IndexedStack(
            index: _currentIndex,
            children: [
              _HomeTab(
                students: _students,
                filtered: _filtered,
                isLoading: _isLoading,
                searchController: _searchController,
                onSearch: _onSearch,
                onRefresh: _loadStudents,
              ),
              _StudentsListTab(
                students: _filtered,
                isLoading: _isLoading,
                searchController: _searchController,
                onSearch: _onSearch,
                onRefresh: _loadStudents,
              ),
              const ReportsScreen(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline_rounded),
            selectedIcon: Icon(Icons.people_rounded),
            label: 'Students',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Reports',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.of(context).push<bool>(
            MaterialPageRoute(builder: (_) => const RegistrationScreen()),
          );
          if (result == true) _loadStudents();
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Student'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
      ),
    );
  }
}

// ── Home Tab ────────────────────────────────────────────────────────

class _HomeTab extends StatelessWidget {
  final List<Student> students;
  final List<Student> filtered;
  final bool isLoading;
  final TextEditingController searchController;
  final ValueChanged<String> onSearch;
  final VoidCallback onRefresh;

  const _HomeTab({
    required this.students,
    required this.filtered,
    required this.isLoading,
    required this.searchController,
    required this.onSearch,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    // Course breakdown
    final Map<String, int> courseCounts = {};
    for (final s in students) {
      courseCounts[s.course] = (courseCounts[s.course] ?? 0) + 1;
    }

    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final cards = [
                  _StatCard(
                    label: 'Total Students',
                    value: students.length.toString(),
                    icon: Icons.people_rounded,
                    color: AppTheme.primary,
                  ),
                  _StatCard(
                    label: 'Courses',
                    value: courseCounts.keys.length.toString(),
                    icon: Icons.book_rounded,
                    color: AppTheme.accent,
                  ),
                ];

                if (constraints.maxWidth < 360) {
                  return Column(
                    children: [
                      cards[0],
                      const VGap(12),
                      cards[1],
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(child: cards[0]),
                    const HGap(12),
                    Expanded(child: cards[1]),
                  ],
                );
              },
            ),
            const VGap(24),

            // Recent students
            const Text(
              'Recent Students',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const VGap(12),

            if (isLoading)
              const Center(child: CircularProgressIndicator())
            else if (students.isEmpty)
              _EmptyState(onAdd: () async {
                final result = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(builder: (_) => const RegistrationScreen()),
                );
                if (result == true) onRefresh();
              })
            else
              ...students.take(5).map((s) => _StudentCard(
                    student: s,
                    onRefresh: onRefresh,
                  )),

            if (students.length > 5) ...[
              const VGap(8),
              Center(
                child: Text(
                  '+${students.length - 5} more — see Students tab',
                  style: const TextStyle(color: AppTheme.textSecondary),
                ),
              ),
            ],
            const VGap(80), // FAB clearance
          ],
        ),
      ),
    );
  }
}

// ── Students List Tab ────────────────────────────────────────────────

class _StudentsListTab extends StatelessWidget {
  final List<Student> students;
  final bool isLoading;
  final TextEditingController searchController;
  final ValueChanged<String> onSearch;
  final VoidCallback onRefresh;

  const _StudentsListTab({
    required this.students,
    required this.isLoading,
    required this.searchController,
    required this.onSearch,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: TextField(
            controller: searchController,
            onChanged: onSearch,
            decoration: const InputDecoration(
              hintText: 'Search by name, reg no., or course…',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
        ),
        Expanded(
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : students.isEmpty
                  ? _EmptyState(onAdd: () async {
                      final result = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                            builder: (_) => const RegistrationScreen()),
                      );
                      if (result == true) onRefresh();
                    })
                  : RefreshIndicator(
                      onRefresh: () async => onRefresh(),
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                        itemCount: students.length,
                        separatorBuilder: (_, __) => const VGap(10),
                        itemBuilder: (_, i) => _StudentCard(
                          student: students[i],
                          onRefresh: onRefresh,
                        ),
                      ),
                    ),
        ),
      ],
    );
  }
}

// ── Reusable sub-widgets ─────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const HGap(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: color)),
                  Text(label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 12, color: AppTheme.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StudentCard extends StatelessWidget {
  final Student student;
  final VoidCallback onRefresh;

  const _StudentCard({required this.student, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: AppTheme.primary,
          radius: 24,
          child: Text(
            student.name.isNotEmpty ? student.name[0].toUpperCase() : '?',
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18),
          ),
        ),
        title: Text(
          student.name,
          style: const TextStyle(
              fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(student.regNumber,
                style: const TextStyle(color: AppTheme.textSecondary)),
            const VGap(2),
            Text(student.course,
                style: const TextStyle(
                    fontSize: 12, color: AppTheme.textSecondary)),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppTheme.accent.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            student.year.replaceAll('Year ', 'Y'),
            style: const TextStyle(
                color: AppTheme.accent,
                fontWeight: FontWeight.w600,
                fontSize: 12),
          ),
        ),
        onTap: () async {
          final result = await Navigator.of(context).push<bool>(
            MaterialPageRoute(
                builder: (_) => StudentDetailScreen(student: student)),
          );
          if (result == true) onRefresh();
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline_rounded,
                size: 80, color: AppTheme.textSecondary.withOpacity(0.4)),
            const VGap(16),
            const Text(
              'No students yet',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary),
            ),
            const VGap(8),
            const Text(
              'Tap the + button to add your first student',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
