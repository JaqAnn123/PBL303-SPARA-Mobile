import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../models/facility_model.dart';
import '../models/loan_model.dart';
import '../services/notification_center.dart';
import '../services/session.dart';
import '../services/spara_api.dart';
import '../theme/app_colors.dart';
import 'dasbor.dart';
import 'login.dart';
import 'onboarding.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({
    super.key,
    this.duration = const Duration(milliseconds: 2600),
  });

  final Duration duration;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  static const String _sparaWordmarkSvg = '''
<svg width="137" height="42" viewBox="3 76 137 42" fill="none" xmlns="http://www.w3.org/2000/svg">
<rect x="30" y="77.5" width="7" height="40" fill="#D1F0EB"/>
<path d="M87 77.5V103.5H80.5V77.5H87Z" fill="#D1F0EB"/>
<path d="M74 83.5V77.5H86.5V83.5H74Z" fill="#D1F0EB"/>
<path d="M74 77.5C79.9369 77.5 84.9444 81.4797 86.5 86.917V94.083C84.9444 99.5203 79.9369 103.5 74 103.5C66.8203 103.5 61 97.6797 61 90.5C61 83.3203 65 77.5 74 77.5ZM73.5 83.5C70 83.5 67 86.634 67 90.5C67 94.366 69.9101 97.5 73.5 97.5C77.0899 97.5 80.5 95 80.5 90.5V83.5H73.5Z" fill="#D1F0EB"/>
<path d="M140 77.5V103.5H133.5V77.5H140Z" fill="#D1F0EB"/>
<path d="M127 83.5V77.5H139.5V83.5H127Z" fill="#D1F0EB"/>
<path d="M127 77.5C132.937 77.5 137.944 81.4797 139.5 86.917V94.083C137.944 99.5203 132.937 103.5 127 103.5C119.82 103.5 114 97.6797 114 90.5C114 83.3203 118 77.5 127 77.5ZM126.5 83.5C123 83.5 120 86.634 120 90.5C120 94.366 122.91 97.5 126.5 97.5C130.09 97.5 133.5 95 133.5 90.5V83.5H126.5Z" fill="#D1F0EB"/>
<rect x="91" y="77.5" width="7" height="26" fill="#D1F0EB"/>
<path d="M104.5 77.5C107.916 77.5 109.426 77.9026 111.821 79.8555L108.206 84.7627C106.835 84.0021 105.882 84 104.5 84C100.977 84 97.6488 86.187 97.085 89.5H91.5381C92.0487 82.7876 97.6568 77.5 104.5 77.5Z" fill="#D1F0EB"/>
<path d="M45 77.5C52.1797 77.5 58 83.3203 58 90.5C58 97.6797 52.1797 103.5 45 103.5C37.8203 103.5 32 97.6797 32 90.5C32 83.3203 37.8203 77.5 45 77.5ZM44.5 83.5C40.3579 83.5 37 86.634 37 90.5C37 94.366 40.3579 97.5 44.5 97.5C48.6421 97.5 52 94.366 52 90.5C52 86.634 48.6421 83.5 44.5 83.5Z" fill="#D1F0EB"/>
<path d="M25.4718 84.174L18.9626 84.5746C18.8513 84.0182 18.6121 83.5175 18.2449 83.0724C17.8777 82.6162 17.3937 82.2546 16.7928 81.9876C16.2031 81.7094 15.4966 81.5703 14.6732 81.5703C13.5716 81.5703 12.6425 81.804 11.8859 82.2713C11.1292 82.7275 10.7509 83.3395 10.7509 84.1072C10.7509 84.7192 10.9957 85.2366 11.4853 85.6594C11.9749 86.0823 12.815 86.4216 14.0055 86.6776L18.6455 87.6122C21.1379 88.1241 22.9961 88.9474 24.22 90.0824C25.444 91.2173 26.056 92.7083 26.056 94.5554C26.056 96.2356 25.5608 97.7099 24.5705 98.9783C23.5914 100.247 22.245 101.237 20.5315 101.949C18.8291 102.65 16.8652 103.001 14.6398 103.001C11.2461 103.001 8.54224 102.294 6.52828 100.881C4.52543 99.4568 3.35155 97.5207 3.00661 95.0728L9.99987 94.7056C10.2113 95.7404 10.7231 96.5304 11.5354 97.0756C12.3476 97.6097 13.388 97.8768 14.6565 97.8768C15.9027 97.8768 16.9041 97.6375 17.6607 97.1591C18.4285 96.6695 18.8179 96.0408 18.8291 95.2731C18.8179 94.6277 18.5453 94.0992 18.0112 93.6875C17.4771 93.2647 16.6537 92.942 15.5411 92.7195L11.1014 91.8349C8.59788 91.3342 6.73412 90.4663 5.51017 89.2312C4.29733 87.9961 3.69092 86.4216 3.69092 84.5078C3.69092 82.861 4.13599 81.4424 5.02615 80.2518C5.92742 79.0612 7.19033 78.1432 8.81485 77.4979C10.4505 76.8525 12.3643 76.5298 14.5563 76.5298C17.7943 76.5298 20.3423 77.2141 22.2005 78.5827C24.0698 79.9513 25.1603 81.8151 25.4718 84.174Z" fill="#D1F0EB"/>
</svg>
''';

  late final AnimationController _controller;


  late final Animation<double> _drawProgress;

  late final Animation<double> _fillProgress;
  late final Animation<double> _leafBloom;

  late final Animation<double> _wordmarkReveal;

  late final Animation<double> _ambientPulse;
  late final Animation<double> _taglineOpacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _drawProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.26, curve: Curves.easeInOutCubic),
    );
    _fillProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.24, 0.48, curve: Curves.easeOut),
    );
    _leafBloom = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.26, 0.52, curve: Curves.easeOutBack),
    );
    _wordmarkReveal = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.48, 0.74, curve: Curves.easeOutCubic),
    );
    _ambientPulse = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.68, 1.0, curve: Curves.easeInOut),
    );
    _taglineOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.66, 0.90, curve: Curves.easeOut),
    );

    _startSplash();
  }

  Future<void> _startSplash() async {
    List<Facility>? preloadedFacilities;
    List<LoanRecord>? preloadedLoans;

    Future<void> preloadData() async {
      await Session.instance.load();
      if (!Session.instance.hasSession) return;

      await Future.wait([
        SparaApi.instance
            .getFacilities()
            .then((value) => preloadedFacilities = value)
            .catchError((_) => const <Facility>[]),
        SparaApi.instance
            .getRiwayat()
            .then((value) => preloadedLoans = value)
            .catchError((_) => const <LoanRecord>[]),
        SparaApi.instance
            .me()
            .then((user) => Session.instance.updateUser(user))
            .catchError((_) {}),
        NotificationCenter.instance
            .refresh(announceNew: false)
            .catchError((_) {}),
      ]).timeout(const Duration(seconds: 4), onTimeout: () => const []);
    }

    await Future.wait([
      _controller.forward(),
      Future<void>.delayed(widget.duration),
      preloadData(),
    ]);
    if (!mounted) return;

    final session = Session.instance;
    final Widget destination;
    if (session.hasSession) {
      destination = DasborPage(
        user: session.user,
        initialFacilities: preloadedFacilities,
        initialLoans: preloadedLoans,
      );
    } else if (session.hasSeenOnboarding) {
      destination = const LoginPage();
    } else {
      destination = const OnboardingPage();
    }

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 420),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (_, _, _) => destination,
        transitionsBuilder: (_, animation, _, child) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
            child: child,
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navDark,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.navDark,
                  AppColors.darkTeal,
                  AppColors.primary,
                ],
                stops: [0.0, 0.5, 1.0],
              ),
            ),
          ),
          IgnorePointer(
            child: Opacity(
              opacity: 0.14,
              child: Image.asset(
                'lib/assets/images/gedung.jpg',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ),
          IgnorePointer(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 0.88,
                  colors: [
                    AppColors.darkTeal.withValues(alpha: 0.35),
                    AppColors.navDark.withValues(alpha: 0.82),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 28),
              child: Column(
                children: [
                  const Spacer(flex: 3),
                  Center(
                    child: AnimatedBuilder(
                      key: const ValueKey('splash-logo'),
                      animation: _controller,
                      builder: (context, _) {
                        final glowAlpha = 0.14 +
                            (_fillProgress.value * 0.16) +
                            (_ambientPulse.value * 0.08);
                        final pulseScale =
                            1.0 + (0.025 * _ambientPulse.value);

                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                Transform.scale(
                                  scale: 0.85 + (_fillProgress.value * 0.2),
                                  child: Container(
                                    width: 176,
                                    height: 176,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: RadialGradient(
                                        colors: [
                                          const Color(0xFF40E0D0)
                                              .withValues(alpha: glowAlpha),
                                          const Color(0xFF40E0D0)
                                              .withValues(alpha: 0.0),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                Transform.scale(
                                  scale: pulseScale,
                                  child: SizedBox(
                                    width: 92,
                                    height: 99,
                                    child: CustomPaint(
                                      painter: _SparaMarkPainter(
                                        drawProgress: _drawProgress.value,
                                        fillProgress: _fillProgress.value,
                                        leafProgress: _leafBloom.value,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            _buildWordmarkReveal(),
                          ],
                        );
                      },
                    ),
                  ),
                  const Spacer(flex: 3),
                  FadeTransition(
                    opacity: _taglineOpacity,
                    child: Column(
                      children: [
                        SizedBox(
                          width: 140,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: AnimatedBuilder(
                              animation: _controller,
                              builder: (_, _) => LinearProgressIndicator(
                                value: _controller.value.clamp(0.05, 1.0),
                                minHeight: 3.5,
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.18,
                                ),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  Color(0xFF40E0D0),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Memuat aplikasi...',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.72),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWordmarkReveal() {
    final reveal = _wordmarkReveal.value.clamp(0.0, 1.0);
    if (reveal <= 0.01) {
      return const SizedBox(width: 146, height: 44);
    }

    return SizedBox(
      width: 146,
      height: 44,
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (bounds) {
          final edge = reveal;
          final softStart = (edge - 0.16).clamp(0.0, 1.0);
          return LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: const [Colors.white, Colors.white, Colors.transparent],
            stops: [0.0, softStart, edge],
          ).createShader(bounds);
        },
        child: Center(
          child: SvgPicture.string(
            _sparaWordmarkSvg,
            width: 146,
            height: 44,
            fit: BoxFit.contain,
            semanticsLabel: 'SPARA',
          ),
        ),
      ),
    );
  }
}

class _SparaMarkPainter extends CustomPainter {
  _SparaMarkPainter({
    required this.drawProgress,
    required this.fillProgress,
    required this.leafProgress,
  });

  final double drawProgress;
  final double fillProgress;
  final double leafProgress;

  static final Path _topPath = _buildTopPath();
  static final Path _bottomPath = _buildBottomPath();
  static final Path _cornerPath = _buildCornerPath();
  static final Path _leafPath = _buildLeafPath();

  static Path _buildTopPath() {
    final p = Path()
      ..moveTo(9, 0.5)
      ..lineTo(38, 0.5)
      ..lineTo(38, 9.29327)
      ..cubicTo(38, 14.7933, 34, 17.7933, 29.5, 17.7933)
      ..lineTo(29.5, 9.29327)
      ..lineTo(15.7764, 9.29327)
      ..cubicTo(11.5, 9.29327, 9.5, 12.2933, 9.5, 15.7933)
      ..lineTo(9.5, 26.5)
      ..cubicTo(3, 26.5, 0.5, 24, 0.5, 19.7933)
      ..lineTo(0.5, 10.2933)
      ..cubicTo(0.5, 4.29327, 2.5, 0.5, 9, 0.5)
      ..close();
    return p;
  }

  static Path _buildBottomPath() {
    final p = Path()
      ..moveTo(15.5, 41.2933)
      ..lineTo(15.5, 32.2933)
      ..lineTo(22.5, 32.2933)
      ..cubicTo(27.5, 32.2933, 29.5, 29.7933, 29.5, 26.7933)
      ..lineTo(29.5, 22.7933)
      ..cubicTo(35.9, 22.7933, 38, 26.7933, 38, 30.2933)
      ..lineTo(38, 33.7933)
      ..cubicTo(38, 39.2933, 34.5, 41.2933, 29, 41.2933)
      ..lineTo(21.5, 41.2933)
      ..lineTo(15.5, 41.2933)
      ..close();
    return p;
  }

  static Path _buildCornerPath() {
    final p = Path()
      ..moveTo(0.5, 41.2933)
      ..cubicTo(0.5, 34.7933, 5.5, 32.2933, 9.5, 32.2933)
      ..lineTo(9.5, 41.2933)
      ..lineTo(0.5, 41.2933)
      ..close();
    return p;
  }

  static Path _buildLeafPath() {
    final p = Path()
      ..moveTo(20, 25.5)
      ..lineTo(15.5, 25.5)
      ..lineTo(15.5, 19.25)
      ..cubicTo(15.5, 16.75, 16.5, 15.5, 19.5, 15.5)
      ..lineTo(23.5909, 15.5)
      ..lineTo(23.5909, 22.1667)
      ..cubicTo(23.5909, 24.25, 22.5, 25.5, 20, 25.5)
      ..close();
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / 38.5;
    final scaleY = size.height / 41.8;

    canvas.save();
    canvas.scale(scaleX, scaleY);

    final strokeAlpha = (1.0 - (fillProgress * 0.7)).clamp(0.0, 1.0);
    if (drawProgress > 0 && strokeAlpha > 0.01) {
      final glowPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFF64FFEA).withValues(alpha: 0.45 * strokeAlpha)
        ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 1.8);

      final strokePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.85
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFFA8FFF3).withValues(alpha: strokeAlpha);

      for (final path in [_topPath, _bottomPath, _cornerPath]) {
        for (final metric in path.computeMetrics()) {
          final extracted = metric.extractPath(
            0,
            metric.length * drawProgress.clamp(0.0, 1.0),
          );
          canvas.drawPath(extracted, glowPaint);
          canvas.drawPath(extracted, strokePaint);
        }
      }
    }

    if (fillProgress > 0.01) {
      final alpha = fillProgress.clamp(0.0, 1.0);
      final topPaint = Paint()
        ..shader = ui.Gradient.linear(
          const Offset(19.25, 0.5),
          const Offset(19.25, 27.2933),
          [
            const Color(0xFF40E0D0).withValues(alpha: alpha),
            const Color(0xFF1C665D).withValues(alpha: alpha),
          ],
        );
      final bottomPaint = Paint()
        ..shader = ui.Gradient.linear(
          const Offset(26.75, 22.7933),
          const Offset(26.75, 41.2933),
          [
            const Color(0xFF40E0D0).withValues(alpha: alpha),
            const Color(0xFF1C665D).withValues(alpha: alpha),
          ],
        );
      final cornerPaint = Paint()
        ..shader = ui.Gradient.linear(
          const Offset(5, 32.2933),
          const Offset(5, 41.2933),
          [
            const Color(0xFF40E0D0).withValues(alpha: alpha),
            const Color(0xFF1C665D).withValues(alpha: alpha),
          ],
        );

      canvas.drawPath(_topPath, topPaint);
      canvas.drawPath(_bottomPath, bottomPaint);
      canvas.drawPath(_cornerPath, cornerPaint);
    }

    if (leafProgress > 0.01) {
      final leafScale = leafProgress.clamp(0.0, 1.15);
      final leafAlpha = leafProgress.clamp(0.0, 1.0);
      final leafCenter = const Offset(19.55, 20.5);

      canvas.save();
      canvas.translate(leafCenter.dx, leafCenter.dy);
      canvas.scale(leafScale, leafScale);
      canvas.translate(-leafCenter.dx, -leafCenter.dy);

      final leafPaint = Paint()
        ..color = const Color(0xFFDFD8CB).withValues(alpha: leafAlpha);
      canvas.drawPath(_leafPath, leafPaint);
      canvas.restore();
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SparaMarkPainter oldDelegate) {
    return oldDelegate.drawProgress != drawProgress ||
        oldDelegate.fillProgress != fillProgress ||
        oldDelegate.leafProgress != leafProgress;
  }
}
