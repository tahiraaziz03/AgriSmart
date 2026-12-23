import 'package:flutter/material.dart';
import '../l10n/app_lang.dart';

/// Switches between English and Urdu. Made for dark backgrounds.
class LangButton extends StatelessWidget {
  const LangButton({super.key});

  @override
  Widget build(BuildContext context) {
    AppLang.watch(context);
    return TextButton.icon(
      onPressed: AppLang.toggle,
      style: TextButton.styleFrom(foregroundColor: Colors.white),
      icon: const Icon(Icons.language_rounded, size: 18),
      label: Text(AppLang.isUrdu ? 'English' : 'اردو'),
    );
  }
}
