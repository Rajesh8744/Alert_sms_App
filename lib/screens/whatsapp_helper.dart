import 'package:url_launcher/url_launcher.dart';

class WhatsAppHelper {
  static const String phone = "918590318390";

  static Future<void> send(String message) async {
    final url = Uri.parse(
      "https://wa.me/$phone?text=${Uri.encodeComponent(message)}",
    );

    await launchUrl(url, mode: LaunchMode.externalApplication);
  }
}
