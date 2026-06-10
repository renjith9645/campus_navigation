import 'package:flutter/material.dart';

class DirectionPad extends StatelessWidget {
  const DirectionPad({
    super.key,
    required this.onForward,
    required this.onLeft,
    required this.onRight,
    required this.onBackward,
    required this.onStop,
  });

  final VoidCallback onForward;
  final VoidCallback onLeft;
  final VoidCallback onRight;
  final VoidCallback onBackward;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final ringColor = colorScheme.primary.withOpacity(0.15);
    final iconColor = colorScheme.primary;
    final stopColor = colorScheme.secondary;

    return Center(
      child: Column(
        children: [
          _PadButton(
            label: 'Forward',
            icon: Icons.arrow_upward_rounded,
            fill: ringColor,
            iconColor: iconColor,
            onTap: onForward,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _PadButton(
                label: 'Left',
                icon: Icons.arrow_back_rounded,
                fill: ringColor,
                iconColor: iconColor,
                onTap: onLeft,
              ),
              const SizedBox(width: 12),
              _PadButton(
                label: 'Stop',
                icon: Icons.stop_rounded,
                fill: stopColor,
                iconColor: Colors.white,
                size: 68,
                onTap: onStop,
              ),
              const SizedBox(width: 12),
              _PadButton(
                label: 'Right',
                icon: Icons.arrow_forward_rounded,
                fill: ringColor,
                iconColor: iconColor,
                onTap: onRight,
              ),
            ],
          ),
          const SizedBox(height: 8),
          _PadButton(
            label: 'Backward',
            icon: Icons.arrow_downward_rounded,
            fill: ringColor,
            iconColor: iconColor,
            onTap: onBackward,
          ),
        ],
      ),
    );
  }
}

class _PadButton extends StatelessWidget {
  const _PadButton({
    required this.label,
    required this.icon,
    required this.fill,
    required this.iconColor,
    required this.onTap,
    this.size = 56,
  });

  final String label;
  final IconData icon;
  final Color fill;
  final Color iconColor;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkResponse(
        onTap: onTap,
        radius: size * 0.75,
        child: Container(
          height: size,
          width: size,
          decoration: BoxDecoration(
            color: fill,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Icon(icon, color: iconColor, size: size * 0.42),
        ),
      ),
    );
  }
}
