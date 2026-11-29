import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class EditStationScreen extends StatefulWidget {
  final int stationId;
  final String stationName;

  const EditStationScreen({
    super.key,
    this.stationId = 1,
    this.stationName = 'VoltHub Central',
  });

  @override
  State<EditStationScreen> createState() => _EditStationScreenState();
}

class _EditStationScreenState extends State<EditStationScreen> {
  late String _stationName;
  String _location = '242 Innovation Way, Silicon Valley, CA';
  String _operationalHours = 'Open 24/7';
  String _hardwareConnectors = '8x CCS Combo 2, 2x CHAdeMO';
  String _outputPower = 'Up to 350 kW Ultra-Fast';
  String _loadManagement = 'Dynamic balancing enabled';
  bool _publicVisibility = true;

  @override
  void initState() {
    super.initState();
    _stationName = widget.stationName;
  }

  void _editField({
    required String title,
    required String currentValue,
    required Function(String) onSaved,
  }) {
    final controller = TextEditingController(text: currentValue);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Edit $title',
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF141E17),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              autofocus: true,
              decoration: InputDecoration(
                labelText: title,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  onSaved(controller.text);
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF006C49),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Update', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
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
        title: Text(
          'Edit Station: $_stationName',
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF141E17),
          ),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: ElevatedButton(
              onPressed: () async {
                try {
                  await ApiService.updateStation(widget.stationId, {
                    'name': _stationName,
                    'address': _location,
                    'is_online': _publicVisibility,
                  });
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Station $_stationName settings saved successfully!')),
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
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                elevation: 0,
              ),
              child: const Text(
                'Save',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Cover Photo with "Change Cover" pill ───
            _buildCoverPhoto(),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ─── Station Integrity Card ───
                  _buildStationIntegrityCard(),
                  const SizedBox(height: 20),

                  // ─── Basic Info ───
                  _buildSectionHeader('Basic Info'),
                  const SizedBox(height: 10),
                  _buildInfoCard([
                    _buildSettingsTile(
                      label: 'Station Name',
                      value: _stationName,
                      onTap: () {
                        _editField(
                          title: 'Station Name',
                          currentValue: _stationName,
                          onSaved: (val) => setState(() => _stationName = val),
                        );
                      },
                    ),
                    const Divider(height: 1, color: Color(0xFFF1F5F1)),
                    _buildSettingsTile(
                      label: 'Location',
                      value: _location,
                      onTap: () {
                        _editField(
                          title: 'Location',
                          currentValue: _location,
                          onSaved: (val) => setState(() => _location = val),
                        );
                      },
                    ),
                    const Divider(height: 1, color: Color(0xFFF1F5F1)),
                    _buildSettingsTile(
                      label: 'Operational Hours',
                      value: _operationalHours,
                      onTap: () {
                        _editField(
                          title: 'Operational Hours',
                          currentValue: _operationalHours,
                          onSaved: (val) => setState(() => _operationalHours = val),
                        );
                      },
                    ),
                  ]),
                  const SizedBox(height: 20),

                  // ─── Charger Configuration ───
                  _buildSectionHeader('Charger Configuration'),
                  const SizedBox(height: 10),
                  _buildInfoCard([
                    _buildSettingsTile(
                      label: 'Hardware & Connectors',
                      value: _hardwareConnectors,
                      onTap: () {
                        _editField(
                          title: 'Hardware & Connectors',
                          currentValue: _hardwareConnectors,
                          onSaved: (val) => setState(() => _hardwareConnectors = val),
                        );
                      },
                    ),
                    const Divider(height: 1, color: Color(0xFFF1F5F1)),
                    _buildSettingsTile(
                      label: 'Output Power',
                      value: _outputPower,
                      onTap: () {
                        _editField(
                          title: 'Output Power',
                          currentValue: _outputPower,
                          onSaved: (val) => setState(() => _outputPower = val),
                        );
                      },
                    ),
                    const Divider(height: 1, color: Color(0xFFF1F5F1)),
                    _buildSettingsTile(
                      label: 'Load Management',
                      value: _loadManagement,
                      onTap: () {
                        _editField(
                          title: 'Load Management',
                          currentValue: _loadManagement,
                          onSaved: (val) => setState(() => _loadManagement = val),
                        );
                      },
                    ),
                  ]),
                  const SizedBox(height: 20),

                  // ─── Advanced Settings ───
                  _buildSectionHeader('Advanced Settings'),
                  const SizedBox(height: 10),
                  _buildInfoCard([
                    // Public Visibility Toggle
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  'Public Visibility',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF141E17),
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Visible to all roaming partners',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 12,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch.adaptive(
                            value: _publicVisibility,
                            activeTrackColor: const Color(0xFF006C49),
                            onChanged: (val) {
                              setState(() => _publicVisibility = val);
                            },
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: Color(0xFFF1F5F1)),
                    _buildSettingsTile(
                      label: 'API & Webhooks',
                      value: 'Manage integration endpoints',
                      isSubtitleValue: true,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Opening Webhooks Management...')),
                        );
                      },
                    ),
                    const Divider(height: 1, color: Color(0xFFF1F5F1)),
                    _buildSettingsTile(
                      label: 'Decommission Station',
                      value: 'Permanently remove from network',
                      isSubtitleValue: true,
                      isDestructive: true,
                      onTap: () {
                        _showDecommissionDialog();
                      },
                    ),
                  ]),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCoverPhoto() {
    return Stack(
      children: [
        SizedBox(
          height: 170,
          width: double.infinity,
          child: Image.asset(
            'assets/images/greenvolt_station.jpg',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              color: const Color(0xFF1E293B),
              child: const Center(
                child: Icon(Icons.ev_station, color: Colors.white54, size: 48),
              ),
            ),
          ),
        ),
        Container(
          height: 170,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.15),
                Colors.black.withValues(alpha: 0.55),
              ],
            ),
          ),
        ),
        Positioned(
          bottom: 14,
          right: 16,
          child: ElevatedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Photo picker opened')),
              );
            },
            icon: const Icon(Icons.camera_alt_outlined, size: 16, color: Colors.white),
            label: const Text(
              'Change Cover',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black.withValues(alpha: 0.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: Colors.white38),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              elevation: 0,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStationIntegrityCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2EBE2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'Station Integrity',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF141E17),
                ),
              ),
              Text(
                '85%',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF006C49),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: const LinearProgressIndicator(
              value: 0.85,
              minHeight: 6,
              backgroundColor: Color(0xFFE2EBE2),
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF10B981)),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Add high-resolution photos to reach 100% and boost visibility.',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11.5,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: Color(0xFF141E17),
      ),
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2EBE2)),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildSettingsTile({
    required String label,
    required String value,
    bool isSubtitleValue = false,
    bool isDestructive = false,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: isSubtitleValue
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: isDestructive ? const Color(0xFFDC2626) : const Color(0xFF141E17),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          value,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            color: isDestructive ? const Color(0xFFEF4444) : const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          label,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            value,
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF141E17),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right,
              size: 18,
              color: isDestructive ? const Color(0xFFDC2626) : const Color(0xFF94A3B8),
            ),
          ],
        ),
      ),
    );
  }

  void _showDecommissionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Decommission Station?'),
        content: const Text(
          'This will permanently take this station offline from all consumer apps and billing networks. Are you sure you wish to proceed?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Station decommission request filed.')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
            child: const Text('Decommission', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
