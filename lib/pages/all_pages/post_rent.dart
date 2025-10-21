import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:garbhadama1/pages/add_product._page.dart';

class PostRent extends StatefulWidget {
  const PostRent({super.key});

  @override
  State<PostRent> createState() => _PostRentState();
}

class _PostRentState extends State<PostRent> {
  @override
  Widget build(BuildContext context) {
    double height=MediaQuery.of(context).size.height;
        double width=MediaQuery.of(context).size.width;

    return   Container( 
      margin: EdgeInsets.only(bottom: 10,top: 20,),
      padding: EdgeInsets.symmetric(vertical: 10,),
decoration: BoxDecoration(  
borderRadius: BorderRadius.circular(10),
color: Colors.blue.shade900
),
height: 220,
        width:370, 
        child:Column(  
          children: [  
            Row(  
              children: [  
                Container(

                  padding: EdgeInsets.symmetric(horizontal: 16,vertical: 10),
                  child: Column( 
                    crossAxisAlignment: CrossAxisAlignment.start, 
                    children: [  
                      Text("Post Your Room For Rent",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold,fontSize: 18),),
                      SizedBox(height: 10,),
                      Container(
                        width: 190,
                        child: Text("You just need to post your room, we will showcase it.",style: TextStyle(color: Colors.white,fontSize: 18),)),
                                              SizedBox(height: 20,),

                      InkWell(
                        onTap: (){  
Navigator.push(context, MaterialPageRoute(builder: (context)=>AddProductPage()));
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 8,vertical: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                                                      color: Colors.orangeAccent.shade700,

                          ),
                          child: Text("POST FOR FREE",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold),),),
                      ),
                    ],
                  ),
                ),
                Image.asset("assets/house.png",height: 200,width: 120,)
              ],
            ),
          ],
        )
      );
    
  }
}