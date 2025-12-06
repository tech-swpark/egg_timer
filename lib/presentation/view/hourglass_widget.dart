import 'package:flutter/material.dart';

class HourglassWidget extends StatelessWidget {
  final double progress;
  final bool isOneMinuteLeft;

  const HourglassWidget({
    super.key,
    required this.progress,
    this.isOneMinuteLeft = false,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: HourglassPainter(
        progress: progress,
        isOneMinuteLeft: isOneMinuteLeft,
      ),
      size: const Size(double.infinity, double.infinity),
    );
  }
}

class HourglassPainter extends CustomPainter {
  final double progress;
  final bool isOneMinuteLeft;

  HourglassPainter({
    required this.progress,
    this.isOneMinuteLeft = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final hourglassWidth = size.width * 0.35;
    final hourglassHeight = size.height * 0.65;

    // 모래시계 외곽선 색상
    final outlineColor = isOneMinuteLeft ? Colors.amber : Colors.white;

    // 유리 모래시계 외곽선
    final outlinePaint = Paint()
      ..color = outlineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // 모래시계 경계 Path
    final path = Path();
    final topY = centerY - hourglassHeight / 2;
    final bottomY = centerY + hourglassHeight / 2;
    final neckWidth = hourglassWidth * 0.15;

    // 상단 테두리
    path.moveTo(centerX - hourglassWidth / 2, topY);
    path.lineTo(centerX + hourglassWidth / 2, topY);
    path.lineTo(centerX + neckWidth / 2, centerY);
    path.lineTo(centerX + hourglassWidth / 2, bottomY);
    path.lineTo(centerX - hourglassWidth / 2, bottomY);
    path.lineTo(centerX - neckWidth / 2, centerY);
    path.close();

    // 모래 색상 (1분 남았을 때 amber)
    final sandColor = isOneMinuteLeft ? Colors.amber.shade600 : Colors.grey.shade300;
    final sandPaint = Paint()
      ..color = sandColor
      ..style = PaintingStyle.fill;

    // 상단 모래 (남은 시간)
    if (progress > 0) {
      final upperSandPath = Path();
      final sandTop = topY + 8;
      final sandHeight = (hourglassHeight / 2 - 15) * progress;
      final sandBottom = sandTop + sandHeight;

      final topSandWidth = hourglassWidth - 10;
      final ratio = sandHeight / (hourglassHeight / 2 - 15);
      final bottomSandWidth = topSandWidth * (1 - ratio * 0.85);

      upperSandPath.moveTo(centerX - topSandWidth / 2, sandTop);
      upperSandPath.lineTo(centerX + topSandWidth / 2, sandTop);
      upperSandPath.lineTo(centerX + bottomSandWidth / 2, sandBottom);
      upperSandPath.lineTo(centerX - bottomSandWidth / 2, sandBottom);
      upperSandPath.close();

      canvas.drawPath(upperSandPath, sandPaint);
    }

    // 하단 모래 (경과 시간)
    if (progress < 1) {
      final lowerSandPath = Path();
      final sandBottom = bottomY - 8;
      final sandHeight = (hourglassHeight / 2 - 15) * (1 - progress);
      final sandTop = sandBottom - sandHeight;

      final bottomSandWidth = hourglassWidth - 10;
      final ratio = sandHeight / (hourglassHeight / 2 - 15);
      final topSandWidth = bottomSandWidth * (1 - ratio * 0.85);

      lowerSandPath.moveTo(centerX - bottomSandWidth / 2, sandBottom);
      lowerSandPath.lineTo(centerX + bottomSandWidth / 2, sandBottom);
      lowerSandPath.lineTo(centerX + topSandWidth / 2, sandTop);
      lowerSandPath.lineTo(centerX - topSandWidth / 2, sandTop);
      lowerSandPath.close();

      canvas.drawPath(lowerSandPath, sandPaint);
    }

    // 모래시계 외곽선 그리기
    canvas.drawPath(path, outlinePaint);

    // 1분 남았을 때 글로우 효과
    if (isOneMinuteLeft) {
      final glowPaint = Paint()
        ..color = Colors.amber.withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 25);

      canvas.drawPath(path, glowPaint);
    }

    // 유리 하이라이트 효과
    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final highlightPath = Path();
    highlightPath.moveTo(centerX - hourglassWidth / 2 + 15, topY + 25);
    highlightPath.lineTo(centerX + hourglassWidth / 2 - 15, topY + 25);
    canvas.drawPath(highlightPath, highlightPaint);
  }

  @override
  bool shouldRepaint(covariant HourglassPainter oldDelegate) {
    return oldDelegate.progress != progress ||
           oldDelegate.isOneMinuteLeft != isOneMinuteLeft;
  }
}