import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bar_gradient.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/request_card.dart';
import 'chat_screen.dart';

class RequestsScreen extends StatelessWidget {
  final Student currentUser;
  final List<SwapRequest> requests;
  final Future<void> Function() onRefresh;

  const RequestsScreen({
    super.key,
    required this.currentUser,
    required this.requests,
    required this.onRefresh,
  });

  Future<void> _updateStatus(
    BuildContext context,
    SwapRequest req,
    String newStatus,
  ) async {
    await DatabaseHelper.instance.updateRequestStatus(
      request: req,
      actor: currentUser,
      newStatus: newStatus,
    );
    await onRefresh();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Request marked as $newStatus.')));
    if (newStatus == 'Completed' && req.id != null && req.otherStudent?.id != null && currentUser.id != null) {
      int stars = 5;
      final review = TextEditingController();
      final submit = await showDialog<bool>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setDialog) => AlertDialog(
        title: const Text('Rate your skill swap'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [const Text('How was your learning experience?'), Slider(value: stars.toDouble(), min: 1, max: 5, divisions: 4, label: '$stars stars', onChanged: (v) => setDialog(() => stars = v.round())), TextField(controller: review, maxLength: 300, decoration: const InputDecoration(labelText: 'Short review (optional)'))]),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Later')), ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Submit review'))],
      )));
      if (submit == true) await DatabaseHelper.instance.submitRating(requestId: req.id!, reviewerId: currentUser.id!, revieweeId: req.otherStudent!.id!, rating: stars, comment: review.text);
      review.dispose();
    }
  }

  Future<void> _openChat(BuildContext context, SwapRequest req) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          currentUser: currentUser,
          request: req,
        ),
      ),
    );
    await onRefresh();
  }

  Widget _buildTabList(
    BuildContext context,
    List<SwapRequest> items,
    String emptyTitle,
    String emptySubtitle,
  ) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: items.isEmpty
          ? ListView(
              children: [
                const SizedBox(height: 60),
                EmptyStateWidget(
                  icon: Icons.forum_outlined,
                  title: emptyTitle,
                  subtitle: emptySubtitle,
                ),
              ],
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (_, i) {
                final r = items[i];
                return RequestCard(
                  request: r,
                  onOpenChat: () => _openChat(context, r),
                  onAccept: r.isReceived && r.status == 'Pending'
                      ? () => _updateStatus(context, r, 'Accepted')
                      : null,
                  onReject: r.isReceived && r.status == 'Pending'
                      ? () => _updateStatus(context, r, 'Rejected')
                      : null,
                  onComplete: r.status == 'Accepted'
                      ? () => _updateStatus(context, r, 'Completed')
                      : null,
                  onCancel: !r.isReceived && r.status == 'Pending' ? () async { final yes = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: const Text('Cancel request?'), content: const Text('This will withdraw your pending request.'), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep')), TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Cancel request'))])); if (yes == true) { await DatabaseHelper.instance.cancelPendingRequest(r, currentUser); await onRefresh(); } } : null,
                );
              },
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final received = requests.where((r) => r.isReceived).toList();
    final sent = requests.where((r) => !r.isReceived).toList();
    final completed =
        requests.where((r) => r.status == 'Completed').toList();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
        flexibleSpace: const AppBarGradient(),
          title: const Text('Swaps & Chat'),
          automaticallyImplyLeading: false,
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Color(0xB3FFFFFF),
            indicatorColor: AppColors.accent,
            indicatorWeight: 3.5,
            indicatorSize: TabBarIndicatorSize.label,
            dividerColor: Colors.transparent,
            labelStyle: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
            tabs: [
              Tab(text: 'Received'),
              Tab(text: 'Sent'),
              Tab(text: 'Completed'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildTabList(
              context,
              received,
              'No Received Requests',
              'When another student on this device requests a swap with you, you can chat and respond here.',
            ),
            _buildTabList(
              context,
              sent,
              'No Sent Requests',
              'Explore peers and propose a skill swap to start chatting.',
            ),
            _buildTabList(
              context,
              completed,
              'No Completed Swaps Yet',
              'Accepted skill swaps marked as completed will be archived here.',
            ),
          ],
        ),
      ),
    );
  }
}
