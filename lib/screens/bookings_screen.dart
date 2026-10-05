import 'package:flutter/material.dart';
import '../theme/kinetic_design_system.dart';

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: KineticColors.background,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: const Text(
            'My Bookings',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 20.0,
              fontWeight: FontWeight.w700,
              color: KineticColors.onSurface,
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(48),
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: KineticColors.surfaceVariant.withOpacity(0.5),
                    width: 1,
                  ),
                ),
              ),
              child: TabBar(
                labelColor: KineticColors.primary,
                unselectedLabelColor: KineticColors.onSurfaceVariant,
                indicatorColor: KineticColors.primary,
                indicatorWeight: 3,
                labelStyle: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14.0,
                  fontWeight: FontWeight.w700,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14.0,
                  fontWeight: FontWeight.w500,
                ),
                tabs: const [
                  Tab(text: 'Current'),
                  Tab(text: 'Previous'),
                  Tab(text: 'Cancelled'),
                ],
              ),
            ),
          ),
        ),
        body: TabBarView(
          children: [
            // Current Bookings Tab
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildBookingCard(
                  stationName: 'GreenVolt Charging Hub',
                  date: 'Today, 3:30 PM',
                  duration: '1 Hour',
                  chargerType: 'DC Fast Charger #2',
                  status: 'Upcoming',
                  statusColor: KineticColors.primary,
                  isCurrent: true,
                ),
              ],
            ),
            
            // Previous Bookings Tab
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildBookingCard(
                  stationName: 'VoltHub Plaza',
                  date: 'Oct 24, 2023, 11:20 AM',
                  duration: '45 Mins',
                  chargerType: 'AC Level 2',
                  status: 'Completed',
                  statusColor: const Color(0xFF4F46E5),
                  price: '₹18.95',
                  energy: '48 kWh',
                ),
                const SizedBox(height: 12),
                _buildBookingCard(
                  stationName: 'GreenGrid Central',
                  date: 'Oct 15, 2023, 4:15 PM',
                  duration: '30 Mins',
                  chargerType: 'DC Fast Charger #1',
                  status: 'Completed',
                  statusColor: const Color(0xFF4F46E5),
                  price: '₹12.40',
                  energy: '32 kWh',
                ),
              ],
            ),
            
            // Cancelled Bookings Tab
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildBookingCard(
                  stationName: 'ChargePoint Express',
                  date: 'Nov 2, 2023, 9:00 AM',
                  duration: '1 Hour',
                  chargerType: 'DC Fast Charger #3',
                  status: 'Cancelled',
                  statusColor: Colors.red,
                  isCancelled: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingCard({
    required String stationName,
    required String date,
    required String duration,
    required String chargerType,
    required String status,
    required Color statusColor,
    bool isCurrent = false,
    bool isCancelled = false,
    String? price,
    String? energy,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: KineticColors.surfaceVariant.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isCancelled ? Icons.cancel_outlined : Icons.ev_station,
                    color: statusColor,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stationName,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16.0,
                          fontWeight: FontWeight.w700,
                          color: KineticColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        date,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13.0,
                          color: KineticColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11.0,
                      fontWeight: FontWeight.w700,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          Divider(height: 1, color: KineticColors.surfaceVariant.withOpacity(0.5)),
          
          // Details Section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildDetailItem(Icons.timer_outlined, 'Duration', duration),
                _buildDetailItem(Icons.electrical_services_outlined, 'Charger', chargerType),
                if (price != null && energy != null) ...[
                  _buildDetailItem(Icons.payments_outlined, 'Amount', price),
                ]
              ],
            ),
          ),
          
          // Actions Section
          if (isCurrent || isCancelled || price != null) ...[
            Divider(height: 1, color: KineticColors.surfaceVariant.withOpacity(0.5)),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  if (isCurrent) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {},
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.qr_code_scanner, size: 18),
                        label: const Text('View QR'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: KineticColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ] else ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {},
                        style: OutlinedButton.styleFrom(
                          foregroundColor: KineticColors.primary,
                          side: const BorderSide(color: KineticColors.primary),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text(isCancelled ? 'Rebook Station' : 'Book Again'),
                      ),
                    ),
                    if (price != null) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: KineticColors.primary.withOpacity(0.1),
                            foregroundColor: KineticColors.primary,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: const Text('Download Receipt'),
                        ),
                      ),
                    ]
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: KineticColors.onSurfaceVariant.withOpacity(0.7)),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 11.0,
                color: KineticColors.onSurfaceVariant.withOpacity(0.7),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 13.0,
            fontWeight: FontWeight.w600,
            color: KineticColors.onSurface,
          ),
        ),
      ],
    );
  }
}
