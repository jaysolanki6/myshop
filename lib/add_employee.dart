import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AddEmployee extends StatefulWidget {
  const AddEmployee({super.key});

  @override
  State<AddEmployee> createState() => _AddEmployeeState();
}

class _AddEmployeeState extends State<AddEmployee> {
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController mobileController = TextEditingController();

  // સર્વર પર ડેટા મોકલવા માટેનું ફંક્શન
  Future<void> signupdata(String n, String e, String p, String m) async {
    try {
      var url = Uri.parse("https://shivaay.us.cc/Project2/user_add.php");
      
      var response = await http.post(url, body: {
        "name": n,
        "email": e,
        "password": p,
        "mobileno": m,
      });

      if (response.statusCode == 200) {
        var data = response.body;
        print("Response: $data");
        
        // જો સફળ થાય તો મેસેજ બતાવો
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Employee Added Successfully!")),
        );
        
        // ટેક્સ્ટ ફિલ્ડ ખાલી કરો
        nameController.clear();
        emailController.clear();
        passwordController.clear();
        mobileController.clear();
      } else {
        print("Server Error: ${response.statusCode}");
      }
    } catch (error) {
      print("Error: $error");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $error")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Employee")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextFormField(
              controller: nameController,
              decoration: const InputDecoration(hintText: "Enter Name", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: emailController,
              decoration: const InputDecoration(hintText: "Enter Email", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: passwordController,
              decoration: const InputDecoration(hintText: "Enter Password", border: OutlineInputBorder()),
              obscureText: true,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: mobileController,
              decoration: const InputDecoration(hintText: "Enter Mobile Number", border: OutlineInputBorder()),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                String n = nameController.text.toString();
                String e = emailController.text.toString();
                String p = passwordController.text.toString();
                String m = mobileController.text.toString();

                if (n.isNotEmpty && e.isNotEmpty && p.isNotEmpty && m.isNotEmpty) {
                  signupdata(n, e, p, m);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Please fill all fields")),
                  );
                }
              },
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              child: const Text("Add Employee"),
            ),
          ],
        ),
      ),
    );
  }
}
