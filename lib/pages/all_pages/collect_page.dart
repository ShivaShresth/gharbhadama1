// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';
import 'package:garbhadama1/pages/all_pages/most_visited.dart';
import 'package:garbhadama1/pages/all_pages/post_rent.dart';
import 'package:garbhadama1/pages/all_pages/recents.dart';
import 'package:garbhadama1/screen/home/widget/recommended_house.dart';




class Collect_Page extends StatefulWidget {
  bool toprent;
  Collect_Page({
    Key? key,
    required this.toprent,
  }) : super(key: key);

  @override
  State<Collect_Page> createState() => _Collect_PageState();
}

class _Collect_PageState extends State<Collect_Page> {
    final ScrollController _scrollController = ScrollController();
  @override
  Widget build(BuildContext context) {
    return Container(
      //height: MediaQuery.of(context).size.height,

      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        controller: _scrollController,
       // physics: NeverScrollableScrollPhysics(),
        child: Column(
          
          children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Align(
                    alignment: Alignment.topLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 10,top: 16,bottom: 10),
                      child: Text("Top Room Rent",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 18), ),
                    )),
                      Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(left: 10,top: 16,bottom: 10,right: 10),
                  child: Text("View All",style: TextStyle(fontSize: 16), ),
                )),
                ],
              ),
                
            RecommendedHouse(toprent:widget.toprent ,),


//Recents
            SizedBox(height: 10,),


            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Align(
                    alignment: Alignment.topLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 14,top: 14,bottom: 10),
                      child: Text("Recent",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 18),),
                    )),

                     Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(left: 10,top: 16,bottom: 10,right: 10),
                  child: Text("View All",style: TextStyle(fontSize: 16), ),
                )),
              ],
            ),
                Recents(recents: widget.toprent,),
          //  Best_Offer(),
            PostRent(),
             SizedBox(height:10),
            //Most Visited
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Align(
                    alignment: Alignment.topLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 14,top: 0,bottom: 0),
                      child: Text("Most Visited",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 18),),
                    )),
                     Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(left: 10,top: 0,bottom: 0,right: 10),
                  child: Text("View All",style: TextStyle(fontSize: 16), ),
                )),
              ],
            ),
                         SizedBox(height:4),


            MostVisited(mostvisited: widget.toprent,)

            // Offer(),
          ],
        ),
      ),
    );
  }
}
