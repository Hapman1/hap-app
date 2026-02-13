import 'dart:math' as math;
import 'package:flutter/material.dart';

class AnimatedWaterTank extends StatefulWidget {
  final double progress;
  final double height;
  final Color waterColor;
  final Color backgroundColor;
  final Color borderColor;
  final Duration animationDuration;
  final bool showWaves;

  const AnimatedWaterTank({
    super.key,
    required this.progress,
    this.height = 40,
    this.waterColor = const Color(0xFF4CAF50),
    this.backgroundColor = const Color(0xFFE0E0E0),
    this.borderColor = const Color(0xFFBDBDBD),
    this.animationDuration = const Duration(milliseconds: 1500),
    this.showWaves = true,
  });

  @override
  State<AnimatedWaterTank> createState() => _AnimatedWaterTankState();
}

class _AnimatedWaterTankState extends State<AnimatedWaterTank>
    with TickerProviderStateMixin {
  late AnimationController _progressController;
  late AnimationController _waveController;
  late Animation<double> _progressAnimation;
  late Animation<double> _waveAnimation;

  @override
  void initState() {
    super.initState();
    
    // Progress animation controller
    _progressController = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    
    // Wave animation controller (continuous)
    _waveController = AnimationController(
      duration: const Duration(milliseconds: 10000), // Slightly faster for horizontal flow
      vsync: this,
    );
    
    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: widget.progress.clamp(0.0, 0.5),
    ).animate(CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeInOut,
    ));
    
    _waveAnimation = Tween<double>(
      begin: 0.0,
      end: 10 * math.pi,
    ).animate(_waveController);
    
    // Start animations
    _progressController.forward();
    if (widget.showWaves && widget.progress > 0) {
      _waveController.repeat();
    }
  }

  @override
  void didUpdateWidget(AnimatedWaterTank oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (oldWidget.progress != widget.progress) {
      _progressAnimation = Tween<double>(
        begin: _progressAnimation.value,
        end: widget.progress.clamp(0.0, 1.0),
      ).animate(CurvedAnimation(
        parent: _progressController,
        curve: Curves.easeInOut,
      ));
      
      _progressController.reset();
      _progressController.forward();
      
      // Control wave animation based on progress
      if (widget.showWaves && widget.progress > 0) {
        if (!_waveController.isAnimating) {
          _waveController.repeat();
        }
      } else {
        _waveController.stop();
      }
    }
  }

  @override
  void dispose() {
    _progressController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.height / 2),
        border: Border.all(
          color: widget.borderColor,
          width: 2,
        ),
        color: widget.backgroundColor,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.height / 2 - 2),
        child: AnimatedBuilder(
          animation: Listenable.merge([_progressAnimation, _waveAnimation]),
          builder: (context, child) {
            return CustomPaint(
              painter: WaterTankPainter(
                progress: _progressAnimation.value,
                waveOffset: _waveAnimation.value,
                waterColor: widget.waterColor,
                showWaves: widget.showWaves,
              ),
              size: Size.infinite,
            );
          },
        ),
      ),
    );
  }
}

class WaterTankPainter extends CustomPainter {
  final double progress;
  final double waveOffset;
  final Color waterColor;
  final bool showWaves;

  WaterTankPainter({
    required this.progress,
    required this.waveOffset,
    required this.waterColor,
    required this.showWaves,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final paint = Paint()
      ..color = waterColor
      ..style = PaintingStyle.fill;

    // Calculate horizontal fill (left to right)
    final waterWidth = size.width * progress;

    if (showWaves && progress > 0 && progress < 1) {
      // Create wave effect on the right edge of the water
      final path = Path();
      final waveWidth = math.min(8.0, size.height * 0.2);
      
      // Start from bottom left
      path.moveTo(0, size.height);
      path.lineTo(0, 0); // Left edge
      
      // Create horizontal waves on the right edge
      if (waterWidth > waveWidth) {
        // Smooth part before waves
        path.lineTo(waterWidth - waveWidth, 0);
        
        // Create vertical sine wave on the right edge
        for (double y = 0; y <= size.height; y += 1) {
          final normalizedY = y / size.height;
          final wave1 = math.sin((normalizedY * 3 * math.pi) + waveOffset) * waveWidth * 0.6;
          final wave2 = math.sin((normalizedY * 5 * math.pi) + (waveOffset * 1.3)) * waveWidth * 0.4;
          final x = waterWidth + wave1 + wave2;
          path.lineTo(x, y);
        }
      } else {
        // If water width is small, create simple waves
        for (double y = 0; y <= size.height; y += 1) {
          final normalizedY = y / size.height;
          final wave = math.sin((normalizedY * 4 * math.pi) + waveOffset) * waterWidth * 0.3;
          final x = waterWidth + wave;
          path.lineTo(math.max(0, x), y);
        }
      }
      
      // Complete the path
      path.lineTo(0, size.height);
      path.close();
      
      canvas.drawPath(path, paint);
    } else {
      // Simple rectangle for no waves or full progress
      final rect = Rect.fromLTWH(0, 0, waterWidth, size.height);
      canvas.drawRect(rect, paint);
    }

    // Add shimmer effect for active water (horizontal gradient)
    if (progress > 0) {
      final shimmerPaint = Paint()
        ..color = Colors.white.withOpacity(0.3)
        ..style = PaintingStyle.fill;

      final shimmerWidth = waterWidth * 0.4;
      final shimmerLeft = waterWidth * 0.3;
      
      // Create horizontal shimmer gradient effect
      final shimmerRect = Rect.fromLTWH(shimmerLeft, 0, shimmerWidth, size.height);
      final gradient = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.white.withOpacity(0.1),
          Colors.white.withOpacity(0.4),
          Colors.white.withOpacity(0.1),
        ],
        stops: const [0.0, 0.5, 1.0],
      );
      
      shimmerPaint.shader = gradient.createShader(shimmerRect);
      canvas.drawRect(shimmerRect, shimmerPaint);
      
      // Add flowing bubbles effect
      if (showWaves && progress > 0.1) {
        final bubblePaint = Paint()
          ..color = Colors.white.withOpacity(0.6)
          ..style = PaintingStyle.fill;
        
        // Create animated bubbles
        for (int i = 0; i < 3; i++) {
          final bubbleX = (waterWidth * 0.2) + (i * waterWidth * 0.3) + 
                         (math.sin(waveOffset + i) * waterWidth * 0.1);
          final bubbleY = size.height * 0.3 + (math.cos(waveOffset * 1.5 + i) * size.height * 0.4);
          final bubbleRadius = 2.0 + (math.sin(waveOffset * 2 + i) * 1.5);
          
          if (bubbleX > 0 && bubbleX < waterWidth) {
            canvas.drawCircle(
              Offset(bubbleX, bubbleY),
              bubbleRadius,
              bubblePaint,
            );
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(WaterTankPainter oldDelegate) {
    return oldDelegate.progress != progress ||
           oldDelegate.waveOffset != waveOffset ||
           oldDelegate.waterColor != waterColor ||
           oldDelegate.showWaves != showWaves;
  }
}