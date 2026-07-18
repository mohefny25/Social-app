import 'package:flutter/material.dart';

class CustomCircleProgressIndicator extends StatefulWidget {
  final BoxShape shape;
  final double width;
  final double height;
  const CustomCircleProgressIndicator({super.key,
     required this.shape,
     required this.width,
    required this.height});

  @override
  State<CustomCircleProgressIndicator> createState() =>
      _CustomCircleProgressIndicatorState();
}

class _CustomCircleProgressIndicatorState extends State<CustomCircleProgressIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 1), // أسرع (2 ثواني لدورة كاملة)
      vsync: this,
    )..repeat();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _controller,
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          shape: widget.shape,
          gradient: const SweepGradient(
            colors: [
              Colors.red,
              Colors.orange,
              Colors.yellow,
              Colors.green,
              Colors.blue,
              Colors.indigo,
              Colors.purple,
              Colors.red,
            ],
            stops: [0.0, 0.14, 0.28, 0.42, 0.56, 0.7, 0.84, 1.0],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}