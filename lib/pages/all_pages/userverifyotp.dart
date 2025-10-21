import 'package:flutter/material.dart';
import 'package:garbhadama1/constants/custom_theme.dart';
import 'package:garbhadama1/firebase_helper/firebase_auth/firebasee_auth_helper.dart';
import 'package:garbhadama1/pages/bottom_navigation_bar.dart';

import 'package:page_transition/page_transition.dart';
import 'package:pinput/pinput.dart';

class Userverifyotp extends StatefulWidget {
  final String email;
  final String generatedOtp;
  final DateTime otpSentTime;
  final String name;
  final String password;

  const Userverifyotp({
    Key? key,
    required this.email,
    required this.generatedOtp,
    required this.otpSentTime,
    required this.name,
    required this.password,
  }) : super(key: key);

  @override
  State<Userverifyotp> createState() => _UserverifyotpState();
}

class _UserverifyotpState extends State<Userverifyotp> {
  final TextEditingController otpController = TextEditingController();

  /// Verify OTP entered by user
  void _verifyOtp() async { // ⬅️ MOVED 'async' HERE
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
        const SnackBar(
            content: Text("⌛ OTP expired. Please request a new one.")),
      );
      return;
    }

    // Check OTP match
    if (enteredOtp == widget.generatedOtp) {
      // 1. Show Success Message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("🎉 OTP Verified Successfully for ${widget.email}")),
      );

      // 2. Perform Firebase Sign-Up
      // Note: We need to use 'await' here to wait for Firebase to complete
      bool isLogined = await FirebaseAuthHelper.instance.signUp(
        widget.name,
        widget.email,
        widget.password,
        context,
      );
      
      // 3. Handle Navigation based on Sign-Up Result
      if (isLogined) {
        // Pop the current route (OTP verification screen) to keep the flow clean
        // Note: The original code had a pop and then a pushReplacement,
        // which can be simplified to just a pushReplacement to the home screen.
        
        Navigator.pushReplacement(
          context,
          PageTransition(
            child: const Bottom_Navigation_Bar(),
            type: PageTransitionType.fade,
            duration: const Duration(milliseconds: 400),
          ),
        );
      } else {
        // If sign-up failed (e.g., email already exists, network error)
        // Note: Your FirebaseAuthHelper should handle showing an error message
        // but it's good practice to have a fallback.
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("❌ Account creation failed. Please try again.")),
        );
      }
    } else {
      // Invalid OTP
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
            
            padding: const EdgeInsets.symmetric(horizontal: 15,vertical: 50),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Create the New Account", // Note: Title still says "Recover Password"
                  style: TextStyle(
                    color: CustomTheme.primaryColor,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                // ... (rest of the UI code is unchanged) ...
                const SizedBox(height: 30),
              Container(
              width: 400,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle, // shape alone makes it circular
                //color: CustomTheme.primaryColor, // background color
                image: DecorationImage(
                  image: AssetImage('assets/house.png'),
                  fit: BoxFit.cover, // make the image fit inside the circle
                ),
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
    );
  }
}