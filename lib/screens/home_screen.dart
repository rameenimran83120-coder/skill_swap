import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bar_gradient.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/stat_card.dart';
import '../widgets/student_card.dart';
import '../widgets/user_avatar.dart';
import 'chat_screen.dart';
import 'notifications_screen.dart';
import 'student_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  final Student currentUser;
  final List<Student> peers;
  final List<SwapRequest> requests;
  final int unreadNotifications;
  final VoidCallback onSeeAll;
  final VoidCallback onOpenRequests;
  final VoidCallback onOpenProfile;
  final Future<void> Function() onRefresh;

  const HomeScreen({
    super.key,
    required this.currentUser,
    required this.peers,
    required this.requests,
    required this.unreadNotifications,
    required this.onSeeAll,
    required this.onOpenRequests,
    required this.onOpenProfile,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final mutualMatches =
        peers.where((student) => student.isMutualMatchWith(currentUser)).toList();
    final activeSwaps = requests.where((request) => request.status == 'Accepted').length;
    final firstName = currentUser.name.trim().split(' ').first;

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const AppBarGradient(),
        automaticallyImplyLeading: false,
        titleSpacing: 18,
        title: Row(
          children: [
            GestureDetector(
              onTap: onOpenProfile,
              child: UserAvatar(student: currentUser, radius: 21),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Hello, $firstName',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    currentUser.info,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withAlpha(205),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: IconButton(
              tooltip: 'Notifications',
              style: IconButton.styleFrom(
                backgroundColor: Colors.white.withAlpha(30),
                side: BorderSide(color: Colors.white.withAlpha(65)),
              ),
              icon: Badge(
                isLabelVisible: unreadNotifications > 0,
                label: Text('$unreadNotifications'),
                child: const Icon(Icons.notifications_outlined, color: Colors.white),
              ),
              onPressed: () async {
                final requestId = await Navigator.push<int>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => NotificationsScreen(currentUser: currentUser),
                  ),
                );
                if (requestId != null && context.mounted && currentUser.id != null) {
                  final allRequests = await DatabaseHelper.instance
                      .getRequestsForUser(currentUser.id!);
                  for (final request in allRequests) {
                    if (request.id == requestId && context.mounted) {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatScreen(
                            currentUser: currentUser,
                            request: request,
                          ),
                        ),
                      );
                      break;
                    }
                  }
                }
                await onRefresh();
              },
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
          children: [
            const Text(
              'YOUR CAMPUS • YOUR COMMUNITY',
              style: TextStyle(
                color: AppColors.primaryLight,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.25,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'Grow by sharing skills.',
              style: TextStyle(
                color: AppColors.textDark,
                fontSize: 25,
                height: 1.15,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.7,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Connect with students, exchange knowledge, and learn something new.',
              style: TextStyle(
                color: AppColors.textGrey,
                fontSize: 13,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 19),

            // Main feature banner
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.navy, AppColors.primary, AppColors.primaryLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: AppShadows.soft,
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -15,
                    top: -18,
                    child: Container(
                      width: 112,
                      height: 112,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withAlpha(16),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 16,
                    top: 12,
                    child: Icon(
                      Icons.autorenew_rounded,
                      size: 70,
                      color: Colors.white.withAlpha(38),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(24),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: Colors.white.withAlpha(35)),
                        ),
                        child: const Text(
                          'SKILL EXCHANGE NETWORK',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        '${mutualMatches.length} ${mutualMatches.length == 1 ? 'great match' : 'potential matches'} for you',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          height: 1.15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${peers.length} ${peers.length == 1 ? 'student is' : 'students are'} ready to share knowledge.',
                        style: TextStyle(
                          color: Colors.white.withAlpha(215),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 17),
                      Row(
                        children: [
                          ElevatedButton.icon(
                            onPressed: onSeeAll,
                            icon: const Icon(Icons.explore_rounded, size: 17),
                            label: const Text('Explore skills'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.primary,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(13),
                              ),
                              textStyle: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: InkWell(
                              onTap: onOpenRequests,
                              borderRadius: BorderRadius.circular(12),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 9),
                                child: Text(
                                  '$activeSwaps active swaps  ›',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 17),

            Row(
              children: [
                Expanded(
                  child: StatCard(
                    icon: Icons.school_outlined,
                    label: 'Skills I Offer',
                    count: currentUser.teach.length,
                    color: AppColors.green,
                    bgColor: AppColors.greenLight,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    icon: Icons.lightbulb_outline_rounded,
                    label: 'Skills to Learn',
                    count: currentUser.learn.length,
                    color: AppColors.orange,
                    bgColor: AppColors.orangeLight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 23),

            // Quick navigation shortcuts
            Row(
              children: [
                Expanded(
                  child: _QuickAction(
                    icon: Icons.people_alt_outlined,
                    title: 'Find students',
                    subtitle: 'Discover new skills',
                    onTap: onSeeAll,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: _QuickAction(
                    icon: Icons.swap_horizontal_circle_outlined,
                    title: 'My swaps',
                    subtitle: 'Requests and chats',
                    onTap: onOpenRequests,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mutualMatches.isNotEmpty ? 'Made for you' : 'Meet students',
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textDark,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 3),
                      const Text(
                        'People you can learn and exchange with',
                        style: TextStyle(fontSize: 11, color: AppColors.textGrey),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: onSeeAll,
                  child: const Text(
                    'See all  →',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (peers.isEmpty)
              const EmptyStateWidget(
                icon: Icons.people_outline_rounded,
                title: 'No students to show yet',
                subtitle:
                    'When other students join Skill Swap, you can discover their skills and send exchange requests here.',
              )
            else
              ...(mutualMatches.isNotEmpty ? mutualMatches : peers)
                  .take(3)
                  .map(
                    (peer) => StudentCard(
                      student: peer,
                      currentUser: currentUser,
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => StudentDetailScreen(
                              currentUser: currentUser,
                              student: peer,
                            ),
                          ),
                        );
                        await onRefresh();
                      },
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: AppColors.border),
            boxShadow: AppShadows.card,
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.cardTint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.primaryLight, size: 21),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textDark,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textGrey,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
