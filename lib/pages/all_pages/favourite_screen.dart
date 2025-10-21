import 'dart:async';

import 'package:flutter/material.dart';
import 'package:garbhadama1/model/category_model.dart';
import 'package:garbhadama1/screen/detail/detail.dart';

import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shimmer/shimmer.dart';
import '../../provider/app_provider.dart';

class FavouriteScreen extends StatefulWidget {
    ScrollController? scrollController;

  
   FavouriteScreen({Key? key,this.scrollController}) : super(key: key);

  @override
  State<FavouriteScreen> createState() => _FavouriteScreenState();
}

class _FavouriteScreenState extends State<FavouriteScreen>with SingleTickerProviderStateMixin{
  bool isLoading = false;
   late AnimationController _controller;
  late Animation<double> _animation1;
  late Animation<double> _animation2;
  bool _shimer = false;


@override
void initState() {
  super.initState();
  getCategoryList();

  Timer(Duration(seconds: 1), () {
    if (mounted) { // Check if the widget is still in the tree
      setState(() {
        _shimer = true;
      });
    }
  });

  // Start a timer
  Timer(Duration(seconds: 2), () {
    if (mounted) { // Check if the widget is still in the tree
      setState(() {
        _shimer = false;
      });
    }
  });

  _controller = AnimationController(
    vsync: this,
    duration: Duration(seconds: 1),
  )..repeat(reverse: true);

  _animation1 = Tween<double>(begin: 0, end: 1).animate(
    CurvedAnimation(
      parent: _controller,
      curve: Interval(0.1, 0.4),
    ),
  );

  // _animation2 = Tween<double>(begin: 0.1, end: 0.1).animate(
  //   CurvedAnimation(
  //     parent: _controller,
  //     curve: Interval(1, 1.0),
  //   ),
  // );

  _controller.forward();
}


  Future<void> getCategoryList() async {
    setState(() {
      isLoading = true;
    });

    try {
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      await appProvider.loadFavouriteProducts();
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
      bool _isBottomBarVisible = true;


    return Scaffold(
      backgroundColor: Colors.white,
       appBar: AppBar(
        elevation: 1,
        automaticallyImplyLeading: false,
        title: AnimatedBuilder(
            animation: _controller,
            builder: (BuildContext context, Widget? child) {
                          if (!mounted) return Container(); // Safely return an empty container if not mounted
              return _shimer
                  ? Transform.translate(
                                            offset: Offset(-10 * (1 - _animation1.value), 0),

                      child: Opacity(
                        opacity: _animation1.value,
                        child: Shimmer.fromColors(
                            baseColor: Colors.green,
                            highlightColor: Colors.yellow,
                            child: Text(
                              "Favourites",
                              style: TextStyle(
                                  color:Colors.green,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 30),
                            )),
                      ),
                    )
                  : Transform.translate(
                      offset: Offset(-10 * (1 - _animation1.value), 0),

                      child: Opacity(
                          opacity: _animation1.value,

                          // child: Shimmer.fromColors(
                          //        baseColor: Colors.green,
                          //                       highlightColor: Colors.yellow,
                          child: Text(
                            "Favourites",
                            style: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                                fontSize: 30),
                          )),
                      // ),
                    );
            }),

        
        backgroundColor: Colors.white,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : appProvider.getFavouriteProductList.isEmpty
              ? Center(
                  child: Text(
                    "No favourites yet",
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                )
              : ListView.builder(
                controller: widget.scrollController,
                  itemCount: appProvider.getFavouriteProductList.length,
                  padding: EdgeInsets.all(12),
                  itemBuilder: (ctx, index) {
                    CategoryModel category =
                        appProvider.getFavouriteProductList[index];
                    return InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DetailPage(
                              categoryModel:appProvider. getFavouriteProductList[index],
                              plus: 1,
                            ),
                          ),
                        );
                      },
                      child: Card(
                        elevation: 2,
                        margin: EdgeInsets.symmetric(vertical: 8),
                        child: ListTile(
                          leading: category.image.isNotEmpty
                              ? Image.network(
                                  category.image[0],
                                  height: 50,
                                  width: 50,
                                  fit: BoxFit.cover,
                                )
                              : SizedBox(
                                  height: 50,
                                  width: 50,
                                  child: Center(
                                    child: Text("Not Available"),
                                  ),
                                ),
                          title: Text(category.name ?? "Unnamed Category"),
                          subtitle: Text(category.description ??
                              "No description available"),
                          trailing: IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              SharedPreferences prefs =
                                  await SharedPreferences.getInstance();
                              await prefs.remove(category.description!);

                              final user = FirebaseAuth.instance.currentUser;
                              final viewId = category.viewId;

                              DocumentReference doc = FirebaseFirestore
                                  .instance
                                  .collection("cat")
                                  .doc(user!.uid)
                                  .collection("cats")
                                  .doc(viewId);

                              try {
                                await doc.set(
                                  {"isFavourite": false},
                                  SetOptions(merge: true),
                                );

                                appProvider.toggleFavouriteProduct(category);
                              } catch (e) {
                                print("Error removing from Firestore: $e");
                              }
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
