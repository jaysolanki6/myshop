import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'ProductModel.dart';

class ProductView extends StatefulWidget {
  const ProductView({super.key});

  @override
  State<ProductView> createState() => _ProductViewState();
}

class _ProductViewState extends State<ProductView> {
  
  // પ્રોડક્ટ્સ મેળવવા માટેનું ફંક્શન
  Future<dynamic> getProducts() async {
    try {
      // અહીં તમારી પ્રોડક્ટ વ્યુ વાળી API લિંક મૂકવી
      var url = Uri.parse("https://shivaay.us.cc/Project2/view.php");
      var response = await http.get(url);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return [];
      }
    } catch (e) {
      throw Exception("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Product List"),
        backgroundColor: Colors.orangeAccent,
      ),
      body: FutureBuilder(
        future: getProducts(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text("સર્વર કનેક્શનમાં ભૂલ છે"));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasData && snapshot.data.length > 0) {
            // ProductModel માં ડેટા મોકલીએ છીએ
            return ProductModel(list: snapshot.data);
          }

          return const Center(child: Text("કોઈ પ્રોડક્ટ મળી નથી"));
        },
      ),
    );
  }
}
