import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ExpandableText extends StatefulWidget {
  final String text;
  final int maxLines;
  final TextStyle style;
  final TextStyle seeMoreStyle;
  final TextDirection textDirection;
  final CrossAxisAlignment crossAxisAlignment;

  const ExpandableText({
    Key? key,
    required this.text,
    this.maxLines = 3,
    this.style = const TextStyle(fontSize: 13),
    this.seeMoreStyle = const TextStyle(
      color: Colors.blue,
      fontWeight: FontWeight.bold,
      fontSize: 13,
    ),
    this.textDirection = TextDirection.ltr,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  }) : super(key: key);

  @override
  State<ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<ExpandableText> {
  bool _isExpanded = false;
  bool _showSeeMore = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkTextLength();
    });
  }

  void _checkTextLength() {
    final textPainter = TextPainter(
      text: TextSpan(text: widget.text, style: widget.style),
      maxLines: widget.maxLines,
      textDirection: widget.textDirection,
    );
    textPainter.layout(maxWidth: double.infinity);
    setState(() {
      _showSeeMore = textPainter.didExceedMaxLines;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: widget.crossAxisAlignment,
      children: [
        Text(
          widget.text,
          style: widget.style,
          maxLines: _isExpanded ? null : widget.maxLines,
          overflow: _isExpanded ? null : TextOverflow.ellipsis,
          textDirection: widget.textDirection,
        ),
        if (_showSeeMore)
          GestureDetector(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: Text(
              _isExpanded ? 'See Less' : 'See More',
              style: widget.seeMoreStyle,
            ),
          ),
      ],
    );
  }
}