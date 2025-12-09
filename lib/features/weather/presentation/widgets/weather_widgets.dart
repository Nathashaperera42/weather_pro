import 'dart:math';
import 'package:flutter/material.dart';



class WeatherAnimationWidget extends StatelessWidget {
  final String weatherType;
  final double size;

  const WeatherAnimationWidget({
    super.key,
    required this.weatherType,
    this.size = 100,
  });

  @override
  Widget build(BuildContext context) {
    Widget animationWidget;

    switch (weatherType.toLowerCase()) {
      case 'rain':
        animationWidget = _buildRainAnimation();
        break;
      case 'snow':
        animationWidget = _buildSnowAnimation();
        break;
      case 'thunder':
        animationWidget = _buildThunderAnimation();
        break;
      case 'wind':
        animationWidget = _buildWindAnimation();
        break;
      default:
        animationWidget = Image.asset(
          'assets/weather_icons/$weatherType.png',
          height: size,
          width: size,
        );
    }

    return SizedBox(
      height: size,
      width: size,
      child: animationWidget,
    );
  }

  Widget _buildRainAnimation() {
    return Stack(
      children: [
        Image.asset(
          'assets/weather_icons/rain.png',
          height: size,
          width: size,
        ),
        Positioned.fill(
          child: CustomPaint(
            painter: RainPainter(),
          ),
        ),
      ],
    );
  }

  Widget _buildSnowAnimation() {
    return Stack(
      children: [
        Image.asset(
          'assets/weather_icons/snow.png',
          height: size,
          width: size,
        ),
        Positioned.fill(
          child: AnimatedSnowWidget(size: size),
        ),
      ],
    );
  }

  Widget _buildThunderAnimation() {
    return Stack(
      children: [
        Image.asset(
          'assets/weather_icons/thunder.png',
          height: size,
          width: size,
        ),
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.yellow.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWindAnimation() {
    return Stack(
      children: [
        Image.asset(
          'assets/weather_icons/windy.png',
          height: size,
          width: size,
        ),
        Positioned.fill(
          child: RotationTransition(
            turns: const AlwaysStoppedAnimation(45 / 360),
            child: Icon(
              Icons.air,
              color: Colors.white.withOpacity(0.5),
              size: size * 0.8,
            ),
          ),
        ),
      ],
    );
  }
}

class RainPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue.withOpacity(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (int i = 0; i < 20; i++) {
      final x = (size.width / 20) * i;
      final startY = 0.0;
      final endY = size.height;
      canvas.drawLine(Offset(x, startY), Offset(x, endY), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}



class AnimatedSnowWidget extends StatefulWidget {
  final double size;

  const AnimatedSnowWidget({super.key, this.size = 100});

  @override
  State<AnimatedSnowWidget> createState() => _AnimatedSnowWidgetState();
}

class _AnimatedSnowWidgetState extends State<AnimatedSnowWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<SnowFlake> _snowFlakes;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _snowFlakes = List.generate(20, (index) => _createSnowFlake());
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
  }

  SnowFlake _createSnowFlake() {
    return SnowFlake(
      x: _random.nextDouble() * widget.size,
      y: _random.nextDouble() * widget.size,
      radius: 1 + _random.nextDouble() * 2,
      speed: 0.5 + _random.nextDouble() * 1.0,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        _updateSnowFlakes();
        return CustomPaint(
          size: Size(widget.size, widget.size),
          painter: AnimatedSnowPainter(_snowFlakes),
        );
      },
    );
  }

  void _updateSnowFlakes() {
    for (var flake in _snowFlakes) {
      flake.y += flake.speed;
      if (flake.y > widget.size) {
        flake.y = 0;
        flake.x = _random.nextDouble() * widget.size;
      }
    }
  }
}

class SnowFlake {
  double x;
  double y;
  double radius;
  double speed;

  SnowFlake({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
  });
}

class AnimatedSnowPainter extends CustomPainter {
  final List<SnowFlake> snowFlakes;

  AnimatedSnowPainter(this.snowFlakes);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.8)
      ..style = PaintingStyle.fill;

    for (var flake in snowFlakes) {
      canvas.drawCircle(Offset(flake.x, flake.y), flake.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}


class AnimatedRainWidget extends StatefulWidget {
  final double size;

  const AnimatedRainWidget({super.key, this.size = 100});

  @override
  State<AnimatedRainWidget> createState() => _AnimatedRainWidgetState();
}

class _AnimatedRainWidgetState extends State<AnimatedRainWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final Random _random = Random();
  late List<RainDrop> _rainDrops;

  @override
  void initState() {
    super.initState();
    _rainDrops = List.generate(30, (index) => _createRainDrop());
    _controller = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    )..repeat();
  }

  RainDrop _createRainDrop() {
    return RainDrop(
      x: _random.nextDouble() * widget.size,
      y: _random.nextDouble() * widget.size,
      length: 5 + _random.nextDouble() * 10,
      speed: 3 + _random.nextDouble() * 3,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        _updateRainDrops();
        return CustomPaint(
          size: Size(widget.size, widget.size),
          painter: AnimatedRainPainter(_rainDrops),
        );
      },
    );
  }

  void _updateRainDrops() {
    for (var drop in _rainDrops) {
      drop.y += drop.speed;
      if (drop.y > widget.size) {
        drop.y = 0;
        drop.x = _random.nextDouble() * widget.size;
      }
    }
  }
}

class RainDrop {
  double x;
  double y;
  double length;
  double speed;

  RainDrop({
    required this.x,
    required this.y,
    required this.length,
    required this.speed,
  });
}

class AnimatedRainPainter extends CustomPainter {
  final List<RainDrop> rainDrops;

  AnimatedRainPainter(this.rainDrops);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue.withOpacity(0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    for (var drop in rainDrops) {
      canvas.drawLine(
        Offset(drop.x, drop.y),
        Offset(drop.x, drop.y + drop.length),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}