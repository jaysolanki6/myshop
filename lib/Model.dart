import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'app_theme.dart';
import 'update_employee.dart';

class Model extends StatelessWidget {
  final List list;
  final VoidCallback? onRefresh;

  const Model({super.key, required this.list, this.onRefresh});

  Future<void> _deleteEmployee(BuildContext context, String id) async {
    final url = Uri.parse("https://shivaay.us.cc/Project2/user_delete.php");
    try {
      final response = await http.post(url, body: {"id": id});
      if (response.statusCode == 200) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Staff removed successfully"), backgroundColor: Colors.green),
          );
          if (onRefresh != null) onRefresh!();
        }
      }
    } catch (e) {
      debugPrint("Delete error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: list.length,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      physics: const BouncingScrollPhysics(),
      itemBuilder: (context, index) {
        final item = list[index];
        final String id = item['id'].toString();
        final String name = item['name'] ?? "Unknown";
        final String email = item['email'] ?? "No Email";
        final String mobile = item['mobileno'] ?? "No Mobile";

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(10),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // User Avatar
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withAlpha(20),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person, color: AppTheme.primaryColor),
                ),
                const SizedBox(width: 16),
                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        mobile,
                        style: const TextStyle(fontSize: 13, color: AppTheme.subTextColor),
                      ),
                      Text(
                        email,
                        style: const TextStyle(fontSize: 13, color: AppTheme.subTextColor),
                      ),
                    ],
                  ),
                ),
                // Actions
                Column(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, color: AppTheme.primaryColor, size: 22),
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => UpdateEmployee(
                              id: id,
                              name: name,
                              mobileno: mobile,
                              email: email,
                              password: item['password'] ?? "",
                            ),
                          ),
                        );
                        if (result == true && onRefresh != null) onRefresh!();
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: AppTheme.accentColor, size: 22),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text("Remove Staff?"),
                            content: Text("Are you sure you want to remove $name?"),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                  _deleteEmployee(context, id);
                                },
                                child: const Text("Remove", style: TextStyle(color: AppTheme.accentColor)),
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
