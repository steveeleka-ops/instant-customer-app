import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../common/ui.dart';
import '../../../repositories/home_partners_repository.dart';

/// Opens a sponsor link. Websites (including Facebook pages) first ask the customer to confirm that they are
/// leaving the app. Phone and e-mail links open the phone's own call / mail screen. Only https, http, tel and
/// mailto are ever opened.
Future<void> openPartnerLink({
  required String? url,
  String? partnerId,
  String? name,
}) async {
  if (url == null || url.trim().isEmpty) {
    return;
  }
  final uri = Uri.tryParse(url.trim());
  if (uri == null) {
    return;
  }
  final scheme = uri.scheme.toLowerCase();
  if (!['https', 'http', 'tel', 'mailto'].contains(scheme)) {
    return;
  }

  if (scheme == 'https' || scheme == 'http') {
    final who = (name == null || name.trim().isEmpty) ? 'This business' : name.trim();
    final ok = await Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text("You're about to leave the Instant Provider app", style: Get.textTheme.titleLarge),
        content: Text(
          "$who will open in your browser, outside of the app. Do you want to continue?",
          style: Get.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('Stay in the app', style: TextStyle(color: Get.theme.hintColor)),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: Text('Continue', style: TextStyle(color: Get.theme.colorScheme.secondary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    if (ok != true) {
      return;
    }
  }

  if (partnerId != null && partnerId.isNotEmpty) {
    HomePartnersRepository().trackClick(partnerId);
  }
  try {
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened) {
      Get.showSnackbar(Ui.ErrorSnackBar(message: "Could not open this link.".tr));
    }
  } catch (e) {
    Get.showSnackbar(Ui.ErrorSnackBar(message: "Could not open this link.".tr));
  }
}
