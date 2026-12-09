
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'update_employee.dart';

class Model extends StatefulWidget {
  final List list;

  const Model({super.key, required this.list});

  @override
  State<Model> createState() => _ModelState();
}

class _ModelState extends State<Model> {
  late List employeeList;

  @override
  void initState() {
    super.initState();
    employeeList = List.from(widget.list);
  }

  Future<void> getdata() async {
    var url = "https://shivaay.us.cc/Project2/user_view.php";

    try {
      var resp = await http.get(Uri.parse(url));

      if (resp.statusCode == 200) {
        setState(() {
          employeeList = jsonDecode(resp.body);
        });
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> deleteEmployee(id) async {
    var url = "https://shivaay.us.cc/Project2/user_delete.php";

    try {
      var resp = await http.post(
        Uri.parse(url),
        body: {
          "id": id.toString(),
        },
      );

      print("Delete Response: ${resp.body}");

      if (resp.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Employee Deleted Successfully"),
            backgroundColor: Colors.green,
          ),
        );

        getdata();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Delete Failed"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: employeeList.length,
      itemBuilder: (context, index) {
        var item = employeeList[index];

        return Card(
          margin: const EdgeInsets.all(10),
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Employee ID: ${item['id']}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Text("Name: ${item['name']}"),

                Text("Mobile: ${item['mobileno']}"),

                Text("Email: ${item['email']}"),

                Text("Password: ${item['password']}"),

                const SizedBox(height: 15),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ElevatedButton.icon(
                      icon: const Icon(Icons.edit),
                      label: const Text("Edit"),
                      onPressed: () async {
                        var result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => UpdateEmployee(
                              id: item['id'],
                              name: item['name'],
                              mobileno: item['mobileno'],
                              email: item['email'],
                              password: item['password'],
                            ),
                          ),
                        );

                        if (result == true) {
                          getdata();
                        }
                      },
                    ),

                    const SizedBox(width: 10),

                    ElevatedButton.icon(
                      icon: const Icon(Icons.delete),
                      label: const Text("Delete"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text("Delete Employee"),
                            content: const Text(
                              "Are you sure you want to delete this employee?",
                            ),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                                child: const Text("Cancel"),
                              ),

                              ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                  deleteEmployee(item['id']);
                                },
                                child: const Text("Delete"),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
