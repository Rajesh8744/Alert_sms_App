import 'package:url_launcher/url_launcher.dart';

class SmsHelper {
  static Future<void> sendSms(String phone, String message) async {
    final smsUri = Uri(
      scheme: 'sms',
      path: phone,
      queryParameters: {'body': message},
    );

    if (await canLaunchUrl(smsUri)) {
      await launchUrl(smsUri, mode: LaunchMode.externalApplication);
    } else {
      print("SMS Launch Failed");
    }
  }
}
