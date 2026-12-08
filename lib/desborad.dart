import 'package:flutter/material.dart';
import 'add_employee.dart';
import 'employee_viwe.dart';
import 'add_product.dart';
import 'product_view.dart'; // Product View પેજ ઈમ્પોર્ટ કર્યું

class Desborad extends StatefulWidget {
  const Desborad({super.key});

  @override
  State<Desborad> createState() => _DesboradState();
}

class _DesboradState extends State<Desborad> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Shop Dashboard111"),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(15.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
          children: [
            // 1. Add Employee Card
            _buildMenuCard(
              context,
              title: "Add Employee",
              icon: Icons.person_add,
              color: Colors.blueAccent,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AddEmployee())),
            ),

            // 2. Employee List Card
            _buildMenuCard(
              context,
              title: "Employee List",
              icon: Icons.group,
              color: Colors.greenAccent,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const employee_viwe())),
            ),

            // 3. Add Product Card
            _buildMenuCard(
              context,
              title: "Add Product",
              icon: Icons.add_shopping_cart,
              color: Colors.orangeAccent,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AddData())),
            ),

            // 4. Product List Card (હવે આ કામ કરશે)
            _buildMenuCard(
              context,
              title: "Product List",
              icon: Icons.inventory_2,
              color: Colors.purpleAccent,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ProductView())),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, {required String title, required IconData icon, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(color: color.withOpacity(0.3), blurRadius: 5, offset: const Offset(0, 3)),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: Colors.white),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
