import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'app_theme.dart';

class UpdateEmployee extends StatefulWidget {
  final dynamic id, name, mobileno, email, password;

  const UpdateEmployee({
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
  final _formKey = GlobalKey<FormState>();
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

    var url = "https://shivaay.us.cc/Project2/user_update.php";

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

      if (!mounted) return;

      if (resp.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Employee Updated Successfully"),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Employee Update Failed"),
            backgroundColor: AppTheme.accentColor,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: AppTheme.accentColor,
          behavior: SnackBarBehavior.floating,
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
        title: const Text("Edit Profile"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: name,
                decoration: const InputDecoration(
                  labelText: "Employee Name",
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Please enter name';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: mobile,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: "Mobile Number",
                  prefixIcon: Icon(Icons.phone_iphone_rounded),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Please enter mobile number';
                  if (value.length != 10) return 'Enter a valid 10-digit number';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: "Email",
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Please enter email';
                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                    return 'Enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: password,
                decoration: const InputDecoration(
                  labelText: "Password (Optional)",
                  prefixIcon: Icon(Icons.lock_outline),
                ),
                obscureText: true,
                // Password validation removed as per requirement Section 7
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: isLoading
                    ? null
                    : () {
                        if (_formKey.currentState!.validate()) {
                          updateEmployee();
                        }
                      },
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text("Update Profile"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
