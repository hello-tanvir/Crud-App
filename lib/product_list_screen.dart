import 'dart:convert';

import 'package:crudapp/add_product_screen.dart';
import 'package:crudapp/update_product_screen.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';

import 'Product.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  bool _getProductListInProgress = false;
  List<Product> productList = [];
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _getProductList();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        title: const  Text('Product List'),
      ),
      body: RefreshIndicator(
        onRefresh: _getProductList,
        child: Visibility(
          visible: _getProductListInProgress == false,
          replacement: const Center(
            child: CircularProgressIndicator(),
          ),
          child: ListView.builder(
            itemCount: productList.length,
              itemBuilder: (context,index){
            return _buildProductItem(productList[index]);
          }),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        onPressed: (){
          Navigator.push(context, MaterialPageRoute(builder: (context){
            return AddProductScreen();
          }));
        },child: const Icon(Icons.add),),
    );
  }

  Future<void> _getProductList () async{
    _getProductListInProgress == true;
    setState(() {});
    productList.clear();

    const String productListUrl = 'https://crud.teamrabbil.com/api/v1/ReadProduct';
     Uri uri = Uri.parse(productListUrl);
     Response response = await get(uri);

     print(response.body);
     print(response.statusCode);
     print(response.headers);

     if(response.statusCode == 200){
  // data decode
       final decodeData = jsonDecode(response.body);
   // get the list
     final jsonProductList = decodeData['data'];
  // loop over the list

     for(Map<String,dynamic> p in jsonProductList){
        Product product = Product(
            id: p['id'] ?? '',
            productName: p['ProductName'] ?? '',
            productCode: p['ProductCode'] ?? '',
            image: p['Img'] ?? '',
            unitPrice: p['UnitPrice'] ?? '',
            quantity: p['Qty'] ?? '',
            totalPrice: p['TotalPrice'] ?? '',
        );
        productList.add(product);
     }
     }else{
       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error')));
     }
     _getProductListInProgress == false;
     setState(() {

     });
  }

  Widget _buildProductItem(Product product) {
    return ListTile(
       // leading: Image.network(product.image);
        title: Text(product.productName),
        subtitle:Wrap(
          spacing: 16,
          children: [
            Text('Unit Price: ${product.unitPrice}'),
            Text('Quantity : ${product.quantity}'),
            Text('Total price : ${product.totalPrice}'),
          ],

        ),
        trailing:Wrap(
          children: [
            IconButton(onPressed: (){
              Navigator.push(context, MaterialPageRoute(builder: (context){
                return UpdateProductScreen(product: product,);
              }));
            }, icon: Icon(Icons.edit)),
            IconButton(onPressed: (){
              return _showDeleteConfirmationDialog();
            }, icon: Icon(Icons.delete)),
          ],
        )

      );
  }

  void _showDeleteConfirmationDialog(){
    showDialog(context: context, builder: (context){
      return AlertDialog(
        backgroundColor: Colors.orange,
        title: Text('Delete',style: TextStyle(color: Colors.white),),
        content: Text('Are you sure??',style: TextStyle(color: Colors.white),),
        actions: [
          TextButton(
              onPressed: (){
                Navigator.pop(context);
              },
              child: Text('Yes',style: TextStyle(color: Colors.white),)),
          TextButton(
              onPressed: (){
                Navigator.pop(context);
              },
              child: Text('No',style: TextStyle(color: Colors.white),)),
        ],
      );
    });
  }
}


