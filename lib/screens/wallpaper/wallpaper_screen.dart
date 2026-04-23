import 'dart:async';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../../config/constants.dart';
import '../../config/theme.dart';
import '../../models/card_model.dart';

class WallpaperScreen extends StatefulWidget {
  final CardModel card;
  const WallpaperScreen({super.key, required this.card});

  @override
  State<WallpaperScreen> createState() => _WallpaperScreenState();
}

class _WallpaperScreenState extends State<WallpaperScreen> {
  static const _channel = MethodChannel('com.mavio.app/wallpaper');

  // FLAG_SYSTEM=1, FLAG_LOCK=2, both=3
  static const _flagSystem = 1;
  static const _flagLock = 2;
  static const _flagBoth = 3;

  bool _downloading = false;
  bool _setting = false;
  String? _cachedPath;

  Future<String> _downloadToTemp() async {
    if (_cachedPath != null) return _cachedPath!;
    final res = await http
        .get(Uri.parse(widget.card.imageUrl))
        .timeout(AppConstants.networkTimeout);
    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/mavio_wp_${widget.card.id}.jpg';
    await File(path).writeAsBytes(res.bodyBytes);
    _cachedPath = path;
    return path;
  }

  // Improved error handling for wallpaper setting
  Future<void> _applyWallpaper(int which) async {
    if (_setting) return;
    setState(() {
      _downloading = _cachedPath == null;
      _setting = true;
    });
    try {
      final path = await _downloadToTemp();
      setState(() => _downloading = false);
      await _channel.invokeMethod('setWallpaper', {'path': path, 'which': which});
      if (!mounted) return;
      HapticFeedback.heavyImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_snackLabel(which)),
          backgroundColor: MavioColors.saffron,
          duration: const Duration(seconds: 2),
        ),
      );
      context.pop();
    } on TimeoutException {
      _showError('Connection timed out');
    } on PlatformException catch (e) {
      _showError(e.message ?? 'Failed to set wallpaper');
    } catch (e) {
      _showError('Unexpected error: $e');
    } finally {
      setState(() => _setting = false);
    }
  }

  String _snackLabel(int which) {
    if (which == _flagBoth) return 'Wallpaper set for Home & Lock screen!';
    if (which == _flagLock) return 'Lock screen wallpaper set!';
    return 'Home screen wallpaper set!';
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: const Color(0xFFCF6679),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Full-screen image preview
          CachedNetworkImage(
            imageUrl: widget.card.imageUrl,
            fit: BoxFit.cover,
            alignment: Alignment.center,
            placeholder: (_, __) => const Center(
              child: CircularProgressIndicator(color: MavioColors.saffron),
            ),
            errorWidget: (_, __, ___) => const Center(
              child: Icon(Icons.broken_image_outlined,
                  color: Colors.white54, size: 64),
            ),
          ),

          // Top bar with back button
          Positioned(
            top: 0, left: 0, right: 0,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xCC000000), Colors.transparent],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => context.pop(),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: Colors.white.withValues(alpha: 0.18)),
                          ),
                          child: const Icon(Icons.chevron_left,
                              color: Colors.white, size: 22),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Set as Wallpaper',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Downloading indicator
          if (_downloading)
            Container(
              color: Colors.black54,
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: MavioColors.saffron),
                    SizedBox(height: 16),
                    Text('Preparing wallpaper...',
                        style: TextStyle(color: Colors.white, fontSize: 13)),
                  ],
                ),
              ),
            ),

          // Bottom action panel
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Color(0xF5000000), Colors.transparent],
                ),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Choose where to apply',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _WallpaperBtn(
                              icon: Icons.home_outlined,
                              label: 'Home Screen',
                              onTap: _setting ? null : () => _applyWallpaper(_flagSystem),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _WallpaperBtn(
                              icon: Icons.lock_outline,
                              label: 'Lock Screen',
                              onTap: _setting ? null : () => _applyWallpaper(_flagLock),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _WallpaperBtn(
                        icon: Icons.wallpaper_outlined,
                        label: 'Set for Both',
                        highlighted: true,
                        onTap: _setting ? null : () => _applyWallpaper(_flagBoth),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WallpaperBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool highlighted;
  final VoidCallback? onTap;

  const _WallpaperBtn({
    required this.icon,
    required this.label,
    this.highlighted = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedOpacity(
        opacity: onTap == null ? 0.5 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            gradient: highlighted ? MavioGradients.brand : null,
            color: highlighted ? null : Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
            border: highlighted
                ? null
                : Border.all(color: Colors.white.withValues(alpha: 0.18)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  color: Colors.white,
                  size: 18),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
