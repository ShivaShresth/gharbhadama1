// import 'package:flutter/material.dart';
// import 'dart:async';

// import 'package:garbhadama/pages/bottom_navigation_bar.dart';


// class SplashScreen extends StatefulWidget {
//   @override
//   _SplashScreenState createState() => _SplashScreenState();
// }

// class _SplashScreenState extends State<SplashScreen> {
//   @override
//   void initState() {
//     super.initState();
//     // Add a delay before navigating to the home screen (2 seconds)
//     try {
//       Timer(Duration(seconds: 3), () {
//         // Navigate to Bottom_Navigation_Bar after the delay
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (context) => Bottom_Navigation_Bar()),
//         );
//       });
//     } catch (e) {
//       // Handle any errors or exceptions that may occur during the navigation
//       print("Error during navigation: $e");
//       // Optionally, show a snackbar or dialog to notify the user
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error occurred, please try again later.')),
        
//       );
//        Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (context) => Bottom_Navigation_Bar()),
//         );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white, // Splash screen background color
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: <Widget>[
//             // Icon(
//             //   Icons.home, // You can replace this with any logo/icon
//             //   size: 100,
//             //   color: Colors.white,
//             // ),
//             Image.asset("assets/gar-bhadama.png"),
//             SizedBox(height: 20),
//             Text(
//               'Ghar-Bhadama',
//               style: TextStyle(
//                 color: Colors.black,
//                 fontSize: 34,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:garbhadama1/constants/custom_theme.dart';
import 'package:garbhadama1/pages/bottom_navigation_bar.dart';


class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Timer(const Duration(seconds: 3), () async {
      final user = FirebaseAuth.instance.currentUser; // ✅ fixed here
      if (user != null) {
        // ✅ User is logged in → go to home
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => Bottom_Navigation_Bar()),
        );
      } else {
        // ❌ Not logged in → go to login page
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => Bottom_Navigation_Bar()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     // backgroundColor: Colors.deepPurple,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children:  [
          Container(
          //  color: Colors.amber,
            child: Image.asset("assets/house.png",height: 170,width:400, fit: BoxFit.cover,)),

          //  Icon(Icons.spa, color: Colors.white, size: 100),
            Text(
              "Gar-BhadaMa",
              style: TextStyle(
                  color:CustomTheme.primaryColor,
                  fontSize: 28,
                  fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
