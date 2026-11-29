import 'package:flutter/material.dart';
import 'booking_successful_screen.dart';
import '../widgets/app_overflow_menu.dart';
import '../services/api_service.dart';
import '../services/session_manager.dart';

class PaymentScreen extends StatefulWidget {
  final int stationId;
  final String stationName;
  final String bookingDate;
  final String timeSlot;
  final int durationMinutes;
  final double estimatedCost;
  final String amount;
  final String details;

  const PaymentScreen({
    super.key,
    this.stationId = 1,
    this.stationName = 'GreenVolt Charging Hub',
    this.bookingDate = '2026-11-26',
    this.timeSlot = '08:30 AM',
    this.durationMinutes = 45,
    this.estimatedCost = 360.0,
    this.amount = '₹360.00',
    this.details = 'Fast Charge • 45 min',
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  int _selectedMethodIndex = 0; // 0: Volt Wallet
  bool _isPaying = false;

  final List<Map<String, dynamic>> _methods = [
    {
      'title': 'Volt Wallet',
      'subtitle': 'Balance: ₹521.02',
      'icon': Icons.account_balance_wallet_rounded,
      'iconColor': Color(0xFF006C49),
      'hasBorder': true,
    },
    {
      'title': 'UPI',
      'subtitle': 'GPay, Paytm, PhonePe',
      'icon': Icons.qr_code_scanner_rounded,
      'iconColor': Color(0xFF2563EB),
      'hasBorder': false,
    },
    {
      'title': 'Credit / Debit Card',
      'subtitle': 'Add New Card',
      'icon': Icons.credit_card_rounded,
      'iconColor': Color(0xFF7C3AED),
      'hasBorder': false,
    },
    {
      'title': 'Net Banking',
      'subtitle': 'All Indian Banks',
      'icon': Icons.account_balance_rounded,
      'iconColor': Color(0xFF059669),
      'hasBorder': false,
    },
  ];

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
          'Payment',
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
            // ─── Current Booking Summary Card ───
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF16201A),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'CURRENT BOOKING',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF10B981),
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.amount,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        widget.details,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12.5,
                          color: Colors.white.withOpacity(0.7),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF006C49),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          '• LIVE RATE',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ─── Select Payment Method ───
            Row(
              children: const [
                Icon(Icons.credit_card, size: 18, color: Color(0xFF006C49)),
                SizedBox(width: 8),
                Text(
                  'Select Payment Method',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF16201A),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Method Cards List
            Column(
              children: List.generate(_methods.length, (index) {
                final method = _methods[index];
                final isSelected = _selectedMethodIndex == index;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _selectedMethodIndex = index;
                      });
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF006C49)
                              : const Color(0xFFE2EBE2),
                          width: isSelected ? 1.8 : 1.0,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3F7F3),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              method['icon'] as IconData,
                              color: method['iconColor'] as Color,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  method['title'] as String,
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF16201A),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  method['subtitle'] as String,
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 12.5,
                                    color: Color(0xFF6B7E72),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFF006C49)
                                    : const Color(0xFFCBD5E1),
                                width: isSelected ? 6.5 : 2.0,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),

            const SizedBox(height: 16),

            // ─── Security Footer ───
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.lock_outline_rounded, size: 14, color: Color(0xFF8A9A8E)),
                  SizedBox(width: 6),
                  Text(
                    'PCI-DSS Compliant • 256-bit Encryption',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF8A9A8E),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 90), // Space for bottom action button
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed: _isPaying
                ? null
                : () async {
                    setState(() => _isPaying = true);
                    try {
                      final method = (_methods[_selectedMethodIndex]['title'] ?? 'UPI').toString();
                      final res = await ApiService.createBooking({
                        'user_id': SessionManager.userId,
                        'station_id': widget.stationId,
                        'vehicle_info': SessionManager.vehicleName,
                        'booking_date': widget.bookingDate,
                        'time_slot': widget.timeSlot,
                        'duration_minutes': widget.durationMinutes,
                        'estimated_cost': widget.estimatedCost,
                        'payment_method': method,
                      });
                      Map<String, dynamic>? station;
                      try {
                        station = await ApiService.getStationDetail(widget.stationId);
                      } catch (_) {}
                      if (!context.mounted) return;
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BookingSuccessfulScreen(
                            bookingId: '${res['booking_code'] ?? 'VN-BOOKING'}',
                            stationName: widget.stationName,
                            stationAddress: '${station?['address'] ?? 'EV Charging Station'}',
                            latitude: double.tryParse('${station?['latitude'] ?? 23.0225}') ?? 23.0225,
                            longitude: double.tryParse('${station?['longitude'] ?? 72.5714}') ?? 72.5714,
                            date: widget.bookingDate,
                            time: widget.timeSlot,
                          ),
                        ),
                      );
                    } catch (e) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(e.toString()),
                          backgroundColor: const Color(0xFFDC2626),
                        ),
                      );
                    } finally {
                      if (mounted) setState(() => _isPaying = false);
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF16201A),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'PAY ${widget.amount} NOW',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.bolt, color: Color(0xFF10B981), size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
