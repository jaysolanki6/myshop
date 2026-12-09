
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class UpdateEmployee extends StatefulWidget {
  var id, name, mobileno, email, password;

  UpdateEmployee({
    super.key,
    required this.id,
    required this.name,
    required this.mobileno,
    required this.email,
    required this.password,
  });

  @override
  State<UpdateEmployee> createState() => _UpdateEmployeeState();
}

class _UpdateEmployeeState extends State<UpdateEmployee> {
  TextEditingController name = TextEditingController();
  TextEditingController mobile = TextEditingController();
  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();

  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    name.text = widget.name?.toString() ?? "";
    mobile.text = widget.mobileno?.toString() ?? "";
    email.text = widget.email?.toString() ?? "";
    password.text = widget.password?.toString() ?? "";
  }

  @override
  void dispose() {
    name.dispose();
    mobile.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> updateEmployee() async {
    setState(() {
      isLoading = true;
    });

    var url ="https://shivaay.us.cc/Project2/user_update.php";

    try {
      var resp = await http.post(
        Uri.parse(url),
        body: {
          "id": widget.id.toString(),
          "name": name.text,
          "mobileno": mobile.text,
          "email": email.text,
          "password": password.text,
        },
      );

      print("Update Response: ${resp.body}");

      if (!mounted) return;

      if (resp.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Employee Updated Successfully"),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Employee Update Failed"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Update Employee"),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [
            TextFormField(
              controller: name,
              decoration: const InputDecoration(
                labelText: "Employee Name",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextFormField(
              controller: mobile,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: "Mobile Number",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextFormField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: "Email",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextFormField(
              controller: password,
              decoration: const InputDecoration(
                labelText: "Password",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 50,

              child: ElevatedButton(
                onPressed: isLoading ? null : updateEmployee,

                child: isLoading
                    ? const CircularProgressIndicator()
                    : const Text("Update Employee"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
