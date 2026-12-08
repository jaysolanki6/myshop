import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'Model.dart';

class employee_viwe extends StatefulWidget {
  const employee_viwe({super.key});

  @override
  State<employee_viwe> createState() => _employee_viweState();
}

class _employee_viweState extends State<employee_viwe> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Employee List")),
      body: FutureBuilder(
        future: getdata(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text("Error: No Internet or Server Problem"));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasData) {
            return Model(list: snapshot.data);
          }
          return const Center(child: Text("No Data Found"));
        },
      ),
    );
  }

  Future<dynamic> getdata() async {
    // ખાતરી કરો કે આ URL સાચું છે અને ડેટા આપે છે
    var url = "https://shivaay.us.cc/Project2/user_view.php";
    var url2 = Uri.parse(url);
    var resp = await http.get(url2);
    if (resp.statusCode == 200) {
      return jsonDecode(resp.body);
    } else {
      throw Exception("Failed to load data");
    }
  }
}
