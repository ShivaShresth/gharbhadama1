// import 'package:firebase_core/firebase_core.dart';
// import 'package:flutter/material.dart';
// import 'package:garbhadama/firebase_helper/firebase_auth/firebasee_auth_helper.dart';
// import 'package:garbhadama/firebase_options.dart';
// import 'package:garbhadama/pages/all_pages/splash_screen.dart';
// import 'package:garbhadama/pages/bottom_navigation_bar.dart';
// import 'package:garbhadama/provider/app_provider.dart';
// import 'package:garbhadama/provider/categories_provider.dart';
// import 'package:provider/provider.dart';


// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp(
//     options: DefaultFirebaseOptions.currentPlatform,
//   );

//   runApp(MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MultiProvider(
//       providers: [
//         ChangeNotifierProvider(create: (context) => AppProvider()),
//         ChangeNotifierProvider(create: (context) => CategoriesProvider())
//       ],
//       child: MaterialApp(
//         debugShowCheckedModeBanner: false,
//         // theme: ThemeData(
//         //   backgroundColor: Color(0xFFF5F6F6),
//         //   primaryColor: Color(0xFF811B83),
//         //   textTheme: TextTheme(headline1: TextStyle(color: Color(0xFF100E34),
//         //   ),
//         //   bodyText1: TextStyle(color: Color(0xFF100E34).withOpacity(0.5)),
//         //   )
//         // ),
//         home: StreamBuilder(
//           stream: FirebaseAuthHelper.instance.getAuthChange,
//           builder: (context, snapshot) {
//             if (snapshot.hasData) {
//               return Bottom_Navigation_Bar();
//             }
//             return SplashScreen();
//           },
//         ),
//       ),
//     );
//   }
// }

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:garbhadama1/firebase_options.dart';
import 'package:garbhadama1/pages/all_pages/splash_screen.dart';
import 'package:garbhadama1/provider/app_provider.dart';
import 'package:garbhadama1/provider/categories_provider.dart';

import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => AppProvider()),
        ChangeNotifierProvider(create: (context) => CategoriesProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: SplashScreen(), // ✅ Always show splash first
      ),
    );
  }
  
}

