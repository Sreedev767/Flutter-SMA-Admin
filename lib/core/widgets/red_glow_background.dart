import 'package:flutter/material.dart';

class RedGlowBackground extends StatelessWidget {
  const RedGlowBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF000000),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -100,
            right: -100,
            width: MediaQuery.of(context).size.width * 1.2,
            height: MediaQuery.of(context).size.height * 0.65,
            child: Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: Alignment(0.4, -0.2),
                  radius: 0.85,
                  colors: [
                    Color(0xFFE11D48), // Vibrant crimson red glow
                    Color(0xFFBE123C),
                    Color(0xFF881337),
                    Color(0xFF4C0519),
                    Color(0xFF000000),
                  ],
                  stops: [0.0, 0.25, 0.5, 0.75, 1.0],
                ),
              ),
            ),
          ),
          Positioned(
            top: -50,
            left: -80,
            width: MediaQuery.of(context).size.width * 0.9,
            height: MediaQuery.of(context).size.height * 0.5,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 0.7,
                  colors: [
                    const Color(0xFFDC2626).withValues(alpha: 0.6),
                    const Color(0xFF991B1B).withValues(alpha: 0.3),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
