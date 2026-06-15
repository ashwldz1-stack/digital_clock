import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const IClockApp());
}

class IClockApp extends StatelessWidget {
  const IClockApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'iClock',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF),
          brightness: Brightness.dark,
        ),
      ),
      home: const DigitalClockScreen(),
    );
  }
}

class DigitalClockScreen extends StatefulWidget {
  const DigitalClockScreen({super.key});

  @override
  State<DigitalClockScreen> createState() => _DigitalClockScreenState();
}

class _DigitalClockScreenState extends State<DigitalClockScreen>
    with TickerProviderStateMixin {
  late DateTime _now;
  late Timer _timer;
  late AnimationController _pulseController;
  late AnimationController _gradientController;
  late Animation<double> _pulseAnimation;
  String _ampm = '';

  final List<Color> _gradientColors = [
    const Color(0xFF0F0C29),
    const Color(0xFF1A1040),
    const Color(0xFF302B63),
    const Color(0xFF24243E),
    const Color(0xFF0F0C29),
  ];

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _updateAmPm();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _now = DateTime.now();
        _updateAmPm();
      });
    });

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOutSine),
    );

    _gradientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  void _updateAmPm() {
    _ampm = _now.hour >= 12 ? 'PM' : 'AM';
  }

  @override
  void dispose() {
    _timer.cancel();
    _pulseController.dispose();
    _gradientController.dispose();
    super.dispose();
  }

  String _twoDigits(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    int hour = _now.hour % 12;
    if (hour == 0) hour = 12;
    final String hh = _twoDigits(hour);
    final String mm = _twoDigits(_now.minute);
    final String ss = _twoDigits(_now.second);

    return AnimatedBuilder(
      animation: _gradientController,
      builder: (context, child) {
        final progress = _gradientController.value;
        final index1 = (progress * (_gradientColors.length - 1)).floor();
        final index2 = min(index1 + 1, _gradientColors.length - 1);
        final t = (progress * (_gradientColors.length - 1)) - index1;
        final color1 = Color.lerp(_gradientColors[index1 % _gradientColors.length],
            _gradientColors[index2 % _gradientColors.length], t)!;
        final color2 = Color.lerp(_gradientColors[(index1 + 1) % _gradientColors.length],
            _gradientColors[(index2 + 1) % _gradientColors.length], t)!;
        final color3 = Color.lerp(_gradientColors[(index1 + 2) % _gradientColors.length],
            _gradientColors[(index2 + 2) % _gradientColors.length], t)!;
        return _buildBody(context, hh, mm, ss, [color1, color2, color3]);
      },
    );
  }

  Widget _buildBody(
      BuildContext context, String hh, String mm, String ss, List<Color> colors) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 2),
              _buildHeader(),
              const Spacer(flex: 1),
              _buildClockDisplay(hh, mm, ss, context),
              const Spacer(flex: 1),
              _buildDateDisplay(),
              const Spacer(flex: 1),
              _buildBottomGlow(),
              const Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: Column(
            children: [
              Icon(
                Icons.access_time_rounded,
                color: Colors.white.withValues(alpha: 0.15),
                size: 40,
              ),
              const SizedBox(height: 8),
              Text(
                'iCLOCK',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white.withValues(alpha: 0.2),
                  letterSpacing: 12,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildClockDisplay(
      String hh, String mm, String ss, BuildContext context) {
    final glowColor = const Color(0xFF6C63FF);
    final screenWidth = MediaQuery.of(context).size.width;
    final timeFontSize = screenWidth * 0.18;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _buildTimeSegment(hh, timeFontSize, glowColor),
            _buildSeparator(ss, timeFontSize, glowColor),
            _buildTimeSegment(mm, timeFontSize, glowColor),
            const SizedBox(width: 12),
            Padding(
              padding: EdgeInsets.only(bottom: timeFontSize * 0.12),
              child: Text(
                _ampm,
                style: TextStyle(
                  fontSize: timeFontSize * 0.25,
                  fontWeight: FontWeight.w300,
                  color: Colors.white.withValues(alpha: 0.5),
                  letterSpacing: 2,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) {
            return Container(
              width: screenWidth * 0.5,
              height: 2,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(1),
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    glowColor.withValues(alpha: _pulseAnimation.value * 0.3),
                    Colors.transparent,
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildTimeSegment(String value, double fontSize, Color glowColor) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Text(
          value,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w200,
            color: Colors.white,
            letterSpacing: 4,
            shadows: [
              Shadow(
                color: glowColor.withValues(alpha: 0.6 * _pulseAnimation.value),
                blurRadius: 20 * _pulseAnimation.value,
              ),
              Shadow(
                color: glowColor.withValues(alpha: 0.3 * _pulseAnimation.value),
                blurRadius: 40 * _pulseAnimation.value,
              ),
              Shadow(
                color: glowColor.withValues(alpha: 0.15 * _pulseAnimation.value),
                blurRadius: 80 * _pulseAnimation.value,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSeparator(String ss, double fontSize, Color glowColor) {
    final bool blink = int.parse(ss) % 2 == 0;
    return Padding(
      padding: EdgeInsets.only(bottom: fontSize * 0.05),
      child: Opacity(
        opacity: blink ? 0.9 : 0.2,
        child: AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) {
            return Text(
              ':',
              style: TextStyle(
                fontSize: fontSize * 0.7,
                fontWeight: FontWeight.w100,
                color: Colors.white,
                shadows: [
                  Shadow(
                    color: glowColor.withValues(alpha: 0.4 * _pulseAnimation.value),
                    blurRadius: 15 * _pulseAnimation.value,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDateDisplay() {
    final months = [
      'JANUARY', 'FEBRUARY', 'MARCH', 'APRIL', 'MAY', 'JUNE',
      'JULY', 'AUGUST', 'SEPTEMBER', 'OCTOBER', 'NOVEMBER', 'DECEMBER'
    ];
    final days = [
      'MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY',
      'FRIDAY', 'SATURDAY', 'SUNDAY'
    ];

    final month = months[_now.month - 1];
    final day = days[_now.weekday - 1];
    final date = '${_now.day}';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$day, $month $date',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w300,
            color: Colors.white.withValues(alpha: 0.6),
            letterSpacing: 3,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomGlow() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                const Color(0xFF6C63FF).withValues(alpha: 0.08 * _pulseAnimation.value),
                Colors.transparent,
              ],
            ),
          ),
        );
      },
    );
  }
}
