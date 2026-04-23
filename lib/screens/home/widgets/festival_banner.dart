import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../config/app_fonts.dart';
import '../../../config/theme.dart';
import '../../../models/festival_model.dart';

class FestivalBanner extends StatelessWidget {
  final FestivalModel festival;
  final VoidCallback? onTap;

  const FestivalBanner({super.key, required this.festival, this.onTap});

  @override
  Widget build(BuildContext context) {
    final telugu = festival.teluguName.isNotEmpty ? festival.teluguName : '';
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              gradient: MavioGradients.festive,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black45,
                  blurRadius: 24,
                  offset: Offset(0, 10),
                )
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.20),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.auto_awesome,
                      color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (telugu.isNotEmpty)
                        Text(
                          '$telugu · ${festival.name}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFonts.styleForLanguage(
                            languageCode: 'te',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            height: 1.1,
                          ),
                        )
                      else
                        Text(
                          festival.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Baloo 2',
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.1,
                          ),
                        ),
                      const SizedBox(height: 2),
                      Text(
                        'Tap for wishes',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.88),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right,
                    color: Colors.white.withValues(alpha: 0.9), size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
