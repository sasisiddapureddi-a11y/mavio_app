import 'package:flutter/material.dart';
import '../../../config/theme.dart';
import '../../../models/festival_model.dart';
import '../../../widgets/common/mavio_loader.dart';
import '../../../widgets/common/pattern_overlay.dart';

class FestivalBanner extends StatelessWidget {
  final FestivalModel festival;

  const FestivalBanner({super.key, required this.festival});

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Container(
        decoration: const BoxDecoration(gradient: MavioGradients.festive),
        child: Stack(
          children: [
            const PatternOverlay(opacity: 0.07),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 36),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const MavioLogoWidget(size: 64),
                  const SizedBox(height: 28),
                  if (festival.teluguName.isNotEmpty)
                    Text(
                      festival.teluguName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.4,
                      ),
                    ),
                  const SizedBox(height: 10),
                  Text(
                    festival.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      color: MavioColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 28, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.28)),
                    ),
                    child: const Text(
                      '🎊  Share Wishes',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
