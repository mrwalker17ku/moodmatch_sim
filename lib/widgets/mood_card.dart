import 'package:flutter/material.dart';

// Premium MoodCard with Hover Effect Simulation
class PremiumMoodCard extends StatefulWidget {
  final String mood;
  final String emoji;
  final Color color;
  final VoidCallback onTap;

  const PremiumMoodCard({
    super.key,
    required this.mood,
    required this.emoji,
    required this.color,
    required this.onTap,
  });

  @override
  State<PremiumMoodCard> createState() => _PremiumMoodCardState();
}

class _PremiumMoodCardState extends State<PremiumMoodCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: _isHovered ? 170 : 160,
          height: _isHovered ? 170 : 160,
          margin: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                widget.color,
                widget.color.withOpacity(0.7),
              ],
            ),
            borderRadius: BorderRadius.circular(40), // Very rounded
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(_isHovered ? 0.5 : 0.3),
                blurRadius: _isHovered ? 20 : 15,
                spreadRadius: _isHovered ? 3 : 2,
                offset: Offset(0, _isHovered ? 12 : 8),
              ),
            ],
            border: Border.all(
              color: Colors.white.withOpacity(0.2),
              width: 2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: _isHovered ? 80 : 70,
                height: _isHovered ? 80 : 70,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(_isHovered ? 0.3 : 0.2),
                  borderRadius: BorderRadius.circular(40),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white.withOpacity(0.1),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Center(
                  child: AnimatedScale(
                    duration: const Duration(milliseconds: 300),
                    scale: _isHovered ? 1.2 : 1.0,
                    child: Text(
                      widget.emoji,
                      style: const TextStyle(fontSize: 40),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 300),
                style: TextStyle(
                  fontSize: _isHovered ? 24 : 22,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 4,
                      offset: const Offset(1, 1),
                    ),
                  ],
                ),
                child: Text(widget.mood),
              ),
            ],
          ),
        ),
      ),
    );
  }
}