import 'package:flutter/material.dart';
import 'package:garbhadama1/constants/custom_theme.dart';
import 'package:garbhadama1/pages/bottom_navigation_bar.dart';

import 'package:page_transition/page_transition.dart';
import 'package:pinput/pinput.dart';

class OtpScreen extends StatefulWidget {
  final String email;
  final String generatedOtp;
  final DateTime otpSentTime;

  const OtpScreen({
    Key? key,
    required this.email,
    required this.generatedOtp,
    required this.otpSentTime,
  }) : super(key: key);

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final TextEditingController otpController = TextEditingController();

  /// Verify OTP entered by user
  void _verifyOtp() {
    final enteredOtp = otpController.text.trim();

    if (enteredOtp.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ Please enter the OTP")),
      );
      return;
    }

    // Expire OTP after 5 minutes
    if (DateTime.now().difference(widget.otpSentTime).inMinutes >= 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⌛ OTP expired. Please request a new one.")),
      );
      return;
    }

    // Check OTP match
    if (enteredOtp == widget.generatedOtp) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("🎉 OTP Verified Successfully for ${widget.email}")),
      );

      Navigator.pushReplacement(
        context,
        PageTransition(
          child: const Bottom_Navigation_Bar(),
          type: PageTransitionType.fade,
          duration: const Duration(milliseconds: 400),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ Invalid OTP. Please try again.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: SizedBox(
             // height: MediaQuery.of(context).size.height,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: 60,),
                  Text(
                    "Recover Password",
                    style: TextStyle(
                      color: CustomTheme.primaryColor,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 30),
                  Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: CustomTheme.primaryColor,
                    ),
                    child: const Icon(
                      Icons.lock_open_outlined,
                      size: 130,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "Enter the 6-digit OTP sent to",
                    style: TextStyle(fontSize: 18, color: Colors.grey[700]),
                  ),
                  Text(
                    widget.email,
                    style: TextStyle(
                      fontSize: 18,
                      color: CustomTheme.primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 30),

                  /// OTP Input Field
                  Pinput(
                    controller: otpController,
                    length: 6,
                    showCursor: true,
                    defaultPinTheme: PinTheme(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: CustomTheme.primaryColor),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  /// Verify Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: CustomTheme.primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _verifyOtp,
                      child: const Text(
                        "Verify OTP",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  /// Resend OTP (optional placeholder)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Didn’t receive the code? "),
                      GestureDetector(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                "🔁 Resend OTP feature coming soon!",
                              ),
                            ),
                          );
                        },
                        child: Text(
                          "Resend",
                          style: TextStyle(
                            color: CustomTheme.primaryColor,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                            decorationColor: CustomTheme.primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
