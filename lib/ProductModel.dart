import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'edit_product.dart';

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

        final String pid = (product["id"] ?? "").toString();
        final String productName = (product["pname"] ?? "No Name").toString();
        final String dprice = (product["dprice"] ?? "0").toString();
        final String fprice = (product["fprice"] ?? "0").toString();
        final String quantity = (product["quantity"] ?? "0").toString();
        final String imageUrl = (product["pimage"] ?? "").toString().trim();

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

            // Product Price and Quantity
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Price: ₹$fprice",
                    style: const TextStyle(
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    "Quantity: $quantity",
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.blueGrey,
                    ),
                  ),
                ],
              ),
            ),

            // Trailing Icons (Edit & Delete)
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () {
                    // Edit_product પેજ પર રીડાયરેક્ટ કરો
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditData(
                          pid: pid,
                          pname: productName,
                          dprice: dprice,
                          fprice: fprice,
                          quantity: quantity,
                        ),
                      ),
                    ).then((value) {
                      // refresh handled in ProductView if needed, but passing result back
                    });
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    // Delete માટે કન્ફર્મેશન ડાયલોગ
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text("Delete Product"),
                        content: const Text("Are you sure you want to delete this product?"),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text("Cancel"),
                          ),
                          TextButton(
                            onPressed: () async {
                              Navigator.pop(context);
                              // Delete API call logic
                              var url = "https://shivaay.us.cc/Project2/delete.php";
                              await http.post(Uri.parse(url), body: {"id": pid});
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Product deleted")),
                              );
                              // Ideally we should trigger a refresh here.
                            },
                            child: const Text("Delete", style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
