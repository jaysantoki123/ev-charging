import 'package:flutter/material.dart';
import '../../widgets/app_overflow_menu.dart';

class StationScheduleScreen extends StatefulWidget {
  final String stationName;

  const StationScheduleScreen({
    super.key,
    this.stationName = 'Downtown Hub - Block A',
  });

  @override
  State<StationScheduleScreen> createState() => _StationScheduleScreenState();
}

class _StationScheduleScreenState extends State<StationScheduleScreen> {
  bool _alwaysOpen = false;
  bool _emergencyClosure = false;

  final List<Map<String, dynamic>> _days = [
    {
      'day': 'Monday',
      'isOpen': true,
      'opens': '06:00 AM',
      'closes': '10:00 PM',
    },
    {
      'day': 'Tuesday',
      'isOpen': true,
      'opens': '06:00 AM',
      'closes': '10:00 PM',
    },
    {
      'day': 'Wednesday',
      'isOpen': true,
      'opens': '06:00 AM',
      'closes': '10:00 PM',
    },
    {
      'day': 'Thursday',
      'isOpen': true,
      'opens': '06:00 AM',
      'closes': '10:00 PM',
    },
    {
      'day': 'Friday',
      'isOpen': true,
      'opens': '06:00 AM',
      'closes': '10:00 PM',
    },
    {
      'day': 'Saturday',
      'isOpen': false,
      'opens': '06:00 AM',
      'closes': '10:00 PM',
    },
    {
      'day': 'Sunday',
      'isOpen': false,
      'opens': '06:00 AM',
      'closes': '10:00 PM',
    },
  ];

  void _copyMondayToAll() {
    final monday = _days.first;
    setState(() {
      for (int i = 1; i < _days.length; i++) {
        _days[i]['isOpen'] = monday['isOpen'];
        _days[i]['opens'] = monday['opens'];
        _days[i]['closes'] = monday['closes'];
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Monday schedule copied to all days!')),
    );
  }

  void _selectTime(int index, bool isOpening) async {
    final day = _days[index];
    final initialString = isOpening ? day['opens'] as String : day['closes'] as String;
    
    // Parse time
    TimeOfDay initialTime = const TimeOfDay(hour: 6, minute: 0);
    if (initialString.contains(':')) {
      final parts = initialString.split(' ')[0].split(':');
      int hour = int.tryParse(parts[0]) ?? 6;
      final minute = int.tryParse(parts[1]) ?? 0;
      if (initialString.contains('PM') && hour < 12) hour += 12;
      if (initialString.contains('AM') && hour == 12) hour = 0;
      initialTime = TimeOfDay(hour: hour, minute: minute);
    }

    final picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );

    if (picked != null && mounted) {
      final hour = picked.hourOfPeriod == 0 ? 12 : picked.hourOfPeriod;
      final minute = picked.minute.toString().padLeft(2, '0');
      final period = picked.period == DayPeriod.am ? 'AM' : 'PM';
      final formatted = '${hour.toString().padLeft(2, '0')}:$minute $period';

      setState(() {
        if (isOpening) {
          day['opens'] = formatted;
        } else {
          day['closes'] = formatted;
        }
      });
    }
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
          'Operating Hours',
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
            // ─── Header & Copy Monday Button ───
            _buildScheduleHeader(),
            const SizedBox(height: 16),

            // ─── Weekly Days List ───
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _days.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                return _buildDayCard(index);
              },
            ),
            const SizedBox(height: 20),

            // ─── Special Dates ───
            _buildSpecialDatesSection(),
            const SizedBox(height: 16),

            // ─── Current Status Box ───
            _buildCurrentStatusCard(),
            const SizedBox(height: 16),

            // ─── Global Actions ───
            _buildGlobalActionsSection(),
            const SizedBox(height: 24),

            // ─── Save Changes Button ───
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Station operating hours updated!')),
                  );
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF006C49),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: const Text(
                  'Save Changes',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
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

  Widget _buildScheduleHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Station Schedule',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Color(0xFF141E17),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Configure your weekly availability. Drivers can only book/connect charging sessions during active operating windows.',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 12.5,
            color: Color(0xFF64748B),
            height: 1.4,
          ),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: _copyMondayToAll,
          icon: const Icon(Icons.copy_rounded, size: 16, color: Color(0xFF006C49)),
          label: const Text(
            'Copy Monday to All',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF006C49),
            ),
          ),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Color(0xFF006C49)),
            backgroundColor: const Color(0xFFEBF7F0),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          ),
        ),
      ],
    );
  }

  Widget _buildDayCard(int index) {
    final day = _days[index];
    final bool isOpen = day['isOpen'] as bool;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2EBE2)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Switch.adaptive(
                value: isOpen,
                activeTrackColor: const Color(0xFF006C49),
                onChanged: (val) {
                  setState(() {
                    day['isOpen'] = val;
                  });
                },
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  day['day'] as String,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF141E17),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isOpen ? const Color(0xFFDCFCE7) : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  isOpen ? 'Open' : 'Closed',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isOpen ? const Color(0xFF16A34A) : const Color(0xFF64748B),
                  ),
                ),
              ),
            ],
          ),
          if (isOpen) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _selectTime(index, true),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.access_time, size: 16, color: Color(0xFF64748B)),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Opens',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 10,
                                  color: Color(0xFF94A3B8),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                day['opens'] as String,
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF141E17),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text('to', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () => _selectTime(index, false),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.access_time, size: 16, color: Color(0xFF64748B)),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Closes',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 10,
                                  color: Color(0xFF94A3B8),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                day['closes'] as String,
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF141E17),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSpecialDatesSection() {
    return Container(
      width: double.infinity,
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
                'Special Dates',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF141E17),
                ),
              ),
              Icon(Icons.calendar_month_outlined, size: 18, color: Color(0xFF006C49)),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'No special hours defined.',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Add Holiday Exception calendar opened')),
              );
            },
            icon: const Icon(Icons.add, size: 16, color: Color(0xFF006C49)),
            label: const Text(
              'Add Holiday Exception',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF006C49),
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFF006C49)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStatusCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFBBF7D0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            'Current Status',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF16A34A),
            ),
          ),
          SizedBox(height: 4),
          Text(
            '• STATION ONLINE',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Color(0xFF16A34A),
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Your station is currently following the Monday schedule and will close at 22:00.',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              color: Color(0xFF334155),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlobalActionsSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2EBE2)),
      ),
      child: Column(
        children: [
          SwitchListTile.adaptive(
            title: const Text(
              'Always Open (24/7)',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFF141E17),
              ),
            ),
            subtitle: const Text(
              'Overrides daily schedule and keeps station available constantly',
              style: TextStyle(fontFamily: 'Inter', fontSize: 11.5, color: Color(0xFF64748B)),
            ),
            value: _alwaysOpen,
            activeTrackColor: const Color(0xFF006C49),
            onChanged: (val) {
              setState(() => _alwaysOpen = val);
            },
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F1)),
          SwitchListTile.adaptive(
            title: const Text(
              'Emergency Closure',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFFDC2626),
              ),
            ),
            subtitle: const Text(
              'Immediately locks station and turns off roaming discovery',
              style: TextStyle(fontFamily: 'Inter', fontSize: 11.5, color: Color(0xFFDC2626)),
            ),
            value: _emergencyClosure,
            activeTrackColor: const Color(0xFFDC2626),
            onChanged: (val) {
              setState(() => _emergencyClosure = val);
            },
          ),
        ],
      ),
    );
  }
}
