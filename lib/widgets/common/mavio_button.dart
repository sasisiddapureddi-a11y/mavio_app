import 'package:flutter/material.dart';
import '../../config/theme.dart';

enum MavioButtonVariant { primary, secondary, ghost }

class MavioButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final MavioButtonVariant variant;
  final bool isLoading;
  final double? width;

  const MavioButton({
    super.key,
    required this.label,
    this.onTap,
    this.variant = MavioButtonVariant.primary,
    this.isLoading = false,
    this.width,
  });

  @override
  State<MavioButton> createState() => _MavioButtonState();
}

class _MavioButtonState extends State<MavioButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.97).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onTap == null || widget.isLoading;
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) => _ctrl.reverse(),
      onTapCancel: () => _ctrl.reverse(),
      onTap: disabled ? null : widget.onTap,
      child: AnimatedBuilder(
        animation: _scale,
        builder: (_, child) =>
            Transform.scale(scale: _scale.value, child: child),
        child: Opacity(
          opacity: disabled ? 0.55 : 1.0,
          child: Container(
            width: widget.width,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: _decoration(),
            alignment: Alignment.center,
            child: widget.isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    widget.label,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      letterSpacing: 0.3,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  BoxDecoration _decoration() {
    switch (widget.variant) {
      case MavioButtonVariant.primary:
        return BoxDecoration(
          gradient: MavioGradients.brand,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: Color(0x60FF6B00),
              blurRadius: 24,
              offset: Offset(0, 8),
            )
          ],
        );
      case MavioButtonVariant.secondary:
        return BoxDecoration(
          border: Border.all(color: MavioColors.saffron),
          borderRadius: BorderRadius.circular(14),
        );
      case MavioButtonVariant.ghost:
        return BoxDecoration(
          border: Border.all(color: MavioColors.glassBorder),
          borderRadius: BorderRadius.circular(14),
        );
    }
  }
}
