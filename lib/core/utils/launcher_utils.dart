import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class LauncherUtils {
  LauncherUtils._();

  static Future<void> callNumber(BuildContext context, String phone) async {
    final normalized = phone.trim().replaceAll(RegExp(r'[\s\-()]'), '');
    if (normalized.isEmpty) return;

    final uri = Uri(scheme: 'tel', path: normalized);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the phone dialer.')),
      );
    }
  }

  static Future<void> sendEmail(
    BuildContext context,
    String email, {
    String? subject,
  }) async {
    final trimmed = email.trim();
    if (trimmed.isEmpty) return;

    final uri = Uri(
      scheme: 'mailto',
      path: trimmed,
      queryParameters: subject != null ? {'subject': subject} : null,
    );
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open an email app.')),
      );
    }
  }
}
