import 'package:flutter/material.dart';

/// Simple brand mark for uPlanner without needing an external asset.
class UPlannerLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final Color color;
  final bool showFrame;

  const UPlannerLogo({
    super.key,
    this.size = 88,
    this.showText = true,
    this.color = const Color(0xFF3B82F6),
    this.showFrame = true,
  });

  @override
  Widget build(BuildContext context) {
    final double boxSize = showFrame ? size : size * 0.7;
    final double border = showFrame ? size * 0.07 : 0;
    final double innerSize = boxSize * 0.58;
    final double radius = boxSize * 0.22;
    final double checkSize = boxSize * 0.34;
    Widget mark = SizedBox(
      height: boxSize,
      width: boxSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: innerSize,
            width: innerSize * 0.78,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(radius * 0.6),
            ),
            padding: EdgeInsets.symmetric(
              vertical: innerSize * 0.14,
              horizontal: innerSize * 0.12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _line(
                  color: Colors.white.withOpacity(0.9),
                  width: innerSize * 0.6,
                  boxSize: boxSize,
                ),
                _line(
                  color: Colors.white.withOpacity(0.9),
                  width: innerSize * 0.35,
                  boxSize: boxSize,
                ),
                _line(
                  color: Colors.white.withOpacity(0.9),
                  width: innerSize * 0.5,
                  boxSize: boxSize,
                ),
              ],
            ),
          ),
          Positioned(
            right: boxSize * 0.18,
            bottom: boxSize * 0.14,
            child: Container(
              height: checkSize,
              width: checkSize,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(
                Icons.check_rounded,
                color: color,
                size: boxSize * 0.2,
              ),
            ),
          ),
        ],
      ),
    );

    if (showFrame) {
      mark = Container(
        height: size,
        width: size,
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: color, width: border),
        ),
        child: mark,
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        if (showText) ...[
          const SizedBox(height: 10),
          Text(
            'uPlanner',
            style: TextStyle(
              fontSize: size * 0.32,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF1C1F30),
              letterSpacing: -0.5,
            ),
          ),
        ],
      ],
    );
  }

  Widget _line({
    required Color color,
    required double width,
    required double boxSize,
  }) {
    return Container(
      height: boxSize * 0.05,
      width: width,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}
