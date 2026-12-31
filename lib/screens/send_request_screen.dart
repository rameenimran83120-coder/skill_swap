import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bar_gradient.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_dropdown.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/section_title.dart';
import '../widgets/user_avatar.dart';
import 'chat_screen.dart';

class SendRequestScreen extends StatefulWidget {
  final Student currentUser;
  final Student student;

  const SendRequestScreen({
    super.key,
    required this.currentUser,
    required this.student,
  });

  @override
  State<SendRequestScreen> createState() => _SendRequestScreenState();
}

class _SendRequestScreenState extends State<SendRequestScreen> {
  final _message = TextEditingController(
    text: 'Hi! Would you like to swap skills with me?',
  );
  DateTime _sessionDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _sessionTime = const TimeOfDay(hour: 18, minute: 0);
  late String _teach;
  late String _learn;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _teach = widget.currentUser.teach.isNotEmpty
        ? widget.currentUser.teach.first
        : '';
    _learn = widget.student.teach.isNotEmpty
        ? widget.student.teach.first
        : '';
  }

  Future<void> _send() async {
    setState(() => _isSending = true);

    final createdRequest = await DatabaseHelper.instance.createSwapRequest(
      sender: widget.currentUser,
      receiver: widget.student,
      teachSkill: _teach,
      learnSkill: _learn,
      preferredTime: '${_sessionDate.day.toString().padLeft(2, '0')}/${_sessionDate.month.toString().padLeft(2, '0')}/${_sessionDate.year} at ${_sessionTime.format(context)}',
      message: _message.text,
    );

    if (!mounted) return;
    setState(() => _isSending = false);

    if (createdRequest != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Swap request sent! Opening chat room...'),
          backgroundColor: AppColors.green,
        ),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ChatScreen(
            currentUser: widget.currentUser,
            request: createdRequest,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.student;
    return Scaffold(
      appBar: AppBar(flexibleSpace: const AppBarGradient(), title: const Text('Propose Skill Swap')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
                boxShadow: AppShadows.card,
              ),
              child: Row(
                children: [
                  UserAvatar(student: s, radius: 28),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          s.info,
                          style: const TextStyle(
                            color: AppColors.textGrey,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
                boxShadow: AppShadows.card,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomDropdown(
                    label: 'Skill You Will Teach',
                    value: _teach,
                    items: widget.currentUser.teach,
                    onChanged: (v) => setState(() => _teach = v),
                  ),
                  const SizedBox(height: 16),
                  CustomDropdown(
                    label:
                        'Skill You Want to Learn from ${s.name.split(' ').first}',
                    value: _learn,
                    items: s.teach,
                    onChanged: (v) => setState(() => _learn = v),
                  ),
                  const SizedBox(height: 16),
                  const SectionTitle('Choose Actual Session Date & Time'),
                  Card(child: Column(children: [
                    ListTile(leading: const Icon(Icons.calendar_month), title: const Text('Session date'), subtitle: Text('${_sessionDate.day}/${_sessionDate.month}/${_sessionDate.year}'), onTap: () async { final picked = await showDatePicker(context: context, initialDate: _sessionDate, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365))); if (picked != null) setState(() => _sessionDate = picked); }),
                    ListTile(leading: const Icon(Icons.access_time), title: const Text('Session time'), subtitle: Text(_sessionTime.format(context)), onTap: () async { final picked = await showTimePicker(context: context, initialTime: _sessionTime); if (picked != null) setState(() => _sessionTime = picked); }),
                  ])),
                  const SectionTitle('First Chat Message'),
                  CustomTextField(
                    hint: 'Introduce yourself and your learning goals...',
                    icon: Icons.chat_bubble_outline_rounded,
                    controller: _message,
                    maxLength: 1000,
                    maxLines: 3,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: _isSending ? 'Sending...' : 'Send Request & Open Chat',
              icon: Icons.send_rounded,
              onPressed: _isSending ? null : _send,
            ),
          ],
        ),
      ),
    );
  }
}
