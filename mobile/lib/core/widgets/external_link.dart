import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../generated/app_localizations.dart';

Future<void> openExternalLink(BuildContext context, String url) async {
  try {
    if (await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication)) {
      return;
    }
  } catch (_) {
    // Keep the screen usable when there is no browser or a platform failure.
  }
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.aboutLinkError)),
    );
  }
}
