import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart'; // Import SharedPreferences
import 'desborad.dart';

class Signin extends StatefulWidget {
  const Signin({super.key});

  @override
  State<Signin> createState() => _SignupState();
}

class _SignupState extends State<Signin> {
  TextEditingController email = TextEditingController();
  TextEditingController pass = TextEditingController();
  var e, p;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Signin"),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextFormField(
                  controller: email,
                  decoration: InputDecoration(hintText: "Enter Email")),
              TextFormField(
                  controller: pass,
                  decoration: InputDecoration(hintText: "Enter Pass"),
                  obscureText: true),
              const SizedBox(height: 20),
              ElevatedButton(
                  onPressed: () {
                    e = email.text.toString();
                    p = pass.text.toString();
                    signindata(e, p);
                  },
                  child: Text("Signin")),
            ],
          ),
        ),
      ),
    );
  }

  void signindata(e, p) async {
    var url = "https://shivaay.us.cc/Project2/admin_login.php";
    var url2 = Uri.parse(url);
    try {
      var resp = await http.post(url2, body: {
        "email": e,
        "password": p,
      });

      var data = json.decode(resp.body);
      if (data == 0) {
        print("Login Fail");
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Login Fail: Invalid credentials")));
      } else {
        print("Login Success");
        
        // --- SHARED PREFERENCES START ---
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true);
        await prefs.setString('userEmail', e);
        // --- SHARED PREFERENCES END ---

        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (context) => Desborad()));
      }
    } catch (err) {
      print("Error: $err");
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Error connecting to server")));
    }
  }
}
