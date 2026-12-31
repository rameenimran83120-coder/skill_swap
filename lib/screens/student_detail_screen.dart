import 'package:flutter/material.dart';
import '../models/models.dart';
import '../database/database_helper.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bar_gradient.dart';
import '../widgets/custom_button.dart';
import '../widgets/section_title.dart';
import '../widgets/skill_chip.dart';
import '../widgets/user_avatar.dart';
import 'send_request_screen.dart';

class StudentDetailScreen extends StatelessWidget {
  final Student currentUser;
  final Student student;

  const StudentDetailScreen({
    super.key,
    required this.currentUser,
    required this.student,
  });

  Widget _infoBox(String text, {IconData? icon}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: AppColors.primaryLight),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppColors.textDark,
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMutual = student.isMutualMatchWith(currentUser);

    return Scaffold(
      appBar: AppBar(flexibleSpace: const AppBarGradient(), title: const Text('Student Profile'), actions: [PopupMenuButton<String>(onSelected: (v) async {
        if (currentUser.id == null || student.id == null) return;
        if (v == 'block') { final yes = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: const Text('Block student?'), content: const Text('This student will no longer appear in your Explore list.'), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')), TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Block'))])); if (yes == true) { await DatabaseHelper.instance.blockStudent(currentUser.id!, student.id!); if (context.mounted) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Student blocked.'))); Navigator.pop(context); } } }
        if (v == 'report') {
          if (!context.mounted) return;
          final reason = TextEditingController();
          final yes = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Report student'),
              content: TextField(
                controller: reason,
                maxLength: 300,
                decoration: const InputDecoration(labelText: 'Reason for report'),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                ElevatedButton(onPressed: () => Navigator.pop(ctx, reason.text.trim().isNotEmpty), child: const Text('Submit')),
              ],
            ),
          );
          if (yes == true) {
            await DatabaseHelper.instance.reportStudent(currentUser.id!, student.id!, reason.text);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Report submitted for local review.')),
              );
            }
          }
          reason.dispose();
        }
      }, itemBuilder: (_) => const [PopupMenuItem(value: 'report', child: Text('Report student')), PopupMenuItem(value: 'block', child: Text('Block student'))])]),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Hero Card with Gradient Header Strip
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
                        height: 82,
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
                        bottom: -44,
                        child: UserAvatar(student: student, radius: 46),
                      ),
                    ],
                  ),
                  const SizedBox(height: 54),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 22),
                    child: Column(
                      children: [
                        Text(
                          student.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          student.info,
                          style: const TextStyle(
                            color: AppColors.textGrey,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (isMutual) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.cardTint,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Mutual Skill Match',
                              style: TextStyle(
                                color: AppColors.primaryLight,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                        if (student.bio.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(
                            student.bio,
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

            const SectionTitle('Skills They Can Teach'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: student.teach
                  .map((s) => SkillChip(label: s, isTeach: true))
                  .toList(),
            ),
            if (student.offerDetails.isNotEmpty) ...[
              const SectionTitle('Detailed Offers & Expertise'),
              _infoBox(student.offerDetails,
                  icon: Icons.volunteer_activism_outlined),
            ],
            const SectionTitle('Skills They Want to Learn'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: student.learn
                  .map((s) => SkillChip(label: s, isTeach: false))
                  .toList(),
            ),
            if (student.needDetails.isNotEmpty) ...[
              const SectionTitle('Detailed Learning Needs'),
              _infoBox(student.needDetails,
                  icon: Icons.lightbulb_outline_rounded),
            ],
            const SectionTitle('Preferred Availability'),
            _infoBox(student.availability, icon: Icons.schedule_rounded),
            const SizedBox(height: 28),
            CustomButton(
              text: 'Send Request & Start Chat',
              icon: Icons.chat_rounded,
              onPressed: () {
                if (currentUser.teach.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                          'Add at least one skill you can teach in your profile first.'),
                    ),
                  );
                  return;
                }
                if (student.teach.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                          'This student has not listed skills to teach yet.'),
                    ),
                  );
                  return;
                }
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SendRequestScreen(
                      currentUser: currentUser,
                      student: student,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
