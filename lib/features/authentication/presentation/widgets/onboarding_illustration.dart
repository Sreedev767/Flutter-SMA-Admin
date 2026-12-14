import 'package:flutter/material.dart';

class OnboardingIllustration extends StatelessWidget {
  final int index;
  final String? imagePath;

  const OnboardingIllustration({
    super.key,
    required this.index,
    this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 210,
        height: 220,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Background colorful geometric grid box (2x3 pattern matching reference image)
            ClipRRect(
              borderRadius: BorderRadius.circular(36),
              child: SizedBox(
                width: 290,
                height: 290,
                child: Column(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Color(0xFFE53935), // Red
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(50),
                                  bottom: Radius.circular(50),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF38A169), // Emerald Teal
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF3182CE), // Royal Blue
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFECC94B), // Warm Yellow
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFED64A6), // Soft Pink
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Color(0xFF2563EB), // Cobalt Blue
                                borderRadius: BorderRadius.only(
                                  topRight: Radius.circular(50),
                                  bottomRight: Radius.circular(50),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Character Overlay / Illustration Badge
            Positioned(
              child: _buildBadge(index),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(int pageIndex) {
    IconData icon;
    String badgeLabel;
    switch (pageIndex) {
      case 0:
        icon = Icons.domain_rounded;
        badgeLabel = 'DormIn Admin';
        break;
      case 1:
        icon = Icons.analytics_rounded;
        badgeLabel = 'Realtime Control';
        break;
      case 2:
      default:
        icon = Icons.shield_rounded;
        badgeLabel = 'Secure Portal';
        break;
    }

    return Container(
      width: 140,
      height: 140,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 28,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 56,
            color: Colors.black,
          ),
          const SizedBox(height: 4),
          Text(
            badgeLabel,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
