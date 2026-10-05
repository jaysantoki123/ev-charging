import 'package:flutter/material.dart';
import '../theme/kinetic_design_system.dart';
import 'booking_summary_screen.dart';

class BookSlotScreen extends StatefulWidget {
  final String stationName;
  final String chargerTitle;

  const BookSlotScreen({
    super.key,
    this.stationName = 'GreenGrid Central',
    this.chargerTitle = 'DC Fast Charger #01',
  });

  @override
  State<BookSlotScreen> createState() => _BookSlotScreenState();
}

class _BookSlotScreenState extends State<BookSlotScreen> {
  int _selectedDateIndex = 0;
  int _selectedTimeIndex = -1;
  int _selectedDurationIndex = 1;

  final List<String> _dates = ['Today, 24 Oct', 'Tomorrow, 25 Oct', 'Thu, 26 Oct', 'Fri, 27 Oct'];
  
  final List<String> _timeSlots = [
    '09:00 AM', '09:30 AM', '10:00 AM', '10:30 AM', 
    '11:00 AM', '11:30 AM', '12:00 PM', '12:30 PM',
    '01:00 PM', '01:30 PM', '02:00 PM', '02:30 PM'
  ];

  final List<String> _durations = ['30 Min', '1 Hour', '2 Hours', 'Custom'];

  void _proceedToSummary() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookingSummaryScreen(
          stationName: widget.stationName,
          date: _dates[_selectedDateIndex],
          time: _timeSlots[_selectedTimeIndex],
          duration: _durations[_selectedDurationIndex],
          chargerType: widget.chargerTitle,
          price: '\$12.50',
        ),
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
        iconTheme: const IconThemeData(color: KineticColors.onSurfaceVariant),
        title: const Text(
          'Book a Slot',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 18.0,
            fontWeight: FontWeight.w700,
            color: KineticColors.onSurface,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildChargerSummary(),
              const SizedBox(height: 32),
              
              _buildSectionTitle('Select Date'),
              const SizedBox(height: 12),
              _buildDateSelector(),
              
              const SizedBox(height: 32),
              
              _buildSectionTitle('Select Duration'),
              const SizedBox(height: 12),
              _buildDurationSelector(),
              
              const SizedBox(height: 32),
              
              _buildSectionTitle('Available Time Slots'),
              const SizedBox(height: 12),
              _buildTimeGrid(),
              
              const SizedBox(height: 32),
              
              _buildPriceEstimate(),
              
              const SizedBox(height: 100), // Padding for button
            ],
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: _selectedTimeIndex != -1 ? _proceedToSummary : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: _selectedTimeIndex != -1 ? KineticColors.primary : Colors.grey.shade400,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: _selectedTimeIndex != -1 ? 4 : 0,
            ),
            child: const Text(
              'CONFIRM BOOKING',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 15.0,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 1.0,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChargerSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: KineticColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: KineticColors.surfaceVariant.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: KineticColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.ev_station, color: KineticColors.primary, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.chargerTitle,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16.0,
                    fontWeight: FontWeight.w700,
                    color: KineticColors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.stationName,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13.0,
                    color: KineticColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 16.0,
        fontWeight: FontWeight.w700,
        color: KineticColors.onSurface,
      ),
    );
  }

  Widget _buildDateSelector() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(_dates.length, (index) {
          final isSelected = index == _selectedDateIndex;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedDateIndex = index;
              });
            },
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isSelected ? KineticColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? KineticColors.primary : KineticColors.surfaceVariant.withOpacity(0.5),
                ),
              ),
              child: Text(
                _dates[index],
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14.0,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? Colors.white : KineticColors.onSurfaceVariant,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildDurationSelector() {
    return Row(
      children: List.generate(_durations.length, (index) {
        final isSelected = index == _selectedDurationIndex;
        return Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                _selectedDurationIndex = index;
              });
            },
            child: Container(
              margin: EdgeInsets.only(right: index == _durations.length - 1 ? 0 : 8),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isSelected ? KineticColors.primary.withOpacity(0.1) : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? KineticColors.primary : KineticColors.surfaceVariant.withOpacity(0.5),
                ),
              ),
              child: Center(
                child: Text(
                  _durations[index],
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13.0,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    color: isSelected ? KineticColors.primary : KineticColors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildTimeGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 2.2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: _timeSlots.length,
      itemBuilder: (context, index) {
        final isSelected = index == _selectedTimeIndex;
        // Make some slots appear booked (e.g. index 2 and 5)
        final isBooked = index == 2 || index == 5;

        return GestureDetector(
          onTap: isBooked ? null : () {
            setState(() {
              _selectedTimeIndex = index;
            });
          },
          child: Container(
            decoration: BoxDecoration(
              color: isSelected 
                  ? KineticColors.primary 
                  : (isBooked ? KineticColors.surfaceVariant.withOpacity(0.2) : Colors.white),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected 
                    ? KineticColors.primary 
                    : (isBooked ? Colors.transparent : KineticColors.surfaceVariant.withOpacity(0.5)),
              ),
            ),
            child: Center(
              child: Text(
                _timeSlots[index],
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13.0,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  color: isSelected 
                      ? Colors.white 
                      : (isBooked ? KineticColors.onSurfaceVariant.withOpacity(0.4) : KineticColors.onSurface),
                  decoration: isBooked ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPriceEstimate() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF16201A), // Dark premium color
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'Estimated Cost',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14.0,
                  color: Colors.white70,
                ),
              ),
              Text(
                '\$12.50',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 18.0,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Divider(color: Colors.white.withOpacity(0.1)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'Energy Estimate',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12.0,
                  color: Colors.white54,
                ),
              ),
              Text(
                '~ 25 kWh',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12.0,
                  fontWeight: FontWeight.w600,
                  color: KineticColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
