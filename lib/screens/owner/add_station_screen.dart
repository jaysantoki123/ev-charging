import 'package:flutter/material.dart';
import '../../widgets/app_overflow_menu.dart';
import '../../services/api_service.dart';
import '../../services/session_manager.dart';

class AddStationScreen extends StatefulWidget {
  const AddStationScreen({super.key});

  @override
  State<AddStationScreen> createState() => _AddStationScreenState();
}

class _AddStationScreenState extends State<AddStationScreen> {
  final TextEditingController _nameController =
      TextEditingController(text: 'GreenCharge Downtown Hub');
  final TextEditingController _addressController =
      TextEditingController(text: '723 Energy Way');
  final TextEditingController _cityController =
      TextEditingController(text: 'Palo Alto');
  final TextEditingController _zipController =
      TextEditingController(text: '94301');

  bool _is24x7 = true;
  String _accessType = 'Public';

  bool _hasWifi = true;
  bool _hasCafe = false;
  bool _hasRestrooms = true;
  bool _hasShopping = false;

  bool _hasUploadedImage = false;

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _zipController.dispose();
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
          'Add New Station',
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
            // ─── Stepper 1 of 4 Header ───
            _buildStepperHeader(),
            const SizedBox(height: 16),

            // ─── Section 1: Location Identity ───
            _buildSectionHeader(Icons.location_on_outlined, 'Location Identity'),
            const SizedBox(height: 8),
            _buildLocationIdentityCard(),
            const SizedBox(height: 20),

            // ─── Section 2: Availability ───
            _buildSectionHeader(Icons.access_time_rounded, 'Availability'),
            const SizedBox(height: 8),
            _buildAvailabilityCard(),
            const SizedBox(height: 20),

            // ─── Section 3: Amenities ───
            _buildSectionHeader(Icons.local_cafe_outlined, 'Amenities'),
            const SizedBox(height: 8),
            _buildAmenitiesCard(),
            const SizedBox(height: 20),

            // ─── Section 4: Station Visuals ───
            _buildSectionHeader(Icons.image_outlined, 'Station Visuals'),
            const SizedBox(height: 8),
            _buildStationVisualsCard(),
            const SizedBox(height: 24),

            // ─── Bottom Actions ───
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
                  flex: 2,
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () async {
                        final name = _nameController.text.trim();
                        final addr = '${_addressController.text.trim()}, ${_cityController.text.trim()}';
                        if (name.isEmpty) return;
                        try {
                          await ApiService.createStation({
                            'owner_id': SessionManager.userId,
                            'name': name,
                            'address': addr,
                            'open_hours': _is24x7 ? '24/7 Open' : '06:00 AM - 11:00 PM',
                            'amenities': [
                              if (_hasWifi) 'WiFi',
                              if (_hasCafe) 'Cafe',
                              if (_hasRestrooms) 'Restroom',
                              if (_hasShopping) 'Shopping',
                            ].join(', '),
                          });
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Station "$name" registered successfully!'),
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
                            'Create Station',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14.5,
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

  Widget _buildStepperHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2EBE2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'STEP 1 OF 4',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF006C49),
                  letterSpacing: 0.6,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Station Details',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF141E17),
                ),
              ),
            ],
          ),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFEBF7F0),
              border: Border.all(color: const Color(0xFF006C49), width: 2),
            ),
            child: const Center(
              child: Text(
                '1/4',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF006C49),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xFFEBF7F0),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: const Color(0xFF006C49)),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 14.5,
            fontWeight: FontWeight.w800,
            color: Color(0xFF141E17),
          ),
        ),
      ],
    );
  }

  Widget _buildLocationIdentityCard() {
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
          const Text('Station Name', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
          const SizedBox(height: 6),
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              isDense: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
          const SizedBox(height: 12),
          const Text('Street Address', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
          const SizedBox(height: 6),
          TextField(
            controller: _addressController,
            decoration: InputDecoration(
              isDense: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('City', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _cityController,
                      decoration: InputDecoration(
                        isDense: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        contentPadding: const EdgeInsets.all(12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Zip Code', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _zipController,
                      decoration: InputDecoration(
                        isDense: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        contentPadding: const EdgeInsets.all(12),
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

  Widget _buildAvailabilityCard() {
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
            children: [
              ChoiceChip(
                label: const Text('24/7 Access'),
                selected: _is24x7,
                selectedColor: const Color(0xFF006C49),
                backgroundColor: Colors.white,
                labelStyle: TextStyle(
                  color: _is24x7 ? Colors.white : const Color(0xFF475569),
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                onSelected: (val) => setState(() => _is24x7 = true),
                showCheckmark: false,
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Custom Schedule'),
                selected: !_is24x7,
                selectedColor: const Color(0xFF006C49),
                backgroundColor: Colors.white,
                labelStyle: TextStyle(
                  color: !_is24x7 ? Colors.white : const Color(0xFF475569),
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                onSelected: (val) => setState(() => _is24x7 = false),
                showCheckmark: false,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text('Mon - Fri', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
                    Text('08:00 AM - 10:00 PM', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF141E17))),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text('Sat - Sun', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
                    Text('10:00 AM - 08:00 PM', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF141E17))),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Text('Access Type', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            initialValue: _accessType,
            decoration: InputDecoration(
              isDense: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              contentPadding: const EdgeInsets.all(12),
            ),
            items: ['Public', 'Semi-Private (Residents/Tenants)', 'Fleet Exclusive']
                .map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 13))))
                .toList(),
            onChanged: (val) {
              if (val != null) setState(() => _accessType = val);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAmenitiesCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2EBE2)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: const Text('WiFi', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  value: _hasWifi,
                  activeColor: const Color(0xFF006C49),
                  onChanged: (val) => setState(() => _hasWifi = val ?? false),
                ),
              ),
              Expanded(
                child: CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: const Text('Cafe', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  value: _hasCafe,
                  activeColor: const Color(0xFF006C49),
                  onChanged: (val) => setState(() => _hasCafe = val ?? false),
                ),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: const Text('Restrooms', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  value: _hasRestrooms,
                  activeColor: const Color(0xFF006C49),
                  onChanged: (val) => setState(() => _hasRestrooms = val ?? false),
                ),
              ),
              Expanded(
                child: CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: const Text('Shopping', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  value: _hasShopping,
                  activeColor: const Color(0xFF006C49),
                  onChanged: (val) => setState(() => _hasShopping = val ?? false),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStationVisualsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFBBF7D0), style: BorderStyle.solid),
      ),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFEBF7F0),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.cloud_upload_outlined, color: Color(0xFF006C49), size: 24),
          ),
          const SizedBox(height: 8),
          const Text(
            'Upload Station Cover Photo',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF141E17),
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'PNG or JPG, max 10MB',
            style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              setState(() => _hasUploadedImage = true);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Station photo selected from gallery')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _hasUploadedImage ? const Color(0xFF006C49) : const Color(0xFFF1F5F9),
              foregroundColor: _hasUploadedImage ? Colors.white : const Color(0xFF1E293B),
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            child: Text(
              _hasUploadedImage ? 'Photo Attached ✓' : 'Choose File',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
