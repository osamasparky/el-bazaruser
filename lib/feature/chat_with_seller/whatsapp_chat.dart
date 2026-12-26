import 'package:url_launcher/url_launcher.dart';

/// Opens a WhatsApp chat with [phone]. Only the digits of the number are used,
/// so "+20 100 000 0001" and "201000000001" both work.
Future<void> openWhatsappChat(String phone, {String? text}) async {
  final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) return;

  final uri = Uri(
    scheme: 'https',
    host: 'api.whatsapp.com',
    path: 'send/',
    queryParameters: {
      'phone': digits,
      if (text != null && text.isNotEmpty) 'text': text,
    },
  );

  await launchUrl(uri, mode: LaunchMode.externalApplication);
}
