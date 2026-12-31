import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bar_gradient.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/student_card.dart';
import 'student_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  final Student currentUser;
  final List<Student> peers;
  final Future<void> Function() onRefresh;

  const ExploreScreen({
    super.key,
    required this.currentUser,
    required this.peers,
    required this.onRefresh,
  });

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  static const _filters = ['All Peers', 'Mutual Matches', 'Skill Overlap'];
  String _query = '';
  int _filter = 0;

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final filteredList = widget.peers.where((s) {
      final allSkills = [...s.teach, ...s.learn];
      final matchesSearch = q.isEmpty ||
          s.name.toLowerCase().contains(q) ||
          s.department.toLowerCase().contains(q) ||
          s.offerDetails.toLowerCase().contains(q) ||
          s.needDetails.toLowerCase().contains(q) ||
          allSkills.any((k) => k.toLowerCase().contains(q));

      final matchesFilter = _filter == 0 ||
          (_filter == 1 && s.isMutualMatchWith(widget.currentUser)) ||
          (_filter == 2 && s.hasSkillOverlapWith(widget.currentUser));

      return matchesSearch && matchesFilter;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const AppBarGradient(),
        title: const Text('Explore Students'),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.background,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
            child: Column(
              children: [
                CustomTextField(
                  hint: 'Search name, custom skill, offer, or need...',
                  icon: Icons.search_rounded,
                  onChanged: (v) => setState(() => _query = v),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _filters.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) => ChoiceChip(
                      label: Text(_filters[i]),
                      selected: _filter == i,
                      selectedColor: AppColors.primaryLight,
                      backgroundColor: AppColors.background,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color:
                            _filter == i ? Colors.white : AppColors.textDark,
                      ),
                      showCheckmark: false,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: _filter == i
                              ? AppColors.primaryLight
                              : AppColors.border,
                        ),
                      ),
                      onSelected: (_) => setState(() => _filter = i),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: RefreshIndicator(
              onRefresh: widget.onRefresh,
              child: filteredList.isEmpty
                  ? ListView(
                      children: [
                        const SizedBox(height: 40),
                        EmptyStateWidget(
                          icon: Icons.search_off_rounded,
                          title: widget.peers.isEmpty
                              ? 'No Registered Peers Yet'
                              : 'No Matching Students Found',
                          subtitle: widget.peers.isEmpty
                              ? 'Register additional student accounts on this device to discover peers here.'
                              : 'Try clearing your search query or switching the active filter.',
                        ),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: filteredList.length,
                      itemBuilder: (_, index) {
                        final peer = filteredList[index];
                        return StudentCard(
                          student: peer,
                          currentUser: widget.currentUser,
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => StudentDetailScreen(
                                  currentUser: widget.currentUser,
                                  student: peer,
                                ),
                              ),
                            );
                            await widget.onRefresh();
                          },
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
