// lib/app/modules/live/widgets/floating_hearts_widget.dart

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../controllers/live_controller.dart';

class FloatingHeartsWidget extends StatelessWidget {
  final LiveController controller;

  const FloatingHeartsWidget({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 60.w,
      height: 300.h,
      child: Obx(() => Stack(
        clipBehavior: Clip.none,
        children: controller.floatingLikes
            .map((like) => _FloatingHeart(
          key: ValueKey(like.id),
          startX: like.startX,
          color: like.color,
        ))
            .toList(),
      )),
    );
  }
}

class _FloatingHeart extends StatefulWidget {
  final double startX;
  final Color color;

  const _FloatingHeart({
    super.key,
    this.startX = 0,
    this.color = Colors.red,
  });

  @override
  State<_FloatingHeart> createState() => _FloatingHeartState();
}

class _FloatingHeartState extends State<_FloatingHeart>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<double> _position;
  late Animation<double> _scale;
  late Animation<double> _horizontalMovement;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _opacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.7, 1.0, curve: Curves.easeOut),
      ),
    );

    _position = Tween<double>(begin: 0, end: -250).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOut,
      ),
    );

    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.5, end: 1.2),
        weight: 20,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.2, end: 1.0),
        weight: 10,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.8),
        weight: 70,
      ),
    ]).animate(_controller);

    _horizontalMovement = Tween<double>(
      begin: 0,
      end: (Random().nextDouble() - 0.5) * 50,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    _controller.forward();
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
        return Positioned(
          bottom: -_position.value,
          left: 30.w + widget.startX + _horizontalMovement.value,
          child: Opacity(
            opacity: _opacity.value,
            child: Transform.scale(
              scale: _scale.value,
              child: Icon(
                Icons.favorite,
                color: widget.color,
                size: 30.sp,
              ),
            ),
          ),
        );
      },
    );
  }
}