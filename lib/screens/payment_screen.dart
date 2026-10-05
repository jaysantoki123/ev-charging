import 'package:flutter/material.dart';
import '../theme/kinetic_design_system.dart';
import 'booking_successful_screen.dart';

class PaymentScreen extends StatefulWidget {
  final String amount;
  final String details;

  const PaymentScreen({
    super.key,
    this.amount = '₹358.00',
    this.details = 'Fast Charge • 45kWh Total',
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  // Only one option available, so it's always selected
  final bool _isUpiSelected = true;

  void _proceedToSuccessScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const BookingSuccessfulScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KineticColors.background,
      appBar: AppBar(
        backgroundColor: KineticColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: KineticColors.primary),
        title: const Text(
          'Payment Method',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 16.0,
            fontWeight: FontWeight.w700,
            color: KineticColors.primary,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.support_agent),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAmountCard(),
            const SizedBox(height: 24),
            Row(
              children: const [
                Icon(Icons.payments_outlined, color: KineticColors.primary, size: 20),
                SizedBox(width: 8),
                Text(
                  'Select Payment Method',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15.0,
                    fontWeight: FontWeight.w700,
                    color: KineticColors.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildUpiOption(),
            const SizedBox(height: 100), // Spacing for bottom button
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton.icon(
            onPressed: _proceedToSuccessScreen,
            icon: const Icon(Icons.bolt, color: KineticColors.primary, size: 20),
            label: Text(
              'PAY ${widget.amount} NOW',
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 15.0,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF16201A), // Dark premium color
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 4,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAmountCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF16201A), // Dark background matching image
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'CURRENT BOOKING',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11.0,
              fontWeight: FontWeight.w800,
              color: Colors.white70,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            widget.amount,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 32.0,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.details,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12.0,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: KineticColors.primary.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.circle, color: KineticColors.primary, size: 8),
                    SizedBox(width: 4),
                    Text(
                      'LIVE RATE',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 10.0,
                        fontWeight: FontWeight.w800,
                        color: KineticColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUpiOption() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _isUpiSelected ? KineticColors.primary.withOpacity(0.05) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _isUpiSelected ? KineticColors.primary : KineticColors.surfaceVariant.withOpacity(0.5),
          width: _isUpiSelected ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: KineticColors.surfaceVariant.withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.qr_code_2, color: KineticColors.onSurfaceVariant),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'UPI',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15.0,
                    fontWeight: FontWeight.w700,
                    color: KineticColors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      'GPay',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11.0,
                        fontWeight: FontWeight.w600,
                        color: KineticColors.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'PhonePe',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11.0,
                        fontWeight: FontWeight.w600,
                        color: Colors.purple.shade400,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Icon(
            _isUpiSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
            color: _isUpiSelected ? KineticColors.primary : KineticColors.onSurfaceVariant,
            size: 24,
          ),
        ],
      ),
    );
  }
}
