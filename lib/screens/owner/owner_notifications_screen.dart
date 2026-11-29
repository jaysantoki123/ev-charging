import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/session_manager.dart';

class OwnerNotificationsScreen extends StatefulWidget {
  const OwnerNotificationsScreen({super.key});

  @override
  State<OwnerNotificationsScreen> createState() => _OwnerNotificationsScreenState();
}

class _OwnerNotificationsScreenState extends State<OwnerNotificationsScreen> {
  String _selectedFilter = 'All Updates';
  bool _isLoading = true;
  List<Map<String, dynamic>> _notifications = [];

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() => _isLoading = true);
    try {
      final list = await ApiService.getNotifications(SessionManager.userId);
      if (!mounted) return;
      setState(() {
        _notifications = list.map((item) => _mapNotification(item)).toList();
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Map<String, dynamic> _mapNotification(Map<String, dynamic> raw) {
    final type = (raw['type'] ?? 'system').toString().toLowerCase();
    final isRead = raw['is_read'] == 1 || raw['is_read'] == true;
    final createdAt = raw['created_at'] != null
        ? raw['created_at'].toString().split('T').first
        : 'Recent';

    String category = 'All Updates';
    String badge = 'System';
    Color badgeColor = const Color(0xFF64748B);
    Color badgeBg = const Color(0xFFF1F5F9);
    IconData icon = Icons.memory_rounded;
    Color iconColor = const Color(0xFF64748B);
    Color iconBg = const Color(0xFFF8FAFC);
    String? actionText;

    if (type.contains('alert') || type.contains('warn') || type.contains('error')) {
      category = 'Alerts';
      badge = 'Critical';
      badgeColor = const Color(0xFFDC2626);
      badgeBg = const Color(0xFFFEE2E2);
      icon = Icons.warning_amber_rounded;
      iconColor = const Color(0xFFDC2626);
      iconBg = const Color(0xFFFEF2F2);
      actionText = 'Resolve Now ->';
    } else if (type.contains('book')) {
      category = 'Bookings';
      badge = 'Booking';
      badgeColor = const Color(0xFF0284C7);
      badgeBg = const Color(0xFFE0F2FE);
      icon = Icons.calendar_today_rounded;
      iconColor = const Color(0xFF0284C7);
      iconBg = const Color(0xFFF0F9FF);
      actionText = 'View Details';
    } else if (type.contains('pay') || type.contains('earn') || type.contains('wallet')) {
      category = 'All Updates';
      badge = 'Payment';
      badgeColor = const Color(0xFF0D9488);
      badgeBg = const Color(0xFFCCFBF1);
      icon = Icons.account_balance_wallet_rounded;
      iconColor = const Color(0xFF0D9488);
      iconBg = const Color(0xFFF0FDFA);
      actionText = 'Download Receipt';
    } else if (type.contains('complete') || type.contains('success')) {
      category = 'Bookings';
      badge = 'Booking';
      badgeColor = const Color(0xFF16A34A);
      badgeBg = const Color(0xFFDCFCE7);
      icon = Icons.check_circle_rounded;
      iconColor = const Color(0xFF16A34A);
      iconBg = const Color(0xFFF0FDF4);
    }

    return {
      'id': raw['id']?.toString() ?? '',
      'category': category,
      'badge': badge,
      'badgeColor': badgeColor,
      'badgeBg': badgeBg,
      'icon': icon,
      'iconColor': iconColor,
      'iconBg': iconBg,
      'title': raw['title'] ?? 'Notification',
      'description': raw['message'] ?? '',
      'time': createdAt,
      'actionText': actionText,
      'isRead': isRead,
    };
  }

  List<Map<String, dynamic>> get _filteredList {
    if (_selectedFilter == 'All Updates') return _notifications;
    if (_selectedFilter == 'Alerts') {
      return _notifications.where((n) => n['category'] == 'Alerts').toList();
    }
    if (_selectedFilter == 'Bookings') {
      return _notifications.where((n) => n['category'] == 'Bookings').toList();
    }
    return _notifications;
  }

  Future<void> _markAllAsRead() async {
    try {
      await ApiService.markNotificationRead(userId: SessionManager.userId);
      if (!mounted) return;
      setState(() {
        for (var n in _notifications) {
          n['isRead'] = true;
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All notifications marked as read!')),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to mark all as read.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF141E17)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Management Portal',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF64748B),
              ),
            ),
            Text(
              'Notifications',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Color(0xFF141E17),
              ),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: _notifications.isEmpty ? null : _markAllAsRead,
            icon: const Icon(Icons.done_all_rounded, size: 16, color: Color(0xFF006C49)),
            label: const Text(
              'Mark all as read',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF006C49),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadNotifications,
        color: const Color(0xFF006C49),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF006C49)))
            : SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ─── Filter Pills ───
                    _buildFilterPills(),
                    const SizedBox(height: 16),

                    // ─── Notifications List or Empty State ───
                    if (_filteredList.isEmpty)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(top: 40),
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE2EBE2)),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: const BoxDecoration(
                                color: Color(0xFFF1F5F9),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.notifications_none_rounded,
                                size: 40,
                                color: Color(0xFF64748B),
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'No Notifications',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF141E17),
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'You\'re all caught up! New alerts and updates will appear here.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 13,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _filteredList.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          return _buildNotificationCard(_filteredList[index]);
                        },
                      ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildFilterPills() {
    final filters = ['All Updates', 'Alerts', 'Bookings'];

    return Row(
      children: filters.map((filter) {
        final isSelected = _selectedFilter == filter;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(
            label: Text(
              filter,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : const Color(0xFF475569),
              ),
            ),
            selected: isSelected,
            onSelected: (selected) {
              if (selected) setState(() => _selectedFilter = filter);
            },
            selectedColor: const Color(0xFF006C49),
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(
                color: isSelected ? const Color(0xFF006C49) : const Color(0xFFCBD5E1),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            showCheckmark: false,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> item) {
    final isUnread = item['isRead'] == false;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUnread ? const Color(0xFFBBF7D0) : const Color(0xFFE2EBE2),
          width: isUnread ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: Icon, Title, Badge, Time
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: item['iconBg'] as Color,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(item['icon'] as IconData, size: 20, color: item['iconColor'] as Color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item['title'] as String,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF141E17),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: item['badgeBg'] as Color,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            item['badge'] as String,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: item['badgeColor'] as Color,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item['time'] as String,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        color: Color(0xFF94A3B8),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(left: 50),
            child: Text(
              item['description'] as String,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 12.5,
                color: Color(0xFF475569),
                height: 1.4,
              ),
            ),
          ),
          if (item['actionText'] != null) ...[
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.only(left: 50),
              child: GestureDetector(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Action: ${item['actionText']}')),
                  );
                },
                child: Text(
                  item['actionText'] as String,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF006C49),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
