import 'package:flutter/material.dart';

class RoundedTonalButton extends StatelessWidget {
  const RoundedTonalButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.icon,
    this.corners = 8,
  });

  final VoidCallback? onPressed;
  final double corners;
  final String label;
  final Icon? icon;

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonalIcon(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(corners),
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
      icon: icon,
      label: Text(label),
    );
  }
}
