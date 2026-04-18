import 'package:flutter/material.dart';
import '../../config/theme.dart';

class MavioLoader extends StatefulWidget {
  final String? message;
  const MavioLoader({super.key, this.message});

  @override
  State<MavioLoader> createState() => _MavioLoaderState();
}

class _MavioLoaderState extends State<MavioLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MavioColors.inkDeep,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _pulse,
              builder: (_, child) => Opacity(opacity: _pulse.value, child: child),
              child: const _MavioLogoIcon(size: 72),
            ),
            if (widget.message != null) ...[
              const SizedBox(height: 24),
              Text(
                widget.message!,
                style: const TextStyle(
                  color: MavioColors.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MavioLogoIcon extends StatelessWidget {
  final double size;
  const _MavioLogoIcon({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: MavioGradients.brand,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: MavioColors.saffron.withValues(alpha: 0.45),
            blurRadius: size * 0.7,
            offset: Offset(0, size * 0.2),
          ),
        ],
      ),
      child: Center(
        child: CustomPaint(
          size: Size(size * 0.6, size * 0.6),
          painter: _MavioPainter(),
        ),
      ),
    );
  }
}

class _MavioPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = size.width * 0.09
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(size.width * 0.14, size.height * 0.79)
      ..lineTo(size.width * 0.14, size.height * 0.29)
      ..lineTo(size.width * 0.5, size.height * 0.64)
      ..lineTo(size.width * 0.86, size.height * 0.29)
      ..lineTo(size.width * 0.86, size.height * 0.79);

    canvas.drawPath(path, paint);

    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.64),
      size.width * 0.09,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class MavioLogoWidget extends StatelessWidget {
  final double size;
  final bool showText;

  const MavioLogoWidget({super.key, this.size = 40, this.showText = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _MavioLogoIcon(size: size),
        if (showText) ...[
          const SizedBox(width: 10),
          Text(
            'Mavio',
            style: TextStyle(
              fontSize: size * 0.45,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: -0.4,
            ),
          ),
        ],
      ],
    );
  }
}
