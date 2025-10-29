import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:modify/Service/moodAnimation.dart';

class AnimatedMoodCard extends StatefulWidget {
  final String mood;
  final String title;
  final int value;
  final Function(double) onChanged;
  final Color color;

  const AnimatedMoodCard({
    super.key,
    required this.mood,
    required this.title,
    required this.value,
    required this.onChanged,
    required this.color,
  });

  @override
  State<AnimatedMoodCard> createState() => _AnimatedMoodCardState();
}

class _AnimatedMoodCardState extends State<AnimatedMoodCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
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
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return ScaleTransition(
      scale: _animation,
      child: Card(
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              // Mood animation
              SizedBox(
                height: 80,
                child: moodAnimation(widget.mood),
              ),
              const SizedBox(height: 10),
              // Title
              Text(
                widget.title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : widget.color,
                ),
              ),
              const SizedBox(height: 15),
              // Slider
              SliderTheme(
                data: SliderThemeData(
                  trackHeight: 8,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
                  overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
                  activeTrackColor: widget.color,
                  inactiveTrackColor: widget.color.withOpacity(0.3),
                  thumbColor: Colors.white,
                  overlayColor: widget.color.withOpacity(0.3),
                ),
                child: Slider(
                  value: widget.value.toDouble(),
                  min: 0,
                  max: 10,
                  divisions: 10,
                  label: widget.value.toString(),
                  onChanged: widget.onChanged,
                ),
              ),
              const SizedBox(height: 5),
              // Min/Max labels
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Poor',
                    style: TextStyle(
                      color: isDark ? Colors.grey[400] : widget.color.withOpacity(0.7),
                    ),
                  ),
                  Text(
                    'Excellent',
                    style: TextStyle(
                      color: isDark ? Colors.grey[400] : widget.color.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}