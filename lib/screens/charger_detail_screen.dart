import 'package:flutter/material.dart';
import '../theme/kinetic_design_system.dart';
import 'book_slot_screen.dart';

class ChargerDetailScreen extends StatelessWidget {
  final String chargerTitle;

  const ChargerDetailScreen({
    super.key,
    this.chargerTitle = 'DC Fast Charger #01',
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KineticColors.background,
      appBar: AppBar(
        backgroundColor: KineticColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: KineticColors.primary),
        title: const Text(
          'Charger Details',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 18.0,
            fontWeight: FontWeight.w700,
            color: KineticColors.primary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 16),
              _buildHeroImage(),
              const SizedBox(height: 24),
              const Text(
                'Live Status',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16.0,
                  fontWeight: FontWeight.w700,
                  color: KineticColors.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              _buildLiveStatusGrid(),
              const SizedBox(height: 24),
              _buildPricingDetails(),
              const SizedBox(height: 24),
              const Text(
                'Specifications',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16.0,
                  fontWeight: FontWeight.w700,
                  color: KineticColors.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              _buildSpecificationsGrid(),
              const SizedBox(height: 16),
              _buildManufacturerInfo(),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: SizedBox(
            height: 56,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => BookSlotScreen(chargerTitle: chargerTitle),
                  ),
                );
              },
              icon: const Icon(Icons.bolt, size: 20, color: Colors.white),
              label: const Text(
                'START CHARGING',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14.0,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5A6376), // Greyish-blue from image
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                chargerTitle,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 24.0,
                  fontWeight: FontWeight.w800,
                  color: KineticColors.onSurface,
                  height: 1.2,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: KineticColors.primary.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.circle, color: KineticColors.primary, size: 8),
                  SizedBox(width: 6),
                  Text(
                    'Available',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12.0,
                      fontWeight: FontWeight.w700,
                      color: KineticColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'ID: CH-1001 • GreenGrid Central',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 13.0,
            fontWeight: FontWeight.w500,
            color: KineticColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildHeroImage() {
    return Container(
      height: 180,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        image: const DecorationImage(
          image: NetworkImage(
              'https://images.unsplash.com/photo-1593941707882-a5bba14938c7?auto=format&fit=crop&q=80'),
          fit: BoxFit.cover,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            bottom: 12,
            left: 12,
            child: Row(
              children: [
                _buildImageChip(Icons.bolt, '150 kW'),
                const SizedBox(width: 8),
                _buildImageChip(Icons.ev_station, 'CCS2'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: KineticColors.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12.0,
              fontWeight: FontWeight.w700,
              color: KineticColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveStatusGrid() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatusCard(
                label: 'CONNECTION',
                value: 'Ready',
                valueColor: KineticColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatusCard(
                label: 'QUEUE',
                value: '0 Users',
              ),
            ),
          ],
        ),
        const SizedBox(width: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatusCard(
                label: 'EST. WAIT',
                value: '—',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatusCard(
                label: 'CURRENT USER',
                value: 'None',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusCard({
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: KineticColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 10.0,
              fontWeight: FontWeight.w800,
              color: KineticColors.onSurfaceVariant,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 15.0,
              fontWeight: FontWeight.w600,
              color: valueColor ?? KineticColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPricingDetails() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF3FA), // Light bluish background
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.payments_outlined, color: KineticColors.onSurfaceVariant, size: 20),
              SizedBox(width: 8),
              Text(
                'Pricing Details',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15.0,
                  fontWeight: FontWeight.w700,
                  color: KineticColors.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildPricingRow('Standard Rate', '\$0.42 / kWh'),
          const SizedBox(height: 16),
          _buildPricingRow('Peak Rate (5PM - 9PM)', '\$0.55 / kWh', isPeak: true),
          const SizedBox(height: 16),
          _buildPricingRow('Idle Fee', '\$0.50 / min', subtext: 'AFTER 10 MINS'),
        ],
      ),
    );
  }

  Widget _buildPricingRow(String label, String value, {bool isPeak = false, String? subtext}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 13.0,
                fontWeight: FontWeight.w500,
                color: KineticColors.onSurfaceVariant,
              ),
            ),
            if (subtext != null) ...[
              const SizedBox(height: 2),
              Text(
                subtext,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 9.0,
                  fontWeight: FontWeight.w700,
                  color: KineticColors.onSurfaceVariant.withOpacity(0.7),
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ],
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 14.0,
            fontWeight: FontWeight.w700,
            color: isPeak ? Colors.red.shade700 : KineticColors.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildSpecificationsGrid() {
    return SizedBox(
      height: 200,
      child: Row(
        children: [
          // Max Power Card
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: KineticColors.surfaceVariant.withOpacity(0.5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Icon(Icons.bolt, color: KineticColors.primary, size: 32),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'MAX POWER',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 10.0,
                          fontWeight: FontWeight.w800,
                          color: KineticColors.onSurfaceVariant,
                          letterSpacing: 0.5,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '150 kW',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 22.0,
                          fontWeight: FontWeight.w800,
                          color: KineticColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Right column
          Expanded(
            flex: 1,
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: KineticColors.surfaceVariant.withOpacity(0.5)),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: const [
                            Icon(Icons.power_input, color: KineticColors.onSurfaceVariant, size: 16),
                            SizedBox(width: 8),
                            Text(
                              'VOLTAGE',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 9.0,
                                fontWeight: FontWeight.w800,
                                color: KineticColors.onSurfaceVariant,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          '400V -\n800V',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14.0,
                            fontWeight: FontWeight.w700,
                            color: KineticColors.onSurface,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: KineticColors.surfaceVariant.withOpacity(0.5)),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: const [
                            Icon(Icons.speed, color: KineticColors.onSurfaceVariant, size: 16),
                            SizedBox(width: 8),
                            Text(
                              'CURRENT',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 9.0,
                                fontWeight: FontWeight.w800,
                                color: KineticColors.onSurfaceVariant,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          '200A',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 15.0,
                            fontWeight: FontWeight.w700,
                            color: KineticColors.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildManufacturerInfo() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: KineticColors.surfaceVariant.withOpacity(0.5)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'Manufacturer',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12.0,
                  color: KineticColors.onSurfaceVariant,
                ),
              ),
              Text(
                'VoltTech',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12.0,
                  fontWeight: FontWeight.w600,
                  color: KineticColors.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'Model',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12.0,
                  color: KineticColors.onSurfaceVariant,
                ),
              ),
              Text(
                'V-Series 2024',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12.0,
                  fontWeight: FontWeight.w600,
                  color: KineticColors.onSurface,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
