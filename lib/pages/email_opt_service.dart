import 'dart:convert';
import 'package:http/http.dart' as http;

class EmailOtpService {
  // 🔹 Replace with your EmailJS credentials


  static const String serviceId = "service_34hprsk"; // Your Service ID
  static const String templateId = "template_vtvqtmb"; // Your Template ID
  static const String publicKey = "dkr8X-R1mkTvE2gFB"; // Your Public Key

  static Future<bool> sendOtpEmail(String email, String otp) async {
    final url = Uri.parse("https://api.emailjs.com/api/v1.0/email/send");

    final response = await http.post(
      url,
      headers: {
        "origin": "http://localhost", // must match authorized domain
        "Content-Type": "application/json",
      },
      body: json.encode({
        "service_id": serviceId,
        "template_id": templateId,
        "user_id": publicKey,
        "template_params": {
          "user_email": email, // matches {{user_email}} in template
          "otp_code": otp      // matches {{otp_code}} in template
        }
      }),
    );

    print("📩 EmailJS Response: ${response.body}");
    return response.statusCode == 200;
  }
}













