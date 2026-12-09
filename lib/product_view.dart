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
        actions: [
          // મેન્યુઅલ રિફ્રેશ બટન (ઓપ્શનલ)
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {});
            },
          )
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // લિસ્ટ રિફ્રેશ કરવા માટે સ્ટેટ અપડેટ કરો
          setState(() {});
        },
        child: FutureBuilder(
          future: getProducts(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.4,
                    child: const Center(child: Text("સર્વર કનેક્શનમાં ભૂલ છે. ફરી ટ્રાય કરો.")),
                  ),
                ],
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasData && snapshot.data is List && snapshot.data.isNotEmpty) {
              // ProductModel માં ડેટા મોકલીએ છીએ (જેમાં ક્વોન્ટિટી દેખાશે)
              return ProductModel(list: snapshot.data);
            }

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.4,
                  child: const Center(child: Text("કોઈ પ્રોડક્ટ મળી નથી")),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
