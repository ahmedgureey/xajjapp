import 'package:flutter/material.dart';

/// "DRAFT — NOT REVIEWED" marker for placeholder or unapproved content.
/// Shown on evidence, Arabic text and illustration components whenever
/// `approved` is false (REQUIREMENTS RC-05).
class ReviewStatusLabel extends StatelessWidget {
  const ReviewStatusLabel({super.key});

  @override
  Widget build(BuildContext context) {
    // Hidden at the owner's request (after Phase 20). The widget is kept
    // so it can be shown again; the publication policy still hides
    // unapproved content in production builds.
    return const SizedBox.shrink();
  }
}
