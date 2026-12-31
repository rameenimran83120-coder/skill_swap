import 'dart:math';
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bar_gradient.dart';
import '../widgets/avatar_picker_widget.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_dropdown.dart';
import '../widgets/custom_skill_selector.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/section_title.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  final _department = TextEditingController();
  final _semester = TextEditingController();
  final _bio = TextEditingController();
  final _offerDetails = TextEditingController();
  final _needDetails = TextEditingController();

  String _availability = availabilityOptions.first;
  String? _profileImagePath;
  final Set<String> _teach = {};
  final Set<String> _learn = {};
  bool _isSaving = false;

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'This field is required' : null;

  String? _validateEmail(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email is required';
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(v.trim())) return 'Enter a valid email address';
    return null;
  }

  String? _validatePassword(String? v) {
    if (v == null || v.isEmpty) return 'Password is required';
    if (!RegExp(r'^(?=.*[A-Za-z])(?=.*\d)(?=.*[^A-Za-z\d]).{8,}$').hasMatch(v)) return 'Use 8+ characters with a letter, number and symbol';
    return null;
  }

  String? _validateConfirmPassword(String? v) {
    if (v == null || v.isEmpty) return 'Please confirm your password';
    if (v != _password.text) return 'Passwords do not match';
    return null;
  }

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;

    if (_teach.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Select or add at least 1 skill you can teach')),
      );
      return;
    }
    if (_learn.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Select or add at least 1 skill you want to learn')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final randomColor =
        avatarColorValues[Random().nextInt(avatarColorValues.length)];

    final newStudent = Student(
      name: _name.text.trim(),
      email: _email.text.trim().toLowerCase(),
      password: _password.text,
      department: _department.text.trim(),
      semester: _semester.text.trim(),
      bio: _bio.text.trim(),
      offerDetails: _offerDetails.text.trim(),
      needDetails: _needDetails.text.trim(),
      availability: _availability,
      teach: _teach.toList(),
      learn: _learn.toList(),
      colorValue: randomColor,
      profileImagePath: _profileImagePath,
    );

    final created = await DatabaseHelper.instance.registerStudent(newStudent);

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (created == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('An account with this email already exists.'),
          backgroundColor: AppColors.red,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
            'Account created and saved! Sign in with your email and password.'),
        backgroundColor: AppColors.green,
      ),
    );
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    _department.dispose();
    _semester.dispose();
    _bio.dispose();
    _offerDetails.dispose();
    _needDetails.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final initials = _name.text.trim().isNotEmpty
        ? _name.text
            .trim()
            .split(RegExp(r'\s+'))
            .where((w) => w.isNotEmpty)
            .map((w) => w[0].toUpperCase())
            .take(2)
            .join()
        : 'ST';

    return Scaffold(
      appBar: AppBar(flexibleSpace: const AppBarGradient(), title: const Text('Create Student Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Photo Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.border),
                  boxShadow: AppShadows.card,
                ),
                child: AvatarPickerWidget(
                  imagePath: _profileImagePath,
                  initials: initials,
                  fallbackColor: AppColors.primaryLight,
                  onImageChanged: (path) =>
                      setState(() => _profileImagePath = path),
                ),
              ),
              const SizedBox(height: 18),

              // Account & Academic Details Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.border),
                  boxShadow: AppShadows.card,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Account & Academic Info',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 14),
                    CustomTextField(
                      hint: 'Full Name (e.g., Aman Fatima)',
                      icon: Icons.person_outline_rounded,
                      controller: _name,
                      maxLength: 50,
                      validator: _required,
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      hint: 'Email Address',
                      icon: Icons.email_outlined,
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      validator: _validateEmail,
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      hint: 'Password (8+ chars, letter, number & symbol)',
                      icon: Icons.lock_outline_rounded,
                      controller: _password,
                      isPassword: true,
                      validator: _validatePassword,
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      hint: 'Confirm Password',
                      icon: Icons.lock_reset_rounded,
                      controller: _confirmPassword,
                      isPassword: true,
                      validator: _validateConfirmPassword,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(initialValue: const ['BS IT','BS Computer Science','BS Software Engineering','BS Artificial Intelligence','BS Cyber Security','BBA'].contains(_department.text) ? _department.text : null, decoration: const InputDecoration(labelText: 'Department', prefixIcon: Icon(Icons.apartment_outlined)), items: const ['BS IT','BS Computer Science','BS Software Engineering','BS Artificial Intelligence','BS Cyber Security','BBA'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), validator: (v) => v == null ? 'Select a department' : null, onChanged: (v) => setState(() => _department.text = v ?? '')),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(initialValue: const ['1st Semester','2nd Semester','3rd Semester','4th Semester','5th Semester','6th Semester','7th Semester','8th Semester'].contains(_semester.text) ? _semester.text : null, decoration: const InputDecoration(labelText: 'Semester', prefixIcon: Icon(Icons.school_outlined)), items: const ['1st Semester','2nd Semester','3rd Semester','4th Semester','5th Semester','6th Semester','7th Semester','8th Semester'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), validator: (v) => v == null ? 'Select a semester' : null, onChanged: (v) => setState(() => _semester.text = v ?? '')),
                    const SizedBox(height: 14),
                    CustomDropdown(
                      label: 'Preferred Availability',
                      value: _availability,
                      items: availabilityOptions,
                      onChanged: (v) => setState(() => _availability = v),
                    ),
                    const SizedBox(height: 14),
                    CustomTextField(
                      hint: 'Short Bio (Optional)',
                      icon: Icons.edit_note_rounded,
                      controller: _bio,
                      maxLength: 300,
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Skills Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.border),
                  boxShadow: AppShadows.card,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomSkillSelector(
                      title: 'Skills I Can Teach / Offer *',
                      subtitle:
                          'Tap a suggested skill or type any custom skill not listed below.',
                      addHint:
                          'Type any skill you offer (e.g., AutoCAD, Guitar)...',
                      selectedSkills: _teach,
                      activeColor: AppColors.green,
                      onChanged: () => setState(() {}),
                    ),
                    const SectionTitle('What I Can Offer (Detailed Description)'),
                    CustomTextField(
                      hint:
                          'Describe everything you know and can help peers with...',
                      icon: Icons.volunteer_activism_outlined,
                      controller: _offerDetails,
                      maxLength: 300,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 8),
                    const Divider(),
                    CustomSkillSelector(
                      title: 'Skills I Want to Learn / Need *',
                      subtitle:
                          'Tap a suggested skill or add any custom skill you want to learn.',
                      addHint:
                          'Type any skill you need (e.g., IELTS, Figma)...',
                      selectedSkills: _learn,
                      activeColor: AppColors.orange,
                      onChanged: () => setState(() {}),
                    ),
                    const SectionTitle('What I Want to Learn (Detailed Needs)'),
                    CustomTextField(
                      hint:
                          'Write all your learning goals, topics, or specific help you need...',
                      icon: Icons.lightbulb_outline_rounded,
                      controller: _needDetails,
                      maxLength: 300,
                      maxLines: 3,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
              CustomButton(
                text: _isSaving ? 'Creating Account...' : 'Create Account',
                icon: Icons.check_circle_outline_rounded,
                onPressed: _isSaving ? null : _signUp,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
