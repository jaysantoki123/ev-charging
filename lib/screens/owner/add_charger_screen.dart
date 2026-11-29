import 'package:flutter/material.dart';
import '../../widgets/app_overflow_menu.dart';
import '../../services/api_service.dart';
import '../../services/session_manager.dart';

class AddChargerScreen extends StatefulWidget {
  final int? stationId;

  const AddChargerScreen({super.key, this.stationId});

  @override
  State<AddChargerScreen> createState() => _AddChargerScreenState();
}

class _AddChargerScreenState extends State<AddChargerScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _firmwareController =
      TextEditingController(text: 'v2.4.12-build');
  String? _selectedConnector;
  double _outputPower = 50.0;
  bool _publicVisibility = true;

  final List<String> _connectors = [
    'CCS Combo 2 (DC Fast)',
    'Type 2 Mennekes (AC)',
    'CHAdeMO (DC)',
    'Tesla NACS (DC/AC)',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _firmwareController.dispose();
    super.dispose();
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
        title: const Text(
          'Add Charger',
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Header Image with Stepper ───
            _buildHeaderBanner(),
            const SizedBox(height: 20),

            // ─── Form Card ───
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2EBE2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Charger Name / ID
                  const Text(
                    'Charger Name / ID',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF141E17),
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      hintText: 'e.g. Station-Alpha-01',
                      hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Connector Type
                  const Text(
                    'Connector Type',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF141E17),
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedConnector,
                    hint: const Text('Select connector', style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8))),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    ),
                    items: _connectors.map((c) {
                      return DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 13)));
                    }).toList(),
                    onChanged: (val) {
                      setState(() => _selectedConnector = val);
                    },
                  ),
                  const SizedBox(height: 20),

                  // Maximum Output Power (Slider)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Maximum Output Power',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF141E17),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${_outputPower.toInt()} kW',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF006C49),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: _outputPower,
                    min: 3,
                    max: 350,
                    divisions: 70,
                    activeColor: const Color(0xFF006C49),
                    inactiveColor: const Color(0xFFE2EBE2),
                    onChanged: (val) => setState(() => _outputPower = val),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text('3 kW', style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
                      Text('150 kW', style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
                      Text('350 kW', style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Firmware Version
                  const Text(
                    'Firmware Version',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF141E17),
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _firmwareController,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.memory_rounded, size: 18, color: Color(0xFF64748B)),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Ensure firmware is compatible with OCPP 2.0.1 protocols.',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Public Visibility
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Public Visibility',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF141E17),
                      ),
                    ),
                    subtitle: const Text(
                      'Visible to all roaming partners and search indices',
                      style: TextStyle(fontFamily: 'Inter', fontSize: 11.5, color: Color(0xFF64748B)),
                    ),
                    value: _publicVisibility,
                    activeTrackColor: const Color(0xFF006C49),
                    onChanged: (val) => setState(() => _publicVisibility = val),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ─── Actions: Cancel / Next ───
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (_nameController.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Please enter a charger name/ID')),
                          );
                          return;
                        }
                        try {
                          int targetStationId = widget.stationId ?? 0;
                          if (targetStationId == 0) {
                            final stations = await ApiService.getStations(ownerId: SessionManager.userId);
                            targetStationId = stations.isNotEmpty
                                ? (int.tryParse('${stations.first['id']}') ?? 1)
                                : 1;
                          }
                          await ApiService.createCharger({
                            'station_id': targetStationId,
                            'name': _nameController.text.trim(),
                            'connector_type': _selectedConnector ?? 'CCS2',
                            'power_kw': _outputPower.round(),
                          });
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Charger ${_nameController.text} added successfully!'),
                              backgroundColor: const Color(0xFF006C49),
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
                        backgroundColor: const Color(0xFF006C49),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Next',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 6),
                          Icon(Icons.arrow_forward_rounded, size: 16, color: Colors.white),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderBanner() {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 120,
            width: double.infinity,
            child: Image.asset(
              'assets/images/greenvolt_station.jpg',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                color: const Color(0xFF0F172A),
                child: const Center(
                  child: Icon(Icons.bolt, color: Colors.white, size: 40),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF006C49), shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Container(width: 8, height: 8, decoration: BoxDecoration(color: const Color(0xFF006C49).withValues(alpha: 0.3), shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Container(width: 8, height: 8, decoration: BoxDecoration(color: const Color(0xFF006C49).withValues(alpha: 0.3), shape: BoxShape.circle)),
          ],
        ),
      ],
    );
  }
}
