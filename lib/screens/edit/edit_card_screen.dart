import 'dart:io';
import 'dart:ui' as ui;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import '../../config/app_fonts.dart';
import '../../config/theme.dart';
import '../../models/card_model.dart';
import '../../providers/interactions_provider.dart';
import '../../widgets/common/pattern_overlay.dart';

class EditCardScreen extends ConsumerStatefulWidget {
  final CardModel card;
  const EditCardScreen({super.key, required this.card});

  @override
  ConsumerState<EditCardScreen> createState() => _EditCardScreenState();
}

class _EditCardScreenState extends ConsumerState<EditCardScreen> {
  final _messageCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _previewKey = GlobalKey();
  File? _friendPhoto;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.card.tags.isNotEmpty) {
      _messageCtrl.text = widget.card.tags.first;
    }
  }

  @override
  void dispose() {
    _messageCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final xFile = await picker.pickImage(source: ImageSource.gallery);
    if (xFile != null) {
      setState(() => _friendPhoto = File(xFile.path));
    }
  }

  Future<void> _download() async {
    final ctx = _previewKey.currentContext;
    if (ctx == null) return;
    setState(() => _saving = true);
    try {
      final boundary = ctx.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData != null) {
        final tempDir = await getTemporaryDirectory();
        final file = File(
            '${tempDir.path}/mavio_edit_${DateTime.now().millisecondsSinceEpoch}.png');
        await file.writeAsBytes(byteData.buffer.asUint8List());
        await Gal.putImage(file.path, album: 'Mavio');
        try { await file.delete(); } catch (_) {}
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saved to gallery! ✓')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  // Added error handling for sharing
  Future<void> _shareWhatsApp() async {
    final ctx = _previewKey.currentContext;
    if (ctx == null) return;
    setState(() => _saving = true);
    try {
      final boundary = ctx.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData != null) {
        final directory = await getApplicationDocumentsDirectory();
        final file = File('${directory.path}/card.png');
        await file.writeAsBytes(byteData.buffer.asUint8List());
        await Share.shareXFiles([XFile(file.path)], text: 'Check out this card!');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to share: $e')),
      );
    } finally {
      setState(() => _saving = false);
    }
    ref.read(interactionServiceProvider).trackInteraction(widget.card.id, 'share');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MavioColors.inkDeep,
      body: Column(
        children: [
          // AppBar
          SafeArea(
            bottom: false,
            child: Container(
              color: const Color(0xF50A0714),
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: MavioColors.glass,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: MavioColors.glassBorder),
                      ),
                      child: const Icon(Icons.chevron_left,
                          color: MavioColors.textSecondary, size: 20),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Edit Card',
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white),
                    ),
                  ),
                  const Text(
                    'Preview',
                    style: TextStyle(
                        fontSize: 12,
                        color: MavioColors.saffron,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),

          // Scrollable body
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Card preview
                ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: RepaintBoundary(
                    key: _previewKey,
                    child: SizedBox(
                      height: 280,
                      child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CachedNetworkImage(
                          imageUrl: widget.card.imageUrl,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) => Container(
                            decoration: const BoxDecoration(
                              gradient: MavioGradients.c3,
                            ),
                          ),
                        ),
                        const PatternOverlay(opacity: 0.06),

                        // Friend photo overlay
                        Center(
                          child: GestureDetector(
                            onTap: _pickPhoto,
                            child: Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.10),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.30),
                                  width: 2,
                                  strokeAlign: BorderSide.strokeAlignOutside,
                                ),
                                image: _friendPhoto != null
                                    ? DecorationImage(
                                        image: FileImage(_friendPhoto!),
                                        fit: BoxFit.cover,
                                      )
                                    : null,
                              ),
                              child: _friendPhoto == null
                                  ? Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.camera_alt_outlined,
                                            color: Colors.white54, size: 24),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Add Photo',
                                          style: TextStyle(
                                            fontSize: 8,
                                            color: Colors.white
                                                .withValues(alpha: 0.45),
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ],
                                    )
                                  : null,
                            ),
                          ),
                        ),

                        // Bottom text overlay
                        Positioned(
                          bottom: 16,
                          left: 16,
                          right: 16,
                          child: Column(
                            children: [
                              if (_messageCtrl.text.isNotEmpty)
                                Text(
                                  '"${_messageCtrl.text}"',
                                  textAlign: TextAlign.center,
                                  style: AppFonts.styleForLanguage(
                                    languageCode: widget.card.language.code,
                                    fontSize: 13,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              if (_nameCtrl.text.isNotEmpty)
                                Text(
                                  '— ${_nameCtrl.text}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.white.withValues(alpha: 0.55),
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                            ],
                          ),
                        ),

                        // Watermark
                        Positioned(
                          bottom: 14,
                          right: 18,
                          child: Text(
                            'mavio',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.white.withValues(alpha: 0.15),
                              fontStyle: FontStyle.italic,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Wish message field
                const _FieldLabel('WISH MESSAGE'),
                const SizedBox(height: 8),
                _InputField(
                  controller: _messageCtrl,
                  hint: 'Enter your wish message...',
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 14),

                // Name field
                const _FieldLabel('YOUR NAME'),
                const SizedBox(height: 8),
                _InputField(
                  controller: _nameCtrl,
                  hint: 'From...',
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 14),

                // Photo upload row
                const _FieldLabel("FRIEND'S PHOTO"),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _pickPhoto,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 13),
                    decoration: BoxDecoration(
                      color: MavioColors.glass,
                      border: Border.all(
                          color: MavioColors.glassBorder,
                          style: BorderStyle.solid),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.upload_outlined,
                            color: MavioColors.textMuted, size: 18),
                        const SizedBox(width: 12),
                        Text(
                          _friendPhoto != null
                              ? 'Photo selected ✓'
                              : 'Upload from gallery',
                          style: const TextStyle(
                              fontSize: 13, color: MavioColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),

                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: _saving ? null : _download,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          decoration: BoxDecoration(
                            color: MavioColors.glass,
                            border: Border.all(color: MavioColors.glassBorder),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          alignment: Alignment.center,
                          child: _saving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white),
                                )
                              : const Text(
                                  '⬇  Download',
                                  style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white),
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: GestureDetector(
                        onTap: _shareWhatsApp,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          decoration: BoxDecoration(
                            gradient: MavioGradients.brand,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: const [
                              BoxShadow(
                                  color: Color(0x60FF6B00),
                                  blurRadius: 28,
                                  offset: Offset(0, 10))
                            ],
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            '💬  Share on WhatsApp',
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.white),
                          ),
                        ),
                      ),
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
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 10,
        color: MavioColors.textMuted,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.0,
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;

  const _InputField({
    required this.controller,
    required this.hint,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: MavioColors.glass,
        border: Border.all(color: MavioColors.glassBorder),
        borderRadius: BorderRadius.circular(14),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: const TextStyle(color: Colors.white, fontSize: 13),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: MavioColors.textMuted, fontSize: 13),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        ),
      ),
    );
  }
}
