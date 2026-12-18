import 'package:flutter/material.dart';

/// Branded loading screen shown while the saved session is restored.
class SplashScreen extends StatelessWidget {
  final Color brandColor;
  final IconData icon;
  final String? title;

  const SplashScreen({
    super.key,
    required this.brandColor,
    required this.icon,
    this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: brandColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(icon, size: 36, color: brandColor),
            ),
            if (title != null) ...[
              const SizedBox(height: 18),
              Text(
                title!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ],
            const SizedBox(height: 22),
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.5, color: brandColor),
            ),
          ],
        ),
      ),
    );
  }
}
