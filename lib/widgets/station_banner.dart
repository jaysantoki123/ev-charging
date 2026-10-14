import 'package:flutter/material.dart';

class StationBanner extends StatelessWidget {
  final String imagePath;
  final double height;
  final double width;
  final BorderRadius? borderRadius;
  final String? badgeText;
  final bool isFavoriteVisible;

  const StationBanner({
    super.key,
    required this.imagePath,
    this.height = 150,
    this.width = double.infinity,
    this.borderRadius,
    this.badgeText,
    this.isFavoriteVisible = true,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? const BorderRadius.vertical(top: Radius.circular(16));

    return ClipRRect(
      borderRadius: radius,
      child: SizedBox(
        height: height,
        width: width,
        child: Stack(
          children: [
            // Image with fallback
            Positioned.fill(
              child: Image.asset(
                imagePath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  // Fallback 1: Pre-existing asset from original clone
                  return Image.asset(
                    'assets/images/ev_station_banner.png',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error2, stackTrace2) {
                      // Fallback 2: High-tech glowing neon EV charging station illustration
                      return _buildArtisticFallback();
                    },
                  );
                },
              ),
            ),

            // Top Badge if provided
            if (badgeText != null)
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.75),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.bolt,
                        size: 13,
                        color: Color(0xFF10B981),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        badgeText!,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Favorite Icon if visible
            if (isFavoriteVisible)
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.favorite_border_rounded,
                    size: 18,
                    color: Color(0xFF16201A),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildArtisticFallback() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0F172A),
            Color(0xFF064E3B),
            Color(0xFF022C22),
          ],
        ),
      ),
      child: Stack(
        children: [
          // Neon roof canopy line
          Positioned(
            top: 20,
            left: 20,
            right: 20,
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFF10B981),
                borderRadius: BorderRadius.circular(2),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF10B981).withOpacity(0.8),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF006C49).withOpacity(0.3),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFF10B981).withOpacity(0.4)),
                  ),
                  child: const Icon(
                    Icons.ev_station_rounded,
                    color: Color(0xFF10B981),
                    size: 32,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'VoltNetwork Hub',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white70,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
