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
import '../widgets/skill_chip.dart';
import '../widgets/user_avatar.dart';
import 'login_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  final Student currentUser;
  final Future<void> Function() onProfileUpdated;
  final VoidCallback onOpenRequests;

  const ProfileScreen({
    super.key,
    required this.currentUser,
    required this.onProfileUpdated,
    required this.onOpenRequests,
  });

  Future<void> _openEditDialog(BuildContext context) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(student: currentUser),
      ),
    );
    if (updated == true) {
      await onProfileUpdated();
    }
  }

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: const Text('Log out?'), content: const Text('Are you sure you want to log out?'), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')), ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Log out'))]));
    if (confirmed != true) return;
    await DatabaseHelper.instance.logout();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Widget _infoBox(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.textDark,
          fontSize: 13.5,
          height: 1.45,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const AppBarGradient(),
        title: const Text('My Profile'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(tooltip: 'Settings', icon: const Icon(Icons.settings_outlined), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SettingsScreen(user: currentUser)))),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              tooltip: 'Edit Profile & Photo',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _openEditDialog(context),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Hero Card with Gradient Header Strip & Circle Photo
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.border),
                boxShadow: AppShadows.card,
              ),
              child: Column(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      Container(
                        height: 86,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.navy,
                              AppColors.primary,
                              AppColors.primaryLight
                            ],
                          ),
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(23),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -46,
                        child: GestureDetector(
                          onTap: () => _openEditDialog(context),
                          child: UserAvatar(student: currentUser, radius: 48),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 56),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 22),
                    child: Column(
                      children: [
                        Text(
                          currentUser.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          currentUser.email,
                          style: const TextStyle(
                            color: AppColors.primaryLight,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          currentUser.info,
                          style: const TextStyle(
                            color: AppColors.textGrey,
                            fontSize: 13,
                          ),
                        ),
                        if (currentUser.bio.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(
                            currentUser.bio,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.textBody,
                              fontSize: 13.5,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SectionTitle('Skills I Can Teach'),
            currentUser.teach.isEmpty
                ? const Text(
                    'No teaching skills added yet.',
                    style: TextStyle(color: AppColors.textGrey, fontSize: 13),
                  )
                : Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: currentUser.teach
                        .map((s) => SkillChip(label: s, isTeach: true))
                        .toList(),
                  ),
            if (currentUser.offerDetails.isNotEmpty) ...[
              const SectionTitle('What I Offer (Details)'),
              _infoBox(currentUser.offerDetails),
            ],
            const SectionTitle('Skills I Want to Learn'),
            currentUser.learn.isEmpty
                ? const Text(
                    'No learning skills added yet.',
                    style: TextStyle(color: AppColors.textGrey, fontSize: 13),
                  )
                : Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: currentUser.learn
                        .map((s) => SkillChip(label: s, isTeach: false))
                        .toList(),
                  ),
            if (currentUser.needDetails.isNotEmpty) ...[
              const SectionTitle('What I Need to Learn (Details)'),
              _infoBox(currentUser.needDetails),
            ],
            const SectionTitle('Availability'),
            _infoBox(currentUser.availability),
            const SizedBox(height: 28),
            CustomButton(
              text: 'Edit Profile, Photo & Skills',
              icon: Icons.edit_rounded,
              onPressed: () => _openEditDialog(context),
            ),
            const SizedBox(height: 12),
            CustomButton(
              text: 'Open Swaps & Chat',
              outlined: true,
              icon: Icons.forum_rounded,
              onPressed: onOpenRequests,
            ),
            const SizedBox(height: 12),
            CustomButton(
              text: 'Logout',
              outlined: true,
              color: AppColors.red,
              icon: Icons.logout_rounded,
              onPressed: () => _logout(context),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class EditProfileScreen extends StatefulWidget {
  final Student student;
  const EditProfileScreen({super.key, required this.student});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _department;
  late final TextEditingController _semester;
  late final TextEditingController _bio;
  late final TextEditingController _offerDetails;
  late final TextEditingController _needDetails;
  late String _availability;
  String? _profileImagePath;
  bool _clearProfileImage = false;
  late Set<String> _teach;
  late Set<String> _learn;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.student.name);
    _department = TextEditingController(text: widget.student.department);
    _semester = TextEditingController(text: widget.student.semester);
    _bio = TextEditingController(text: widget.student.bio);
    _offerDetails = TextEditingController(text: widget.student.offerDetails);
    _needDetails = TextEditingController(text: widget.student.needDetails);
    _availability = availabilityOptions.contains(widget.student.availability)
        ? widget.student.availability
        : availabilityOptions.first;
    _profileImagePath = widget.student.profileImagePath;
    _teach = widget.student.teach.toSet();
    _learn = widget.student.learn.toSet();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'This field is required' : null;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_teach.isEmpty || _learn.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('Select or add at least 1 skill to teach and 1 to learn.'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    final updated = widget.student.copyWith(
      name: _name.text.trim(),
      department: _department.text.trim(),
      semester: _semester.text.trim(),
      bio: _bio.text.trim(),
      offerDetails: _offerDetails.text.trim(),
      needDetails: _needDetails.text.trim(),
      availability: _availability,
      teach: _teach.toList(),
      learn: _learn.toList(),
      profileImagePath: _profileImagePath,
      clearProfileImage: _clearProfileImage,
    );

    await DatabaseHelper.instance.updateStudentProfile(updated);

    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile, photo, skills, and needs saved!'),
        backgroundColor: AppColors.green,
      ),
    );
    Navigator.pop(context, true);
  }

  @override
  void dispose() {
    _name.dispose();
    _department.dispose();
    _semester.dispose();
    _bio.dispose();
    _offerDetails.dispose();
    _needDetails.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(flexibleSpace: const AppBarGradient(), title: const Text('Edit Profile & Photo')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.border),
                  boxShadow: AppShadows.card,
                ),
                child: AvatarPickerWidget(
                  imagePath: _profileImagePath,
                  initials: widget.student.initials,
                  fallbackColor: widget.student.color,
                  onImageChanged: (path) => setState(() {
                    _profileImagePath = path;
                    _clearProfileImage = path == null;
                  }),
                ),
              ),
              const SizedBox(height: 18),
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
                    CustomTextField(
                      hint: 'Full Name',
                      icon: Icons.person_outline_rounded,
                      controller: _name,
                      maxLength: 50,
                      validator: _required,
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
                      hint: 'Bio (Optional)',
                      icon: Icons.edit_note_rounded,
                      controller: _bio,
                      maxLength: 300,
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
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
                      subtitle: 'Select suggested skills or type custom ones.',
                      addHint: 'Add custom skill you offer...',
                      selectedSkills: _teach,
                      activeColor: AppColors.green,
                      onChanged: () => setState(() {}),
                    ),
                    const SectionTitle('What I Offer (Detailed Description)'),
                    CustomTextField(
                      hint: 'Write everything you know and can teach...',
                      icon: Icons.volunteer_activism_outlined,
                      controller: _offerDetails,
                      maxLength: 300,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 8),
                    const Divider(),
                    CustomSkillSelector(
                      title: 'Skills I Want to Learn / Need *',
                      subtitle: 'Select suggested skills or type custom ones.',
                      addHint: 'Add custom skill you need...',
                      selectedSkills: _learn,
                      activeColor: AppColors.orange,
                      onChanged: () => setState(() {}),
                    ),
                    const SectionTitle('What I Need to Learn (Detailed Needs)'),
                    CustomTextField(
                      hint: 'Write all topics or skills you want to learn...',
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
                text: _isSaving ? 'Saving Changes...' : 'Save Changes',
                icon: Icons.check_circle_outline_rounded,
                onPressed: _isSaving ? null : _save,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
