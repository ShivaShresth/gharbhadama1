import 'dart:math';
import 'package:email_validator/email_validator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:garbhadama1/constants/custom_theme.dart';
import 'package:garbhadama1/pages/all_pages/userverifyotp.dart';
import 'package:garbhadama1/pages/email_opt_service.dart';
import 'package:garbhadama1/widgets/custom_text_field.dart';

import 'package:page_transition/page_transition.dart';

class Validateuser extends StatefulWidget {
  final TextEditingController email;
  final String name;
  final String password;
  const Validateuser({super.key,required this.email, required this.name, required this.password});
  

  @override
  State<Validateuser> createState() => _ValidateuserState();
}

class _ValidateuserState extends State<Validateuser> {
  String email = "";
  TextEditingController emailController = TextEditingController();
  String? generatedOtp;
  bool sending = false;
  DateTime? otpSentTime;
  

  final _formKey = GlobalKey<FormState>();

  // Generate 6-digit OTP
  String _generateOtp() {
    return (100000 + Random().nextInt(900000)).toString();
  }

  // ✅ Fixed OTP sending function
  void _sendOtp() async {
    final email = widget.email.text.trim();
    if (email.isEmpty) {
      showSnackbar(context, "Please enter your email");
      return;
    }

    setState(() => sending = true);

    generatedOtp = _generateOtp();
    otpSentTime = DateTime.now();

    bool success = await EmailOtpService.sendOtpEmail(email, generatedOtp!);

    setState(() => sending = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("✅ OTP sent to $email")),
      );

      // Navigate to OTP screen
      Navigator.push(
        context,
        PageTransition(
          child: Userverifyotp(
            name:widget.name ,
            password:widget.password ,
            email: email,
            generatedOtp: generatedOtp!, otpSentTime: DateTime.now(),
          ),
          type: PageTransitionType.fade,
          duration: Duration(milliseconds: 400),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Failed to send OTP. Try again.")),
      );
    }
  }

  // ✅ Show snackbar helper
  void showSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Stack(
          children: [
            // Background section
            Container(
              height: MediaQuery.of(context).size.height / 1.78,
              width: MediaQuery.of(context).size.width,
              decoration: BoxDecoration(
                color: CustomTheme.primaryColor,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.elliptical(
                    MediaQuery.of(context).size.width,
                    105.0,
                  ),
                ),
              ),
            ),

            // Foreground content
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(top: 90, left: 5, right: 5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        "Validate User",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        "GET OTP Check the Email",
                        style: TextStyle(
                          color: Color(0xFFbbb0ff),
                          fontSize: 18.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 130),

                    // Email input form
                    Container(
                      margin: EdgeInsets.symmetric(vertical: 20, horizontal: 10),
                      child: Material(
                        elevation: 5.0,
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                CustomTextField(
                                  hintText: "ABC@gmail.com",
                                  label: "Email",
                                  prefixIcon: Icons.email_outlined,
                                  controller:widget.email ,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return "Email cannot be empty";
                                    } else if (!EmailValidator.validate(value)) {
                                      return "Please enter a valid email address";
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 60),

                    // Recover Button
                    GestureDetector(
                      onTap: () {
                        if (_formKey.currentState!.validate()) {
                          _sendOtp();
                        }
                      },
                      child: Center(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 8.0),
                          width: MediaQuery.of(context).size.width,
                          child: Material(
                            elevation: 5.0,
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: CustomTheme.primaryColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Center(
                                child: Text(
                                  sending ? "SENDING..." : "GET",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18.0,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
