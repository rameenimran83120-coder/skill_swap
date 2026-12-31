import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import 'section_title.dart';

class CustomSkillSelector extends StatefulWidget {
  final String title;
  final String subtitle;
  final String addHint;
  final Set<String> selectedSkills;
  final Color activeColor;
  final VoidCallback onChanged;

  const CustomSkillSelector({
    super.key,
    required this.title,
    required this.subtitle,
    required this.addHint,
    required this.selectedSkills,
    required this.activeColor,
    required this.onChanged,
  });

  @override
  State<CustomSkillSelector> createState() => _CustomSkillSelectorState();
}

class _CustomSkillSelectorState extends State<CustomSkillSelector> {
  final _customController = TextEditingController();

  void _addCustomSkill() {
    final raw = _customController.text.trim();
    if (raw.isEmpty) return;

    final parts = raw
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty);

    for (final skill in parts) {
      final alreadyExists = widget.selectedSkills
          .any((s) => s.toLowerCase() == skill.toLowerCase());
      if (!alreadyExists) {
        widget.selectedSkills.add(skill);
      }
    }

    _customController.clear();
    widget.onChanged();
    setState(() {});
  }

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allOptions = <String>[
      ...suggestedSkillsCatalog,
      ...widget.selectedSkills.where(
        (s) => !suggestedSkillsCatalog
            .any((c) => c.toLowerCase() == s.toLowerCase()),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(widget.title),
        Text(
          widget.subtitle,
          style: const TextStyle(color: AppColors.textGrey, fontSize: 12),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _customController,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _addCustomSkill(),
                decoration: InputDecoration(
                  hintText: widget.addHint,
                  prefixIcon: Icon(
                    Icons.add_circle_outline_rounded,
                    color: widget.activeColor,
                    size: 20,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _addCustomSkill,
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.activeColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Add',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: allOptions.map((skill) {
            final isSelected = widget.selectedSkills.contains(skill);
            return FilterChip(
              label: Text(skill),
              selected: isSelected,
              selectedColor: widget.activeColor.withAlpha(35),
              checkmarkColor: widget.activeColor,
              labelStyle: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? widget.activeColor : AppColors.textDark,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: isSelected ? widget.activeColor : AppColors.border,
                ),
              ),
              onSelected: (v) {
                if (v) {
                  widget.selectedSkills.add(skill);
                } else {
                  widget.selectedSkills.remove(skill);
                }
                widget.onChanged();
                setState(() {});
              },
            );
          }).toList(),
        ),
      ],
    );
  }
}
