import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:garbhadama1/firebase_firestore/firebase_firestore.dart';
import 'package:garbhadama1/model/category_model.dart';
import 'package:garbhadama1/screen/detail/detail.dart';

import 'package:intl/intl.dart';
import 'package:page_transition/page_transition.dart';
import 'package:shimmer/shimmer.dart';

class RecommendedHouse extends StatefulWidget {
  final bool? toprent;
  const RecommendedHouse({Key? key, this.toprent}) : super(key: key);

  @override
  State<RecommendedHouse> createState() => _RecommendedHouseState();
}

class _RecommendedHouseState extends State<RecommendedHouse>
    with AutomaticKeepAliveClientMixin {
  List<CategoryModel> categoriesList = [];
  bool isLoading = true;
  late ScrollController _scrollController;

  @override
  bool get wantKeepAlive => true; // Keeps widget alive when switching tabs

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    getCategoryList();
  }

  Future<void> getCategoryList() async {
    // Avoid refetching if already loaded
    if (categoriesList.isNotEmpty) {
      setState(() {
        isLoading = false;
      });
      return;
    }

    setState(() => isLoading = true);

    try {
      categoriesList = await FirebaseFirestoreHelper.instance.getCat();
    } catch (e) {
      debugPrint("Error loading categories: $e");
    }

    setState(() => isLoading = false);
  }

  String calculateTimeDifference(String dateString) {
    try {
      DateTime postDate = DateFormat("yyyy-MM-dd HH:mm:ss").parse(dateString);
      DateTime now = DateTime.now();
      Duration difference = now.difference(postDate);
      int differenceInDays = difference.inDays;

      if (difference.inSeconds < 60) return 'Just now';
      if (difference.inMinutes < 60) return '${difference.inMinutes} minutes ago';
      if (difference.inHours < 24) return '${difference.inHours} hours ago';
      if (differenceInDays == 0) return 'Today';
      if (differenceInDays == 1) return '1 day ago';
      return '$differenceInDays days ago';
    } catch (_) {
      return '';
    }
  }

  Future<void> updateViewCount(String? viewId) async {
    if (viewId == null) return;
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final doc = FirebaseFirestore.instance
          .collection("cat")
          .doc(user.uid)
          .collection("cats")
          .doc(viewId);

      final snapshot = await doc.get();
      final data = snapshot.data() as Map<String, dynamic>?;

      int currentViewCount = data?['view'] ?? 0;
      await doc.set({"view": currentViewCount + 1}, SetOptions(merge: true));
    } catch (e) {
      debugPrint("Error updating view count: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // For AutomaticKeepAliveClientMixin
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    if (isLoading || widget.toprent == true) {
      return _buildShimmerEffect(height, width);
    }

    if (categoriesList.isEmpty) {
      return const Center(child: Text("No categories available"));
    }

    return _buildCategoryList(height, width);
  }

  Widget _buildShimmerEffect(double height, double width) {
    return Container(
      height: height * 0.45,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) => Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.white,
          child: Container(
            height: height * 0.6,
            width: width * 0.6,
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 3,
                  offset: const Offset(2, 2),
                ),
              ],
            ),
          ),
        ),
        separatorBuilder: (_, __) => const SizedBox(width: 0),
        itemCount: 5,
      ),
    );
  }

  Widget _buildCategoryList(double height, double width) {
    return Container(
      height: height * 0.45,
      color: Colors.white,
      child: ListView.builder(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        itemCount: categoriesList.length,
        itemBuilder: (context, index) {
          final category = categoriesList[index];
          return CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: () {
              Navigator.push(
                context,
                PageTransition(
                  child: DetailPage(categoryModel: category),
                  type: PageTransitionType.fade,
                  duration: const Duration(milliseconds: 400),
                ),
              ).then((_) {
                // When returning from detail page, no reload
                setState(() {});
              });
            },
            child: _buildCategoryItem(height, width, category),
          );
        },
      ),
    );
  }

  Widget _buildCategoryItem(
      double height, double width, CategoryModel category) {
    return Container(
      height: height * 0.6,
      width: width * 0.6,
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            spreadRadius: 3,
            blurRadius: 3,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(10)),
            child: CachedNetworkImage(
              imageUrl: category.image.isNotEmpty ? category.image[0] : '',
              height: height * 0.6,
              width: width * 0.6,
              fit: BoxFit.cover,
              placeholder: (context, url) =>
                  const Center(child: CircularProgressIndicator()),
              errorWidget: (context, error, stackTrace) =>
                  const Center(child: Icon(Icons.broken_image)),
            ),
          ),
          Positioned(
            right: 8,
            top: 10,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.4),
                shape: BoxShape.circle,
              ),
              child: Icon(
                category.isFavourite
                    ? Icons.lock_open_rounded
                    : Icons.lock_outline,
                size: 25,
                color: category.isFavourite ? Colors.green : Colors.red,
              ),
            ),
          ),
          Positioned(
            left: 10,
            top: 15,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: category.isFavourite ? Colors.green : Colors.red,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                calculateTimeDifference(category.date),
                style: const TextStyle(fontSize: 14, color: Colors.white),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            left: 0,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(8),
                ),
              ),
              padding: const EdgeInsets.all(10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Rs. ${category.rent}",
                            style: const TextStyle(color: Colors.white)),
                        Text(
                          category.address.isNotEmpty
                              ? category.address[0].toUpperCase() +
                                  category.address.substring(1)
                              : "",
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.favorite_outline,
                      size: 20, color: Colors.white),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
