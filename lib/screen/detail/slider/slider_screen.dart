import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_controller.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:garbhadama1/model/category_model.dart';
import 'package:garbhadama1/pages/all_pages/photo_view_page.dart';
import 'package:garbhadama1/provider/app_provider.dart';
import 'package:garbhadama1/service/shared_pref.dart';

import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';

class SliderScreen extends StatefulWidget {
  final CategoryModel? categoryModel;
  final int? plus;

  const SliderScreen({Key? key, this.categoryModel, this.plus}) : super(key: key);

  @override
  State<SliderScreen> createState() => _SliderScreenState();
}

class _SliderScreenState extends State<SliderScreen>
    with AutomaticKeepAliveClientMixin {
  List<String>? imageList;
  final CarouselSliderController carouselSliderController = CarouselSliderController();
  int currentIndex = 0;
  double? num;
  List<String> displayedImages = [];
  bool showAllImages = false;
  int? plus;
  bool _isDataLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadDataOnce();
  }

  void _loadDataOnce() async {
    if (_isDataLoaded) return;
    await loadImages();
    if (mounted) {
      setState(() {
        _isDataLoaded = true;
      });
    }
  }

  Future<void> loadImages() async {
    String? userNumber = await SharedPreferenceHelper().getNumber();
    num = double.tryParse(userNumber ?? '') ?? 0;

    imageList = widget.categoryModel?.image.cast<String>() ?? [];
    updateDisplayedImages();

    if (mounted && !_isDataLoaded) {
      setState(() {});
    }
  }

  void updateDisplayedImages() {
    if (imageList == null) return;
    displayedImages = showAllImages ? imageList! : imageList!.take(3).toList();
  }

  Future<void> fetchPlusValue() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final docRef = FirebaseFirestore.instance
          .collection("cat")
          .doc(user.uid)
          .collection("cats")
          .doc(widget.categoryModel?.viewId);

      final snapshot = await docRef.get();

      if (snapshot.exists) {
        final data = snapshot.data() as Map<String, dynamic>?;
        if (data != null) {
          if (mounted) {
            setState(() {
              plus = data['view'] ?? 0;
            });
          }
        }
      }
    } catch (e) {
      debugPrint("Error fetching data from Firestore: $e");
    }
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final appProvider = Provider.of<AppProvider>(context);

    if (!_isDataLoaded) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Container(
        color: Colors.white,
        child: widget.categoryModel == null
            ? const Center(child: CircularProgressIndicator())
            : Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      CarouselSlider(
                        items: displayedImages
                            .asMap()
                            .entries
                            .map((entry) {
                              final index = entry.key;
                              final imagePath = entry.value;

                              return InkWell(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => PhotoViewPage(
                                        photos: displayedImages,
                                        index: index,
                                      ),
                                    ),
                                  );
                                },
                                child: CachedNetworkImage(
                                  imageUrl: imagePath,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  progressIndicatorBuilder:
                                      (context, url, progress) => Center(
                                    child: CircularProgressIndicator(
                                        value: progress.progress),
                                  ),
                                  errorWidget: (context, url, error) =>
                                      const Icon(Icons.error),
                                ),
                              );
                            })
                            .toList(),
                        carouselController: carouselSliderController,
                        options: CarouselOptions(
                          scrollPhysics: const BouncingScrollPhysics(),
                          autoPlay: true,
                          aspectRatio: 1,
                          viewportFraction: 1,
                          onPageChanged: (index, reason) {
                            if (mounted) {
                              setState(() {
                                currentIndex = index;
                              });
                            }
                          },
                          initialPage: num?.toInt() ?? 0,
                        ),
                      ),
                      Positioned(
                        bottom: 23,
                        left: 0,
                        right: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: imageList != null
                              ? imageList!.asMap().entries.map((entry) {
                                  return GestureDetector(
                                    onTap: () => carouselSliderController
                                        .animateToPage(entry.key),
                                    child: Container(
                                      width: currentIndex == entry.key ? 17 : 7,
                                      height: 7,
                                      margin: const EdgeInsets.symmetric(horizontal: 3),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        color: currentIndex == entry.key
                                            ? Colors.red
                                            : Colors.teal,
                                      ),
                                    ),
                                  );
                                }).toList()
                              : [],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Container(
                    margin: const EdgeInsets.only(top: 3),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          spreadRadius: 1,
                          blurRadius: 1,
                          offset: const Offset(-2, -2),
                        ),
                      ],
                    ),
                    child: GestureDetector(
                      onTap: () async {
                        String? userNumber =
                            await SharedPreferenceHelper().getNumber();
                        if (userNumber != null) {
                          final savedIndex = int.tryParse(userNumber) ?? 0;
                          if (mounted) {
                            setState(() {
                              currentIndex = savedIndex;
                              carouselSliderController.animateToPage(savedIndex);
                            });
                          }
                        }
                      },
                      child: const Padding(
                        padding: EdgeInsets.only(left: 15, top: 5),
                        child: Text(
                          "House Information",
                          style: TextStyle(
                            decoration: TextDecoration.underline,
                            decorationColor: Colors.green,
                            decorationThickness: 3,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ...displayedImages.asMap().entries.map((entry) {
                            return GestureDetector(
                              onTap: () {
                                if (mounted) {
                                  setState(() {
                                    currentIndex = entry.key;
                                    carouselSliderController
                                        .animateToPage(entry.key);
                                  });
                                }
                                SharedPreferenceHelper()
                                    .saveUserNumber(entry.key.toString());
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: currentIndex == entry.key
                                        ? Colors.blue
                                        : Colors.green,
                                    border: Border.all(color: Colors.white),
                                    borderRadius: BorderRadius.circular(3),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.2),
                                        spreadRadius: 3,
                                        blurRadius: 3,
                                        offset: const Offset(2, 2),
                                      ),
                                    ],
                                  ),
                                  child: CachedNetworkImage(
                                    imageUrl: entry.value,
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.cover,
                                    progressIndicatorBuilder:
                                        (context, url, downloadProgress) =>
                                            Center(
                                      child: CircularProgressIndicator(
                                          value: downloadProgress.progress),
                                    ),
                                    errorWidget: (context, url, error) =>
                                        const Icon(Icons.error),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                          if ((imageList?.length ?? 0) > 3)
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  showAllImages = !showAllImages;
                                  updateDisplayedImages();
                                });
                              },
                              child: Container(
                                height: 46,
                                width: 50,
                                color: Colors.grey.shade700,
                                child: Center(
                                  child: Text(
                                    showAllImages
                                        ? 'Less'
                                        : '+${(imageList!.length - 3).clamp(0, 99)}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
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
