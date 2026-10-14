import 'package:flutter/material.dart';
import '../screens/login_screen.dart';
import '../screens/main_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/owner/owner_main_screen.dart';
import '../screens/owner/owner_notifications_screen.dart';
import '../screens/owner/add_station_screen.dart';

/// Shows the confirmation modal dialog for logging out of the Driver account.
void showDriverLogoutDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (dialogCtx) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: Color(0xFFFEE2E2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.logout_rounded,
                color: Color(0xFFDC2626),
                size: 28,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Log Out of Account?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF141E17),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Are you sure you want to log out? You will need to sign back in to reserve slots, manage payments, and track EV charging history.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: Color(0xFF64748B),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(dialogCtx).pop(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: const BorderSide(color: Color(0xFFE2EBE2)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF5A5A6E),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(dialogCtx).pop();
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginScreen(initialAsOwner: false),
                        ),
                        (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      backgroundColor: const Color(0xFFDC2626),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Log Out',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

/// Shows the confirmation modal dialog for logging out of the Station Owner account.
void showOwnerLogoutDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (dialogCtx) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: Color(0xFFFEE2E2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.logout_rounded,
                color: Color(0xFFDC2626),
                size: 28,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Log Out of Station Owner?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF141E17),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Are you sure you want to log out? Real-time station telemetry, session logs, and active charger monitoring will be disconnected.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: Color(0xFF64748B),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(dialogCtx).pop(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: const BorderSide(color: Color(0xFFE2EBE2)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF5A5A6E),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(dialogCtx).pop();
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginScreen(initialAsOwner: true),
                        ),
                        (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      backgroundColor: const Color(0xFFDC2626),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Log Out',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

/// 3-Dot Overflow Menu for EV Driver Screens
class DriverOverflowMenu extends StatelessWidget {
  final Color iconColor;
  final VoidCallback? onRefresh;

  const DriverOverflowMenu({
    super.key,
    this.iconColor = const Color(0xFF16201A),
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: Icon(Icons.more_vert, color: iconColor),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 6,
      offset: const Offset(0, 44),
      onSelected: (value) {
        switch (value) {
          case 'owner_portal':
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const OwnerMainScreen()),
            );
            break;
          case 'notifications':
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const NotificationsScreen()),
            );
            break;
          case 'refresh':
            if (onRefresh != null) {
              onRefresh!();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Overview updated with latest charging telemetry'),
                  duration: Duration(seconds: 2),
                ),
              );
            }
            break;
          case 'logout':
            showDriverLogoutDialog(context);
            break;
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: 'owner_portal',
          child: Row(
            children: [
              Icon(Icons.business_rounded, size: 19, color: Color(0xFF006C49)),
              SizedBox(width: 12),
              Text(
                'Station Owner Portal',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF16201A),
                ),
              ),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'notifications',
          child: Row(
            children: [
              Icon(Icons.notifications_none_rounded, size: 19, color: Color(0xFF5B7062)),
              SizedBox(width: 12),
              Text(
                'Notifications',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF16201A),
                ),
              ),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'refresh',
          child: Row(
            children: [
              Icon(Icons.refresh_rounded, size: 19, color: Color(0xFF5B7062)),
              SizedBox(width: 12),
              Text(
                'Refresh Stations',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF16201A),
                ),
              ),
            ],
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: 'logout',
          child: Row(
            children: [
              Icon(Icons.logout_rounded, size: 19, color: Color(0xFFDC2626)),
              SizedBox(width: 12),
              Text(
                'Log Out',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFDC2626),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 3-Dot Overflow Menu for Station Owner Screens
class OwnerOverflowMenu extends StatelessWidget {
  final Color iconColor;
  final VoidCallback? onRefresh;

  const OwnerOverflowMenu({
    super.key,
    this.iconColor = const Color(0xFF141E17),
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: Icon(Icons.more_vert, color: iconColor),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 6,
      offset: const Offset(0, 44),
      onSelected: (value) {
        switch (value) {
          case 'driver_mode':
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const MainScreen()),
              );
            }
            break;
          case 'add_station':
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddStationScreen()),
            );
            break;
          case 'notifications':
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const OwnerNotificationsScreen()),
            );
            break;
          case 'sync_telemetry':
            if (onRefresh != null) {
              onRefresh!();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('OCPP 2.0.1 Live Telemetry synced'),
                  duration: Duration(seconds: 2),
                ),
              );
            }
            break;
          case 'logout':
            showOwnerLogoutDialog(context);
            break;
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: 'driver_mode',
          child: Row(
            children: [
              Icon(Icons.directions_car_rounded, size: 19, color: Color(0xFF006C49)),
              SizedBox(width: 12),
              Text(
                'Switch to Driver App',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF141E17),
                ),
              ),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'add_station',
          child: Row(
            children: [
              Icon(Icons.add_business_rounded, size: 19, color: Color(0xFF006C49)),
              SizedBox(width: 12),
              Text(
                'Add New Station',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF141E17),
                ),
              ),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'notifications',
          child: Row(
            children: [
              Icon(Icons.notifications_none_rounded, size: 19, color: Color(0xFF5B7062)),
              SizedBox(width: 12),
              Text(
                'Operator Alerts',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF141E17),
                ),
              ),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'sync_telemetry',
          child: Row(
            children: [
              Icon(Icons.sync_rounded, size: 19, color: Color(0xFF5B7062)),
              SizedBox(width: 12),
              Text(
                'Sync Live Telemetry',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF141E17),
                ),
              ),
            ],
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: 'logout',
          child: Row(
            children: [
              Icon(Icons.logout_rounded, size: 19, color: Color(0xFFDC2626)),
              SizedBox(width: 12),
              Text(
                'Log Out of Station Owner',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFDC2626),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
