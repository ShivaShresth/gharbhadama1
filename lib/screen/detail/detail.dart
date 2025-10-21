import 'package:flutter/material.dart';
import 'package:garbhadama1/model/category_model.dart';
import 'package:garbhadama1/pages/all_pages/list_of_operator.dart';
import 'package:garbhadama1/pages/all_pages/recents.dart';
import 'package:garbhadama1/screen/detail/widget/about.dart';
import 'package:garbhadama1/screen/detail/widget/content_intro.dart';
import 'package:garbhadama1/screen/detail/widget/detail_app_bar.dart';

import 'package:url_launcher/url_launcher.dart';

class DetailPage extends StatefulWidget {
  final CategoryModel? categoryModel;
  final int? plus;

  const DetailPage({super.key, this.categoryModel, this.plus});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage>
    with AutomaticKeepAliveClientMixin {
  String? number;
  Uri dialNumber = Uri(scheme: 'tel', path: '');
  final Uri whatApp = Uri.parse("https://wa.me/122");

  late Future<CategoryModel?> _futureCategory; // Cached future

  @override
  void initState() {
    super.initState();
    _futureCategory = loadData(); // Initialize once
  }

  // Simulated async load (replace with Firebase if needed)
  Future<CategoryModel?> loadData() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return widget.categoryModel;
  }

  Future<void> callNumber() async {
    if (await canLaunchUrl(dialNumber)) {
      await launchUrl(dialNumber);
    } else {
      print("Cannot launch $dialNumber");
    }
  }

  @override
  bool get wantKeepAlive => true; // Keeps widget alive in memory

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required when using AutomaticKeepAliveClientMixin
    double width = MediaQuery.of(context).size.width;

    return FutureBuilder<CategoryModel?>(
      future: _futureCategory, // Use cached future
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        } else if (snapshot.hasError) {
          return const Scaffold(
            body: Center(child: Text("Error loading data")),
          );
        } else if (!snapshot.hasData || snapshot.data == null) {
          return const Scaffold(
            body: Center(child: Text("No data available")),
          );
        }

        final category = snapshot.data!;

        return Scaffold(
          body: Stack(
            children: [
              SingleChildScrollView(
                key: const PageStorageKey('DetailPageScroll'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DetailAppBar(
                      categoryModel: category,
                      plus: widget.plus ?? 0,
                    ),
                    const SizedBox(height: 0),
                    ContentIntro(categoryModel: category),
                    const SizedBox(height: 30),
                    List_Of_Operator(categoryModel: category),
                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Container(
                        height: 2,
                        width: width / 1.06,
                        color: Colors.grey,
                      ),
                    ),
                    About(categoryModel: category),
                    const SizedBox(height: 20),
                    const Padding(
                      padding: EdgeInsets.only(left: 16, bottom: 10),
                      child: Text(
                        "Related",
                        style: TextStyle(
                          decoration: TextDecoration.underline,
                          decorationColor: Colors.green,
                          decorationThickness: 3,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Recents(),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
              Positioned(
                bottom: 0,
                child: Container(
                  width: width,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.4),
                        spreadRadius: 3,
                        blurRadius: 3,
                        offset: const Offset(2, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 16),
                      InkWell(
                        onTap: () => launchUrl(whatApp),
                        child: Image.asset("assets/whatapp.png"),
                      ),
                      const SizedBox(width: 20),
                      const Spacer(),
                      InkWell(
                        onTap: () {
                          final Uri emailUri = Uri(
                            scheme: 'mailto',
                            path: "bikram@gmail.com",
                            queryParameters: {
                              'subject': 'Give us a Like',
                              'body': 'Don\'t forget to subscribe'
                            },
                          );
                          launchUrl(emailUri);
                        },
                        child: Image.asset("assets/gmail.png"),
                      ),
                      const SizedBox(width: 20),
                      const Spacer(),
                      InkWell(
                        onTap: () {
                          number = category.phonenumber ?? '';
                          if (number!.isNotEmpty) {
                            dialNumber = Uri(scheme: 'tel', path: number);
                            callNumber();
                          }
                        },
                        child: Image.asset("assets/call.webp", height: 50),
                      ),
                      const SizedBox(width: 20),
                      const Spacer(),
                      InkWell(
                        onTap: () async {
                          final Uri smsUri = Uri(
                            scheme: 'sms',
                            path: category.phonenumber ?? '1234567890',
                            queryParameters: {'body': 'Hello!'},
                          );
                          if (await canLaunchUrl(smsUri)) {
                            await launchUrl(smsUri);
                          } else {
                            print("Cannot launch SMS");
                          }
                        },
                        child: Image.asset("assets/message.png", height: 50),
                      ),
                      const SizedBox(width: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
