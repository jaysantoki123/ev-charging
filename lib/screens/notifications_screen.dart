import 'package:flutter/material.dart';
import '../widgets/app_overflow_menu.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6FAF6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: Color(0xFF16201A)),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text(
          'Notifications',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 18.0,
            fontWeight: FontWeight.w700,
            color: Color(0xFF16201A),
          ),
        ),
        actions: const [
          DriverOverflowMenu(),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── TODAY ───
            const Text(
              'TODAY',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF8A9A8E),
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 10),
            _buildNotificationCard(
              icon: Icons.check_circle_outline_rounded,
              iconColor: const Color(0xFF006C49),
              iconBgColor: const Color(0xFFE8F7EE),
              title: 'Booking Confirmed',
              time: '5m ago',
              description: 'Your slot at GreenVolt Hub is secured for 3:30 PM.',
            ),
            const SizedBox(height: 10),
            _buildNotificationCard(
              icon: Icons.bolt_rounded,
              iconColor: const Color(0xFF2563EB),
              iconBgColor: const Color(0xFFEFF6FF),
              title: 'Charging Completed',
              time: '1h ago',
              description: 'Session at VoltHub Central is finished. 24.5 kWh delivered.',
            ),
            const SizedBox(height: 10),
            _buildNotificationCard(
              icon: Icons.location_on_outlined,
              iconColor: const Color(0xFF059669),
              iconBgColor: const Color(0xFFECFDF5),
              title: 'New Station Nearby',
              time: '4h ago',
              description: 'VoltPark Express is now live 1.2km from you!',
            ),

            const SizedBox(height: 20),

            // ─── YESTERDAY ───
            const Text(
              'YESTERDAY',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF8A9A8E),
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 10),
            _buildNotificationCard(
              icon: Icons.receipt_long_rounded,
              iconColor: const Color(0xFF7C3AED),
              iconBgColor: const Color(0xFFF5F3FF),
              title: 'Payment Successful',
              time: 'Yesterday',
              description: 'Payment of ₹358 for booking BK-10542 was successful.',
            ),

            const SizedBox(height: 20),

            // ─── THIS WEEK ───
            const Text(
              'THIS WEEK',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF8A9A8E),
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 10),
            _buildNotificationCard(
              icon: Icons.battery_alert_rounded,
              iconColor: const Color(0xFFEF4444),
              iconBgColor: const Color(0xFFFEF2F2),
              title: 'Low Battery Alert',
              time: '3 days ago',
              description: 'Your battery is at 15%. Find a nearby station now.',
            ),

            const SizedBox(height: 36),

            // ─── All Caught Up Footer ───
            Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      color: Color(0xFFF3F7F3),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.notifications_off_outlined,
                      color: Color(0xFF8A9A8E),
                      size: 24,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'All caught up! New notifications about\nyour EV journey will appear here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      color: Color(0xFF8A9A8E),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationCard({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String title,
    required String time,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2EBE2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF16201A),
                      ),
                    ),
                    Text(
                      time,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        color: Color(0xFF8A9A8E),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: Color(0xFF6B7E72),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
