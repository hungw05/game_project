import 'package:flutter/material.dart';

class RaceTrackWidget extends StatelessWidget {
  final int position;
  final int trackLength;
  final bool finished;

  const RaceTrackWidget({
    super.key,
    required this.position,
    required this.trackLength,
    this.finished = false,
  });

  @override
  Widget build(BuildContext context) {
    final progress = position / trackLength;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFFFF0F0).withOpacity(0.95),
            const Color(0xFFFFE4E8).withOpacity(0.95),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: finished
              ? const Color(0xFFD4A017)
              : const Color(0xFFC62828).withOpacity(0.25),
          width: finished ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFC62828).withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title row
          Row(
            children: [
              const Text('🏇', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 6),
              const Text(
                'Đường Đua Xuân',
                style: TextStyle(
                  color: Color(0xFFC62828),
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                finished ? '🎊 Về đích!' : '$position/$trackLength',
                style: TextStyle(
                  color: finished
                      ? const Color(0xFFD4A017)
                      : const Color(0xFF5D4037),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Track bar
          SizedBox(
            height: 32,
            child: Stack(
              children: [
                // Track background
                Container(
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD6DE),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFC62828).withOpacity(0.12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(trackLength, (i) {
                      return Container(
                        width: 1,
                        height: 12,
                        color: const Color(0xFFC62828).withOpacity(0.15),
                      );
                    }),
                  ),
                ),
                // Progress fill
                AnimatedFractionallySizedBox(
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOut,
                  widthFactor: progress.clamp(0.05, 1.0),
                  child: Container(
                    height: 32,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: finished
                            ? [const Color(0xFFD4A017), const Color(0xFFFFC107)]
                            : [const Color(0xFFC62828), const Color(0xFFEF5350)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                // Horse emoji
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOut,
                  left: (MediaQuery.of(context).size.width - 80) *
                      progress.clamp(0.0, 0.92),
                  top: 2,
                  child: const Text('🐎', style: TextStyle(fontSize: 22)),
                ),
                // Finish flag
                Positioned(
                  right: 6,
                  top: 4,
                  child: Text(
                    finished ? '🧧' : '🏁',
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ],
            ),
          ),
          if (finished)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Center(
                child: Text(
                  '🧧 Nhận lì xì lớn +100,000 VND! 🧧',
                  style: TextStyle(
                    color: const Color(0xFFD4A017),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class AnimatedFractionallySizedBox extends StatelessWidget {
  final Duration duration;
  final Curve curve;
  final double widthFactor;
  final Widget child;

  const AnimatedFractionallySizedBox({
    super.key,
    required this.duration,
    required this.curve,
    required this.widthFactor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: widthFactor),
      duration: duration,
      curve: curve,
      builder: (context, value, child) {
        return FractionallySizedBox(
          widthFactor: value,
          alignment: Alignment.centerLeft,
          child: child,
        );
      },
      child: child,
    );
  }
}
