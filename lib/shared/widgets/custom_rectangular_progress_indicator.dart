import 'package:flutter/material.dart';

class CustomRectangularProgressIndicator extends StatefulWidget {
  final double width;
  final double height;
  final double topLeftBorderRadius;
  final double topRightBorderRadius;
  final double bottomLeftBorderRadius;
  final double bottomRightBorderRadius;

  const CustomRectangularProgressIndicator({
    super.key,
    required this.width,
    required this.height,
    this.topLeftBorderRadius = 4,
    this.topRightBorderRadius =4,
    this.bottomLeftBorderRadius=0,
    this.bottomRightBorderRadius=0
  });

  @override
  State<CustomRectangularProgressIndicator> createState() =>
      _CustomRectangularProgressIndicatorState();
}

class _CustomRectangularProgressIndicatorState extends State<CustomRectangularProgressIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    )..repeat();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(widget.topLeftBorderRadius),
              topRight: Radius.circular(widget.topRightBorderRadius),
              bottomRight:Radius.circular(widget.bottomRightBorderRadius),
              bottomLeft: Radius.circular(widget.bottomLeftBorderRadius),
            ),
            gradient: LinearGradient(
              colors: [
                Colors.red,
                Colors.orange,
                Colors.yellow,
                Colors.green,
                Colors.blue,
                Colors.indigo,
                Colors.purple,
              ],
              stops: _calculateStops(_controller.value),
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
        );
      },
    );
  }

  List<double> _calculateStops(double value) {
    // إنشاء تأثير انزلاق الألوان
    final baseStops = [0.0, 0.16, 0.32, 0.48, 0.64, 0.8, 1.0];
    return baseStops.map((stop) => (stop + value) % 1.0).toList();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}