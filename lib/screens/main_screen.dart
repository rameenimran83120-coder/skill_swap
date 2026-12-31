import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import 'explore_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'requests_screen.dart';

class MainScreen extends StatefulWidget {
  final Student initialUser;
  const MainScreen({super.key, required this.initialUser});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;
  late Student _currentUser;
  List<Student> _peers = [];
  List<SwapRequest> _requests = [];
  int _unreadNotifications = 0;
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _currentUser = widget.initialUser;
    _refreshData();
  }

  Future<void> _refreshData() async {
    final userId = _currentUser.id;
    if (userId == null) return;
    try {
      final refreshedUser = await DatabaseHelper.instance.getStudentById(userId);
      final peers = await DatabaseHelper.instance.getOtherStudents(userId);
      final reqs = await DatabaseHelper.instance.getRequestsForUser(userId);
      final unread = await DatabaseHelper.instance.getUnreadNotificationCount(userId);
      if (!mounted) return;
      setState(() { if (refreshedUser != null) _currentUser = refreshedUser; _peers = peers; _requests = reqs; _unreadNotifications = unread; _isLoading = false; _loadError = null; });
    } catch (e) {
      if (!mounted) return;
      setState(() { _isLoading = false; _loadError = 'Unable to load your data. Please check device storage and try again.'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        currentUser: _currentUser,
        peers: _peers,
        requests: _requests,
        unreadNotifications: _unreadNotifications,
        onSeeAll: () => setState(() => _index = 1),
        onOpenRequests: () => setState(() => _index = 2),
        onOpenProfile: () => setState(() => _index = 3),
        onRefresh: _refreshData,
      ),
      ExploreScreen(
        currentUser: _currentUser,
        peers: _peers,
        onRefresh: _refreshData,
      ),
      RequestsScreen(
        currentUser: _currentUser,
        requests: _requests,
        onRefresh: _refreshData,
      ),
      ProfileScreen(
        currentUser: _currentUser,
        onProfileUpdated: _refreshData,
        onOpenRequests: () => setState(() => _index = 2),
      ),
    ];

    final pendingReceivedCount = _requests
        .where((r) => r.isReceived && r.status == 'Pending')
        .length;

    Widget pageBody;
    if (_isLoading) {
      pageBody = const Center(child: CircularProgressIndicator());
    } else if (_loadError != null) {
      pageBody = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_outlined, size: 48),
              const SizedBox(height: 12),
              Text(_loadError!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() => _isLoading = true);
                  _refreshData();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    } else {
      pageBody = pages[_index];
    }

    return Scaffold(
      body: pageBody,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withAlpha(30),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) {
            setState(() => _index = i);
            _refreshData();
          },
          backgroundColor: AppColors.surface,
          elevation: 0,
          indicatorColor: AppColors.cardTint,
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon:
                  Icon(Icons.home_rounded, color: AppColors.primaryLight),
              label: 'Home',
            ),
            const NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon:
                  Icon(Icons.explore_rounded, color: AppColors.primaryLight),
              label: 'Explore',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: pendingReceivedCount > 0,
                label: Text('$pendingReceivedCount'),
                child: const Icon(Icons.forum_outlined),
              ),
              selectedIcon: Badge(
                isLabelVisible: pendingReceivedCount > 0,
                label: Text('$pendingReceivedCount'),
                child: const Icon(Icons.forum_rounded,
                    color: AppColors.primaryLight),
              ),
              label: 'Swaps & Chat',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon:
                  Icon(Icons.person_rounded, color: AppColors.primaryLight),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
