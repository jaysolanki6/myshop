
import 'package:flutter/material.dart';

class ProductModel extends StatelessWidget {
  final List list;

  const ProductModel({
    super.key,
    required this.list,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: list.length,
      padding: const EdgeInsets.symmetric(vertical: 5),
      itemBuilder: (context, index) {
        // API માંથી product details મેળવો
        final product = list[index];

        final String productName =
        (product["pname"] ?? "No Name").toString();

        final String price =
        (product["fprice"] ?? "0").toString();

        // API માંથી આવતો complete image URL
        final String imageUrl =
        (product["pimage"] ?? "").toString().trim();

        debugPrint("Product: $productName");
        debugPrint("Image URL: $imageUrl");

        return Card(
          margin: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 5,
          ),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(8),

            // Product Image
            leading: SizedBox(
              width: 65,
              height: 65,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: imageUrl.isNotEmpty
                    ? Image.network(
                  imageUrl,
                  width: 65,
                  height: 65,
                  fit: BoxFit.cover,

                  // Loading indicator
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) {
                      return child;
                    }

                    return const Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    );
                  },

                  // Image error handling
                  errorBuilder: (context, error, stackTrace) {
                    debugPrint(
                      "Image loading error for $productName: $error",
                    );

                    return Container(
                      color: Colors.grey.shade200,
                      child: const Icon(
                        Icons.broken_image,
                        color: Colors.grey,
                        size: 30,
                      ),
                    );
                  },
                )
                    : Container(
                  color: Colors.grey.shade200,
                  child: const Icon(
                    Icons.image_not_supported,
                    color: Colors.grey,
                    size: 30,
                  ),
                ),
              ),
            ),

            // Product Name
            title: Text(
              productName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),

            // Product Price
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(
                "Price: ₹$price",
                style: const TextStyle(
                  fontSize: 14,
                ),
              ),
            ),

            // Trailing Icon
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 14,
            ),
          ),
        );
      },
    );
  }
}
