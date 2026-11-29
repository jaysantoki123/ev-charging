import 'package:flutter/material.dart';
import '../../widgets/app_overflow_menu.dart';
import '../../services/api_service.dart';

class DisableChargerScreen extends StatefulWidget {
  final int dbChargerId;
  final String chargerId;

  const DisableChargerScreen({
    super.key,
    this.dbChargerId = 1,
    this.chargerId = 'VH-001',
  });

  @override
  State<DisableChargerScreen> createState() => _DisableChargerScreenState();
}

class _DisableChargerScreenState extends State<DisableChargerScreen> {
  String _selectedReason = 'Routine Maintenance';
  String _selectedDowntime = '4 Hours';
  String _customDate = 'Select Date';

  final List<Map<String, String>> _reasons = [
    {
      'title': 'Routine Maintenance',
      'subtitle': 'Scheduled cleaning or updates',
    },
    {
      'title': 'Hardware Fault',
      'subtitle': 'Cable damage or sensor failure',
    },
    {
      'title': 'Emergency Closure',
      'subtitle': 'Safety issues at the site',
    },
  ];

  final List<String> _downtimes = ['4 Hours', '1 Day', '24 Hours', 'Indefinite'];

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
        title: const Text(
          'Disable Charger',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF141E17),
          ),
        ),
        actions: const [
          OwnerOverflowMenu(),
          SizedBox(width: 4),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ─── Warning Header ───
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFFCA5A5), width: 2),
              ),
              child: const Icon(Icons.warning_amber_rounded, color: Color(0xFFDC2626), size: 30),
            ),
            const SizedBox(height: 12),
            Text(
              'Disable Charger ${widget.chargerId}?',
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF141E17),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'This action will take Station VH-001 offline immediately. Drivers will no longer see or be able to book this station until it is reactivated.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12.5,
                color: Color(0xFF64748B),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),

            // ─── Reason for Disable ───
            _buildSectionLabel('REASON FOR DISABLE'),
            const SizedBox(height: 8),
            _buildReasonsList(),
            const SizedBox(height: 20),

            // ─── Estimated Downtime ───
            _buildSectionLabel('ESTIMATED DOWNTIME'),
            const SizedBox(height: 8),
            _buildDowntimeSection(),
            const SizedBox(height: 16),

            // ─── Station Image Preview ───
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                height: 90,
                width: double.infinity,
                child: Image.asset(
                  'assets/images/urban_pulse_station.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: const Color(0xFF1E293B),
                    child: const Center(
                      child: Icon(Icons.ev_station, color: Colors.white54, size: 36),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ─── Action Buttons ───
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () async {
                  try {
                    await ApiService.toggleChargerStatus(
                      id: widget.dbChargerId,
                      isEnabled: false,
                      status: 'Disabled',
                      disableReason: '$_selectedReason ($_selectedDowntime)',
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Charger ${widget.chargerId} disabled for $_selectedDowntime ($_selectedReason)',
                        ),
                      ),
                    );
                    Navigator.pop(context, true);
                  } catch (e) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(e.toString()), backgroundColor: const Color(0xFFDC2626)),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD97706),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text(
                  'Confirm Disable',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFCBD5E1)),
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text(
                  'Keep Active',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF475569),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Color(0xFF64748B),
          letterSpacing: 0.6,
        ),
      ),
    );
  }

  Widget _buildReasonsList() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2EBE2)),
      ),
      child: Column(
        children: _reasons.map((r) {
          final isSelected = _selectedReason == r['title'];
          return InkWell(
            onTap: () {
              setState(() => _selectedReason = r['title']!);
            },
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(
                      isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                      color: isSelected ? const Color(0xFF006C49) : const Color(0xFF94A3B8),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r['title']!,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13.5,
                            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                            color: const Color(0xFF141E17),
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          r['subtitle']!,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11.5,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDowntimeSection() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2EBE2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.schedule_rounded, size: 16, color: Color(0xFF64748B)),
              SizedBox(width: 6),
              Text(
                'How long will it be offline?',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 3.0,
            ),
            itemCount: _downtimes.length,
            itemBuilder: (context, index) {
              final d = _downtimes[index];
              final isSelected = _selectedDowntime == d;
              return InkWell(
                onTap: () => setState(() => _selectedDowntime = d),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF006C49) : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? const Color(0xFF006C49) : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Text(
                    d,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white : const Color(0xFF475569),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Manual End Date',
                style: TextStyle(fontFamily: 'Inter', fontSize: 12, color: Color(0xFF64748B)),
              ),
              TextButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now().add(const Duration(days: 1)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) {
                    setState(() {
                      _customDate = '${picked.day}/${picked.month}/${picked.year}';
                      _selectedDowntime = _customDate;
                    });
                  }
                },
                icon: const Icon(Icons.calendar_today, size: 14, color: Color(0xFF006C49)),
                label: Text(
                  _customDate,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF006C49),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
