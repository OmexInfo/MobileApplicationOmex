import 'package:flutter/material.dart';
import 'package:prosis_pro/l10n/app_texts.dart';

/// Compact label/value chip used on mobile engine spec cards (list + details).
class SpecItemMobile extends StatelessWidget {
  final String label;
  final String value;
  final bool allowWrap;

  const SpecItemMobile(
    this.label,
    this.value, {
    super.key,
    this.allowWrap = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            appText(context, label),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
              letterSpacing: 0.3,
            ),
            maxLines: allowWrap ? 2 : 1,
            overflow: allowWrap ? TextOverflow.visible : TextOverflow.ellipsis,
            softWrap: allowWrap,
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1976D2),
            ),
            maxLines: allowWrap ? 2 : 1,
            overflow: allowWrap ? TextOverflow.visible : TextOverflow.ellipsis,
            softWrap: allowWrap,
          ),
        ),
      ],
    );
  }
}
