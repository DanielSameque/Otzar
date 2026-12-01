import 'package:flutter/material.dart';

/// Palavra da marca, no mesmo estilo do splash e do lugar acima do formulário.
class AuthBrandMark extends StatelessWidget {
  const AuthBrandMark({super.key});

  static const String text = 'Otzar';

  static TextStyle? styleOf(BuildContext context) {
    return Theme.of(context).textTheme.displayLarge?.copyWith(
      fontWeight: FontWeight.w500,
      letterSpacing: 1.4,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Text(text, style: styleOf(context));
  }
}
