import 'package:flutter/material.dart';
import '../theme/kinetic_design_system.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KineticColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildSliverAppBar(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: KineticSpacing.containerPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: KineticSpacing.stackGapLg),
                  _buildProfileCard(),
                  const SizedBox(height: 32),
                  _buildSectionTitle('Dashboard'),
                  const SizedBox(height: KineticSpacing.stackGapMd),
                  _buildStatsGrid(),
                  const SizedBox(height: 32),
                  _buildSectionTitle('My Account'),
                  const SizedBox(height: KineticSpacing.stackGapMd),
                  _buildAccountMenu(),
                  const SizedBox(height: 32),
                  _buildChargingSummaryCard(),
                  const SizedBox(height: 48),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      backgroundColor: KineticColors.background,
      elevation: 0,
      scrolledUnderElevation: 0,
      pinned: true,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: KineticColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.person_outline, color: KineticColors.primary, size: 24),
          ),
          const SizedBox(width: 12),
          Text(
            'Profile',
            style: KineticTypography.headlineMd(color: KineticColors.onSurface),
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16.0),
          child: IconButton(
            style: IconButton.styleFrom(
              backgroundColor: KineticColors.surfaceContainerLowest,
              elevation: 4,
              shadowColor: Colors.black.withValues(alpha: 0.05),
              shape: RoundedRectangleBorder(borderRadius: KineticRadius.mdRadius),
            ),
            icon: const Icon(Icons.settings_outlined, color: KineticColors.onSurfaceVariant),
            onPressed: () {},
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: KineticTypography.titleSm(color: KineticColors.onSurface),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: KineticColors.surfaceContainerLowest,
        borderRadius: KineticRadius.xlRadius,
        boxShadow: [
          BoxShadow(
            color: KineticColors.primary.withValues(alpha: 0.05),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          Container(
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [KineticColors.primaryContainer, KineticColors.primary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
            ),
            child: const CircleAvatar(
              radius: 40,
              backgroundImage: NetworkImage(
                  'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?ixlib=rb-1.2.1&auto=format&fit=crop&w=300&q=80'),
            ),
          ),
          const SizedBox(width: 20),
          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Jay Santoki',
                  style: KineticTypography.headlineMd(color: KineticColors.onSurface),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: KineticColors.primary.withValues(alpha: 0.1),
                    borderRadius: KineticRadius.fullRadius,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star_rounded, size: 14, color: KineticColors.primary),
                      const SizedBox(width: 4),
                      Text(
                        'EV Enthusiast',
                        style: KineticTypography.labelCaps(color: KineticColors.primary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(Icons.mail_rounded, size: 14, color: KineticColors.outline),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'jay@rku.ac.in',
                        style: KineticTypography.bodySm(color: KineticColors.onSurfaceVariant),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.phone_rounded, size: 14, color: KineticColors.outline),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '+91 98765 43210',
                        style: KineticTypography.bodySm(color: KineticColors.onSurfaceVariant),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {},
                    style: FilledButton.styleFrom(
                      backgroundColor: KineticColors.surfaceContainerHigh,
                      foregroundColor: KineticColors.onSurface,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: KineticRadius.lgRadius,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text(
                      'Edit Profile',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14.0,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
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

  Widget _buildStatsGrid() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      clipBehavior: Clip.none,
      child: Row(
        children: [
          SizedBox(
            width: 160,
            height: 170,
            child: _buildStatCard(
              icon: Icons.calendar_month_rounded,
              iconColor: const Color(0xFF6366F1), // Indigo
              iconBgColor: const Color(0xFF6366F1).withValues(alpha: 0.12),
              value: '18',
              label: 'Bookings',
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 160,
            height: 170,
            child: _buildStatCard(
              icon: Icons.bolt_rounded,
              iconColor: KineticColors.primary,
              iconBgColor: KineticColors.primary.withValues(alpha: 0.12),
              value: '16',
              label: 'Sessions',
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 160,
            height: 170,
            child: _buildStatCard(
              icon: Icons.ev_station_rounded,
              iconColor: const Color(0xFFF43F5E), // Rose
              iconBgColor: const Color(0xFFF43F5E).withValues(alpha: 0.12),
              value: '248',
              unit: 'kWh',
              label: 'Energy',
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 160,
            height: 170,
            child: _buildStatCard(
              icon: Icons.star_rounded,
              iconColor: const Color(0xFF8B5CF6), // Violet
              iconBgColor: const Color(0xFF8B5CF6).withValues(alpha: 0.12),
              value: '12',
              label: 'Reviews',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String value,
    String? unit,
    required String label,
  }) {
    return Container(
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: KineticColors.surfaceContainerLowest,
        borderRadius: KineticRadius.xlRadius,
        boxShadow: [
          BoxShadow(
            color: iconColor.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Watermark icon
          Positioned(
            right: -20,
            bottom: -10,
            child: Icon(
              icon,
              size: 90,
              color: iconColor.withValues(alpha: 0.06),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    borderRadius: KineticRadius.lgRadius,
                  ),
                  child: Icon(icon, color: iconColor, size: 22),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          value,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 30.0,
                            fontWeight: FontWeight.w800,
                            color: KineticColors.onSurface,
                            letterSpacing: -1.0,
                          ),
                        ),
                        if (unit != null) ...[
                          const SizedBox(width: 4),
                          Text(
                            unit,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14.0,
                              fontWeight: FontWeight.w700,
                              color: iconColor.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      style: KineticTypography.bodySm(color: KineticColors.onSurfaceVariant),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountMenu() {
    return Container(
      decoration: BoxDecoration(
        color: KineticColors.surfaceContainerLowest,
        borderRadius: KineticRadius.xlRadius,
        border: Border.all(color: KineticColors.surfaceContainerHighest, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildMenuItem(Icons.person_rounded, 'Personal Information', isFirst: true),
          _buildDivider(),
          _buildMenuItem(Icons.payment_rounded, 'Payment Methods'),
          _buildDivider(),
          _buildMenuItem(Icons.notifications_rounded, 'Notification Settings'),
          _buildDivider(),
          _buildMenuItem(Icons.lock_rounded, 'Change Password', isLast: true),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.only(left: 64, right: 24),
      child: Divider(
        height: 1,
        thickness: 1,
        color: KineticColors.surfaceContainerHighest.withValues(alpha: 0.5),
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String label, {bool isFirst = false, bool isLast = false}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.vertical(
          top: isFirst ? KineticRadius.xlRadius.topLeft : Radius.zero,
          bottom: isLast ? KineticRadius.xlRadius.bottomLeft : Radius.zero,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: KineticColors.surfaceContainerHigh.withValues(alpha: 0.5),
                  borderRadius: KineticRadius.mdRadius,
                ),
                child: Icon(icon, size: 22, color: KineticColors.onSurfaceVariant),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16.0,
                    fontWeight: FontWeight.w600,
                    color: KineticColors.onSurface,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: KineticColors.surfaceContainerLowest,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    )
                  ]
                ),
                child: const Icon(Icons.chevron_right_rounded, size: 20, color: KineticColors.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChargingSummaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [KineticColors.inverseSurface, Color(0xFF1A1F1B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: KineticRadius.xlRadius,
        boxShadow: [
          BoxShadow(
            color: KineticColors.inverseSurface.withValues(alpha: 0.3),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            bottom: -20,
            child: Icon(
              Icons.ev_station_rounded,
              size: 120,
              color: Colors.white.withValues(alpha: 0.05),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Charging Summary',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 18.0,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: KineticColors.primaryContainer.withValues(alpha: 0.2),
                      borderRadius: KineticRadius.fullRadius,
                      border: Border.all(
                        color: KineticColors.primaryContainer.withValues(alpha: 0.3),
                      ),
                    ),
                    child: const Text(
                      'This Month',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12.0,
                        fontWeight: FontWeight.w600,
                        color: KineticColors.primaryContainer,
                      ),
                    ),
                  )
                ],
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TOTAL SPENT',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12.0,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                          color: Colors.white.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        '₹4,250',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 32.0,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -1.0,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    width: 1,
                    height: 50,
                    color: Colors.white.withValues(alpha: 0.15),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'LAST SESSION',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12.0,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                          color: Colors.white.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        '2 days ago',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 18.0,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: KineticColors.primaryContainer,
                    foregroundColor: KineticColors.onPrimaryContainer,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: KineticRadius.lgRadius,
                    ),
                    elevation: 0,
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'View Full History',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16.0,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward_rounded, size: 20),
                    ],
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
