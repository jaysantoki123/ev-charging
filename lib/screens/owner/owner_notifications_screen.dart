import 'package:flutter/material.dart';

class OwnerNotificationsScreen extends StatefulWidget {
  const OwnerNotificationsScreen({super.key});

  @override
  State<OwnerNotificationsScreen> createState() => _OwnerNotificationsScreenState();
}

class _OwnerNotificationsScreenState extends State<OwnerNotificationsScreen> {
  String _selectedFilter = 'All Updates';

  final List<Map<String, dynamic>> _notifications = [
    {
      'id': '1',
      'category': 'Alerts',
      'badge': 'Critical',
      'badgeColor': const Color(0xFFDC2626),
      'badgeBg': const Color(0xFFFEE2E2),
      'icon': Icons.warning_amber_rounded,
      'iconColor': const Color(0xFFDC2626),
      'iconBg': const Color(0xFFFEF2F2),
      'title': 'Charger VH-004 Offline',
      'description':
          'Hardware sensor failure detected at North Station. Maintenance required immediately.',
      'time': '2m ago',
      'actionText': 'Resolve Now ->',
      'isRead': false,
    },
    {
      'id': '2',
      'category': 'Bookings',
      'badge': 'Booking',
      'badgeColor': const Color(0xFF0284C7),
      'badgeBg': const Color(0xFFE0F2FE),
      'icon': Icons.calendar_today_rounded,
      'iconColor': const Color(0xFF0284C7),
      'iconBg': const Color(0xFFF0F9FF),
      'title': 'New Booking: John D.',
      'description':
          'Tesla Model 3 scheduled for DC Fast Charging today at 14:30, Bay 02 reserved.',
      'time': '12m ago',
      'actionText': 'View Details',
      'isRead': false,
    },
    {
      'id': '3',
      'category': 'All Updates',
      'badge': 'Payment',
      'badgeColor': const Color(0xFF0D9488),
      'badgeBg': const Color(0xFFCCFBF1),
      'icon': Icons.account_balance_wallet_rounded,
      'iconColor': const Color(0xFF0D9488),
      'iconBg': const Color(0xFFF0FDFA),
      'title': 'Payout Initiated',
      'description':
          'A payout of \$1,240.50 has been sent to your bank account ending in **4521.',
      'time': '1 hour ago',
      'actionText': 'Download Receipt',
      'isRead': true,
    },
    {
      'id': '4',
      'category': 'All Updates',
      'badge': 'System',
      'badgeColor': const Color(0xFF64748B),
      'badgeBg': const Color(0xFFF1F5F9),
      'icon': Icons.memory_rounded,
      'iconColor': const Color(0xFF64748B),
      'iconBg': const Color(0xFFF8FAFC),
      'title': 'Firmware v2.4 Installed',
      'description':
          'All chargers at South Station successfully updated to the latest efficiency firmware.',
      'time': '3 hours ago',
      'isRead': true,
    },
    {
      'id': '5',
      'category': 'Bookings',
      'badge': 'Booking',
      'badgeColor': const Color(0xFF16A34A),
      'badgeBg': const Color(0xFFDCFCE7),
      'icon': Icons.check_circle_rounded,
      'iconColor': const Color(0xFF16A34A),
      'iconBg': const Color(0xFFF0FDF4),
      'title': 'Booking Complete',
      'description': 'Session for Sarah M. completed. Total energy delivered: 42.5 kWh.',
      'time': 'Yesterday',
      'isRead': true,
    },
  ];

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

  void _markAllAsRead() {
    setState(() {
      for (var n in _notifications) {
        n['isRead'] = true;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All notifications marked as read!')),
    );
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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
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
            onPressed: _markAllAsRead,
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Filter Pills ───
            _buildFilterPills(),
            const SizedBox(height: 16),

            // ─── Notifications List ───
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
                    SnackBar(content: Text('Triggered: ${item['actionText']}')),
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
