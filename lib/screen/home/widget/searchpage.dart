import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:garbhadama1/firebase_firestore/firebase_firestore.dart';
import 'package:garbhadama1/model/category_model.dart';
import 'package:garbhadama1/screen/detail/detail.dart';

import 'package:page_transition/page_transition.dart';

import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';

class Search_Page extends StatefulWidget {
  final String? val;

  const Search_Page({Key? key, this.val}) : super(key: key);

  @override
  State<Search_Page> createState() => _Search_PageState();
}

class _Search_PageState extends State<Search_Page>with SingleTickerProviderStateMixin{
  List<CategoryModel> categoriesList = [];
  bool isLoading = false;
    late AnimationController _controller;
  late Animation<double> _animation1;
  late Animation<double> _animation2;
  bool _shimer = false;

  @override
  void initState() {
    super.initState();
    getCategoryList();
     Timer(Duration(seconds: 2), () {
      setState(() {
        _shimer = true; // Set _shimer to false after 3 seconds
      });
    });
    // Start a timer
    Timer(Duration(seconds: 3), () {
      setState(() {
        _shimer = false; // Set _shimer to false after 3 seconds
      });
    });
  
    // TODO: implement initState

    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 2),
    );

    _animation1 = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(0.35, 1.0),
      ),
    );

    _animation2 = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(0.45, 1.0),
      ),
    );
    _controller.forward();
  }

  void getCategoryList() async {
    if (widget.val == null || widget.val!.isEmpty) {
      setState(() {
        isLoading = false;
      });
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      categoriesList = await FirebaseFirestoreHelper.instance.getNear(widget.val!.toLowerCase());
    } catch (error) {
      print("Error fetching categories: $error");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  String calculateTimeDifference(String dateString) {
    DateTime postDate = DateFormat("yyyy-MM-dd HH:mm:ss").parse(dateString);
    Duration difference = DateTime.now().difference(postDate);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else if (difference.inDays == 0) {
      return 'Today';
    } else {
      return '${difference.inDays} days ago';
    }
  }

  
  Future<void> updateViewCount(String? viewId) async {
    if (viewId == null) {
      print("viewId is null");
      return;
    }

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        print("User is not authenticated");
        return;
      }

      DocumentReference doc = FirebaseFirestore.instance
          .collection("cat")
          .doc(user.uid)
          .collection("cats")
          .doc(viewId);

      // Fetch current view count
      DocumentSnapshot snapshot = await doc.get();

      // Cast the data to Map<String, dynamic>
      Map<String, dynamic>? data = snapshot.data() as Map<String, dynamic>?;

      // Get the current view count or default to 0
      int currentViewCount = data?['view'] ?? 0;

      // Update the view count
      await doc.set({"view": currentViewCount + 1}, SetOptions(merge: true));
      print("Updated view count for $viewId to ${currentViewCount + 1}");
    } catch (e) {
      print("Error updating view count: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to update view count")),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 1,
        title: AnimatedBuilder(
            animation: _controller,
            builder: (BuildContext context, Widget? child) {
              return _shimer
                  ? Transform.translate(
                                            offset: Offset(10 * (1 - _animation1.value), 0),

                      child: Opacity(
                        opacity: _animation1.value,
                        child: Shimmer.fromColors(
                            baseColor: Colors.green,
                            highlightColor: Colors.yellow,
                            child: Text(
                              "Search Results",
                              style: TextStyle(
                                  color:Colors.green,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 30),
                            )),
                      ),
                    )
                  : Transform.translate(
                      offset: Offset(-100 * (1 - _animation1.value), 0),

                      child: Opacity(
                          opacity: _animation1.value,

                          // child: Shimmer.fromColors(
                          //        baseColor: Colors.green,
                          //                       highlightColor: Colors.yellow,
                          child: Text(
                            "Search Results",
                            style: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                                fontSize: 30),
                          )),
                      // ),
                    );
            }),
        leading: InkWell(
            onTap: () {
              Navigator.pop(context);
            },
            child: Icon(Icons.arrow_back_ios)),
        backgroundColor: Colors.white,
      ),
   
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : categoriesList.isEmpty
              ? Center(child: Text("No categories available"))
              : buildCategoryList(height, width),
    );
  }

  Widget buildCategoryList(double height, double width) {
    return Container(
      padding: EdgeInsets.all(15),
      child: ListView.builder(
        itemCount: categoriesList.length,
        itemBuilder: (context, index) {
          return buildCategoryItem(categoriesList[index], height, width,index,updateViewCount);
        },
      ),
    );
  }

  Widget buildCategoryItem(CategoryModel category, double height, double width,int index, Function? onUpdateViewCount) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: () async{
         // Increment view count
        SharedPreferences prefs = await SharedPreferences.getInstance();
        int currentViewCount = prefs.getInt("num_${category.id}") ?? 0;
        prefs.setInt("num_${category.id}", currentViewCount + 1);

        // Update the view count in Firestore
        if (onUpdateViewCount != null) {
          await onUpdateViewCount!( category.viewId);
        }

        Navigator.push(
          context,
          PageTransition(
            child: DetailPage(categoryModel: category),
            type: PageTransitionType.fade,
            duration: Duration(milliseconds: 400),
          ),
        );
      },
      child: Container(
        width: width * 0.9,
        height: height * 0.2,
        margin: EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              spreadRadius: 3,
              blurRadius: 3,
              offset: Offset(2, 2),
            ),
          ],
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Stack(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: height * 0.2,
                  width: width * 0.4,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      category.image[0],
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 10),
                    Text(
                      "Rs. ${category.rent}",
                      style: TextStyle(fontSize: 18, color: Colors.black),
                    ),
                    SizedBox(height: 10),
                    Container(
                      width: width * 0.4,
                      child: Text(
                        category.address.isNotEmpty
                            ? category.address[0].toUpperCase() + category.address.substring(1)
                            : "",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.black,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: category.isFavourite ? Colors.green : Colors.red,
                        borderRadius: BorderRadius.all(Radius.circular(8)),
                      ),
                      child: Text(
                        "Posted: ${calculateTimeDifference(category.date)}",
                        style: TextStyle(fontSize: 14, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(  
                  color: Colors.black26,
                  shape: BoxShape.circle
                ),
                child: Icon(
                  category.isFavourite ? Icons.lock_open : Icons.lock_outline,
                  color: category.isFavourite ? Colors.green : Colors.red,
                  size: 25,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
