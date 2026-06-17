// lib/screens/registration_screen.dart

import 'package:flutter/material.dart';
import '../models/student.dart';
import '../services/database_service.dart';
import '../utils/app_theme.dart';

class RegistrationScreen extends StatefulWidget {
  final Student? studentToEdit; // null = new student, non-null = edit mode

  const RegistrationScreen({super.key, this.studentToEdit});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dbService = DatabaseService();

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _regController;
  late final TextEditingController _courseController;

  String _selectedYear = 'Year 1';
  bool _isLoading = false;

  final List<String> _years = [
    'Year 1',
    'Year 2',
    'Year 3',
    'Year 4',
    'Postgraduate',
  ];

  bool get _isEditMode => widget.studentToEdit != null;

  @override
  void initState() {
    super.initState();
    final s = widget.studentToEdit;
    _nameController = TextEditingController(text: s?.name ?? '');
    _emailController = TextEditingController(text: s?.email ?? '');
    _regController = TextEditingController(text: s?.regNumber ?? '');
    _courseController = TextEditingController(text: s?.course ?? '');
    if (s != null && _years.contains(s.year)) {
      _selectedYear = s.year;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _regController.dispose();
    _courseController.dispose();
    super.dispose();
  }

  Future<void> _saveStudent() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      if (_isEditMode) {
        // UPDATE existing record
        final updated = widget.studentToEdit!.copyWith(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          regNumber: _regController.text.trim(),
          course: _courseController.text.trim(),
          year: _selectedYear,
        );
        await _dbService.updateStudent(updated);
        _showSnack('Student updated successfully!', success: true);
      } else {
        // INSERT new record
        final student = Student(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          regNumber: _regController.text.trim(),
          course: _courseController.text.trim(),
          year: _selectedYear,
        );
        await _dbService.insertStudent(student);
        _showSnack('Student registered successfully!', success: true);
        _clearForm();
      }
      if (mounted) Navigator.of(context).pop(true); // signal refresh
    } catch (e) {
      _showSnack('Error: ${e.toString()}', success: false);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _clearForm() {
    _nameController.clear();
    _emailController.clear();
    _regController.clear();
    _courseController.clear();
    setState(() => _selectedYear = 'Year 1');
  }

  void _showSnack(String message, {required bool success}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success ? AppTheme.accent : AppTheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Student' : 'Register Student'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Section header
              _SectionHeader(
                icon: Icons.person_add_alt_1_rounded,
                title: _isEditMode
                    ? 'Update Student Details'
                    : 'New Student Details',
              ),
              const VGap(20),

              // Full Name
              _buildField(
                controller: _nameController,
                label: 'Full Name',
                icon: Icons.person_outline_rounded,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Name is required' : null,
              ),
              const VGap(16),

              // Email
              _buildField(
                controller: _emailController,
                label: 'Email Address',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Email is required';
                  if (!v.contains('@')) return 'Enter a valid email';
                  return null;
                },
              ),
              const VGap(16),

              // Registration Number
              _buildField(
                controller: _regController,
                label: 'Registration Number',
                icon: Icons.badge_outlined,
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Registration number is required'
                    : null,
              ),
              const VGap(16),

              // Course
              _buildField(
                controller: _courseController,
                label: 'Course / Programme',
                icon: Icons.book_outlined,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Course is required' : null,
              ),
              const VGap(16),

              // Year of Study (Dropdown)
              DropdownButtonFormField<String>(
                value: _selectedYear,
                decoration: const InputDecoration(
                  labelText: 'Year of Study',
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                ),
                items: _years
                    .map((y) => DropdownMenuItem(value: y, child: Text(y)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedYear = v!),
              ),
              const VGap(32),

              // Save button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _saveStudent,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5, color: Colors.white),
                        )
                      : const Icon(Icons.save_rounded),
                  label:
                      Text(_isEditMode ? 'Update Student' : 'Register Student'),
                ),
              ),
              const VGap(12),

              // Clear button (only for new records)
              if (!_isEditMode)
                OutlinedButton.icon(
                  onPressed: _clearForm,
                  icon: const Icon(Icons.clear_rounded),
                  label: const Text('Clear Form'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 52),
                    side: const BorderSide(color: AppTheme.primary),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
      ),
      validator: validator,
    );
  }
}

// ── Helper Widgets ─────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  const _SectionHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppTheme.primary, size: 22),
        ),
        const HGap(12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }
}
