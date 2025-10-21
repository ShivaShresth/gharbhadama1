import 'package:flutter/material.dart';

import 'package:garbhadama1/model/category_model.dart';
import 'package:garbhadama1/model/product_model.dart';
import 'package:garbhadama1/pages/all_pages/filter.dart';
import 'package:garbhadama1/screen/home/widget/searchpage.dart';
import 'package:provider/provider.dart';


class SearchInput extends StatefulWidget {
  const SearchInput({Key? key}) : super(key: key);

  @override
  State<SearchInput> createState() => _SearchInputState();
}

class _SearchInputState extends State<SearchInput> {
  List<CategoryModel> categoriesList = [];
  List<ProductModel> productModelList = [];
  List<ProductModel> searchList = []; // Corrected to ProductModel
  bool isLoading = false;
  String name="water";
  String val="";



  // @override
  // void initState() {
  //   searchController.clear();
  //   super.initState();
  //   // Optionally, initialize the controller with any previous value
  // }

  //   @override
  // void dispose() {
  //       searchController.clear();

  //   searchController.dispose(); // Dispose of the controller
  //   super.dispose();
  // }

  // @override
  // void initState() {
  //   super.initState();
  //   AppProvider appProvider = Provider.of<AppProvider>(context, listen: false);
  //   appProvider.getUserInfoFirebase();
  //   getCategoryList();
  // }

  // void getCategoryList() async {
  //   setState(() {
  //     isLoading = true;
  //   });

  //   categoriesList = await FirebaseFirestoreHelper.instance.getNears(name);
  //   productModelList = await FirebaseFirestoreHelper.instance.getBestProducts();
  //   productModelList.shuffle();

  //   setState(() {
  //     isLoading = false;
  //   });
  // }

   TextEditingController searchController = TextEditingController();

  // void searchProducts(String value) {
  //   setState(() {
  //     searchList = productModelList
  //         .where((element) => element.name.toLowerCase().contains(value.toLowerCase()))
  //         .toList();
  //   });
  // }

  @override
  Widget build(BuildContext context) {
    double height=MediaQuery.of(context).size.height;
    double width=MediaQuery.of(context).size.width;
    return Container(

      padding: EdgeInsets.only(left:8, right: 0, bottom: 2),
      child: Row(
        
        children: [
          Container(
            decoration: BoxDecoration(  

              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.all(Radius.circular(10))
            ),
            width: width*0.8,
            child: TextField(
              controller: searchController,
              onChanged: (String value) {
               // searchProducts(value);
                val=value.trim();
              },
              onSubmitted: (String value) {
                // Navigate when the user presses the "search" button on the keyboard
                if (val.isNotEmpty) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => Search_Page(val: val),
                    ),
                  );
                }
              },
              decoration: InputDecoration(
                
                fillColor: Colors.white,
                filled: true,
                border: OutlineInputBorder(
                  borderSide: BorderSide.none,
                  borderRadius: BorderRadius.circular(8),
                ),
                hintText: "Search here...",
                prefixIcon: Container(
                  padding: EdgeInsets.all(10),
                  child: InkWell(
                    onTap: (){  
                      Navigator.push(context, MaterialPageRoute(builder: (context)=>Search_Page(val: val,)));
                    },
                    child: Icon(Icons.search, color: Colors.black45)),
                ),
                contentPadding: EdgeInsets.only(left: 20),
              ),
            ),
          ),
          SizedBox(width: width*0.033,),
          InkWell(
            onTap: (){  
Navigator.push(context,MaterialPageRoute(builder: (context)=>Filter_Page()));
            },
            child: Container(
              padding: EdgeInsets.all(4),
              
              decoration: BoxDecoration(  
                color: Colors.blue.shade900,
                border: Border.all(color: Colors.white,width: 2),
                borderRadius: BorderRadius.all(Radius.circular(6))
              ),
              child: Icon(Icons.filter_list,size: 35,color: Colors.white,)))
        
          ]
        
      ),
    );
  }
}
