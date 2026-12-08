import 'package:flutter/material.dart';

class ProductModel extends StatelessWidget {
  final List list;

  ProductModel({required this.list});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (context, index) {
        
        // ઈમેજનું URL - જો તમારી ઈમેજ Project2 ના ફોલ્ડરમાં જ હોય તો 'images/' કાઢી નાખવું
        String imageUrl = "https://shivaay.us.cc/Project2/images/${list[index]["pimage"]}";
        
        // Debugging માટે: આ લિંક પર ક્લિક કરીને ચેક કરો કે ઈમેજ ખુલે છે કે નહીં
        print("Image URL for ${list[index]["pname"]}: $imageUrl");

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          elevation: 2,
          child: ListTile(
            leading: SizedBox(
              width: 60,
              height: 60,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  // જો ઈમેજ લોડ થાય ત્યારે પ્રોગ્રેસ બાર બતાવવો હોય
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return const Center(child: CircularProgressIndicator(strokeWidth: 2));
                  },
                  // જો ઈમેજ ન મળે તો આ આઈકોન દેખાશે
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[200],
                      child: const Icon(Icons.broken_image, color: Colors.grey),
                    );
                  },
                ),
              ),
            ),
            title: Text(
              list[index]["pname"] ?? "No Name",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text("Price: ₹${list[index]["fprice"]}"),
            trailing: const Icon(Icons.arrow_forward_ios, size: 14),
          ),
        );
      },
    );
  }
}
