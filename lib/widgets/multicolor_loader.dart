import 'package:flutter/material.dart';
import 'dart:math';

class MulticolorCircularLoader extends StatefulWidget {
  final double size;
  final double strokeWidth;

  const MulticolorCircularLoader({
    Key? key,
    this.size = 50.0, // Default size
    this.strokeWidth = 6.0, // Default thickness
  }) : super(key: key);

  @override
  _MulticolorCircularLoaderState createState() => _MulticolorCircularLoaderState();
}

class _MulticolorCircularLoaderState extends State<MulticolorCircularLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<Color> colors = [Colors.red, Colors.blue, Colors.green, Colors.orange, Colors.purple];

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(seconds: 2), // Faster loop
      vsync: this,
    )..repeat(); // Infinite loop
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final colorIndex = (_controller.value * colors.length).floor() % colors.length;
          return Transform.rotate(
            angle: _controller.value * 2 * pi, // Continuous rotation
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation(colors[colorIndex]), // Change color dynamically
              strokeWidth: widget.strokeWidth,
            ),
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
}
