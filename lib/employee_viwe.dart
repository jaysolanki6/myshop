import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'Model.dart';
import 'app_theme.dart';
import 'add_employee.dart';

class employee_viwe extends StatefulWidget {
  const employee_viwe({super.key});

  @override
  State<employee_viwe> createState() => _employee_viweState();
}

class _employee_viweState extends State<employee_viwe> {
  // લિસ્ટ રિફ્રેશ કરવા માટેનું ફંક્શન
  void _refreshList() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text("Staff Directory"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _refreshList,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _refreshList();
        },
        child: FutureBuilder(
          future: getdata(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.7,
                    child: const Center(
                      child: Text("Connection error. Pull to refresh."),
                    ),
                  ),
                ],
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasData && snapshot.data is List && (snapshot.data as List).isNotEmpty) {
              return AnimationLimiter(
                child: Model(
                  key: UniqueKey(),
                  list: snapshot.data,
                  onRefresh: _refreshList,
                ),
              );
            }

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.7,
                  child: const Center(child: Text("No employees found")),
                ),
              ],
            );
          },
        ),
      ),
      // નવો સ્ટાફ એડ કરવા માટેનું બટન
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddEmployee()),
          );
          // જો એડ થઈને પાછા આવે તો લિસ્ટ રિફ્રેશ કરો
          _refreshList();
        },
        backgroundColor: AppTheme.primaryColor,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          "Add Staff",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Future<dynamic> getdata() async {
    try {
      var url = "https://shivaay.us.cc/Project2/user_view.php";
      var resp = await http.get(Uri.parse(url));
      if (resp.statusCode == 200) {
        return jsonDecode(resp.body);
      } else {
        return [];
      }
    } catch (e) {
      debugPrint("Fetch error: $e");
      throw Exception("Failed to load data");
    }
  }
}
