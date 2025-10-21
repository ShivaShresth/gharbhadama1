import 'package:email_validator/email_validator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:garbhadama1/constants/custom_theme.dart';
import 'package:garbhadama1/pages/login.dart';
import 'package:garbhadama1/widgets/custom_text_field.dart';


class Forget_Password extends StatefulWidget {

  Forget_Password({super.key});

  @override
  State<Forget_Password> createState() => _Forget_PasswordState();
}

class _Forget_PasswordState extends State<Forget_Password> {
  // Use a final keyword for controllers in a StatelessWidget for best practice
  final TextEditingController emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  // A method to show a snackbar with a message
  void showSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  // The main build method for the UI
  @override
  Widget build(BuildContext context) {
    double height=MediaQuery.of(context).size.height;
    return Scaffold(
      
    
      body: SingleChildScrollView(
        child: Stack(
          children: [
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
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(top: 120),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Text(
                          "Forgot Password",
                          textAlign: TextAlign.center,
                                 style: TextStyle(
                                color:Colors.white,
                                fontSize: 26.0,
                        
                                fontWeight: FontWeight.bold,
                              )
                        ),
                      ),
                    ),
                    const Text(
                      "Enter your email address to receive a password reset link.",
                      textAlign: TextAlign.center,
                             style: TextStyle(
                            color:Color(0xFFbbb0ff),
                            fontSize: 18.0,

                            fontWeight: FontWeight.bold,
                          )
                    ),
                     SizedBox(height:height/6),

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
                                  controller:emailController ,
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return "Email cannot be empty";
                                    } else if (!EmailValidator.validate(value.trim())) {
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

                    // TextField(
                    //   controller: emailController,
                    //   keyboardType: TextInputType.emailAddress,
                    //   decoration: InputDecoration(
                    //     border: OutlineInputBorder(
                    //       borderRadius: BorderRadius.circular(12.0),
                    //     ),
                    //     labelText: "Enter Email",
                    //     hintText: "example@email.com",
                    //   ),
                    // ),
                    const SizedBox(height: 24.0),

                       // Recover Button
                    GestureDetector(
                      onTap: () async{
                        final String mail = emailController.text.trim();
              
                        if (mail.isEmpty) {
                          showSnackbar(context, "Please enter your email address.");
                          return;
                        }
              
                        try {
                          // This is the core Firebase method to send a password reset email
                          await FirebaseAuth.instance.sendPasswordResetEmail(email: mail);
                          
                          // Success message to the user
                          showSnackbar(context, "Password reset link sent to your email! ✅");
              
                          // Navigate the user back to the login page after a short delay
                          Future.delayed(const Duration(seconds: 2), () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (context) => Login()),
                            );
                          });
              
                        } on FirebaseAuthException catch (e) {
                          // Handle specific Firebase Authentication errors
                          String errorMessage = "An unknown error occurred.";
                          if (e.code == 'invalid-email') {
                            errorMessage = "The email address is not valid. Please check the format.";
                          } else if (e.code == 'user-not-found') {
                            errorMessage = "No user found with that email.";
                          }
                          
                          showSnackbar(context, errorMessage);
                          print('Firebase Auth Error: ${e.code} - ${e.message}');
                        } catch (err) {
                          // Catch any other unexpected errors
                          showSnackbar(context, "An unexpected error occurred.");
                          print('General Error: $err');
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
                                  "Recovery Password",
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
                    // ElevatedButton(
                    //   onPressed: () async {
                    //     // final String mail = emailController.text.trim();
              
                    //     // if (mail.isEmpty) {
                    //     //   showSnackbar(context, "Please enter your email address.");
                    //     //   return;
                    //     // }
              
                    //     // try {
                    //     //   // This is the core Firebase method to send a password reset email
                    //     //   await FirebaseAuth.instance.sendPasswordResetEmail(email: mail);
                          
                    //     //   // Success message to the user
                    //     //   showSnackbar(context, "Password reset link sent to your email! ✅");
              
                    //     //   // Navigate the user back to the login page after a short delay
                    //     //   Future.delayed(const Duration(seconds: 2), () {
                    //     //     Navigator.pushReplacement(
                    //     //       context,
                    //     //       MaterialPageRoute(builder: (context) => Login()),
                    //     //     );
                    //     //   });
              
                    //     // } on FirebaseAuthException catch (e) {
                    //     //   // Handle specific Firebase Authentication errors
                    //     //   String errorMessage = "An unknown error occurred.";
                    //     //   if (e.code == 'invalid-email') {
                    //     //     errorMessage = "The email address is not valid. Please check the format.";
                    //     //   } else if (e.code == 'user-not-found') {
                    //     //     errorMessage = "No user found with that email.";
                    //     //   }
                          
                    //     //   showSnackbar(context, errorMessage);
                    //     //   print('Firebase Auth Error: ${e.code} - ${e.message}');
                    //     // } catch (err) {
                    //     //   // Catch any other unexpected errors
                    //     //   showSnackbar(context, "An unexpected error occurred.");
                    //     //   print('General Error: $err');
                    //     // }
                    //   },
                    //   child: const Text("Reset Password"),
                    // ),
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
