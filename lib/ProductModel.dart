import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'app_theme.dart';
import 'edit_product.dart';

class ProductModel extends StatelessWidget {
  final List list;
  final bool isManagement;
  final Function(Map<String, dynamic>) onProductTap;
  final VoidCallback? onRefresh;

  const ProductModel({
    super.key,
    required this.list,
    required this.isManagement,
    required this.onProductTap,
    this.onRefresh,
  });

  Future<void> _deleteProduct(BuildContext context, String id) async {
    try {
      final response = await http.post(
        Uri.parse("https://shivaay.us.cc/Project2/delete.php"),
        body: {'id': id},
      );

      if (!context.mounted) return;

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Product removed from inventory"),
            backgroundColor: Colors.green,
          ),
        );
        onRefresh?.call();
      }
    } catch (e) {
      debugPrint("Delete error: $e");
    }
  }

  Future<void> _confirmDelete(BuildContext context, String id, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: AlertDialog(
          backgroundColor: Colors.white.withAlpha(200),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          title: const Text("Delete Product"),
          content: Text("Are you sure you want to delete '$name'?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancel", style: TextStyle(color: AppTheme.subTextColor)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentColor),
              child: const Text("Delete", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );

    if (confirm == true && context.mounted) {
      await _deleteProduct(context, id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final product = Map<String, dynamic>.from(list[index]);
        final id = (product['id'] ?? '').toString();
        final name = (product['pname'] ?? 'Product').toString();
        final image = (product['pimage'] ?? '').toString();
        final salePrice = double.tryParse((product['fprice'] ?? '0').toString()) ?? 0;
        final displayPrice = double.tryParse((product['dprice'] ?? '0').toString()) ?? 0;
        final quantity = int.tryParse((product['quantity'] ?? '0').toString()) ?? 0;

        return Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: LiquidGlassCard(
            blur: 20,
            opacity: 0.5,
            padding: EdgeInsets.zero,
            child: InkWell(
              onTap: () => onProductTap(product),
              borderRadius: BorderRadius.circular(28),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    // Product Image with Glass Frame
                    Hero(
                      tag: 'prod_img_$id',
                      child: Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white.withAlpha(50), width: 1),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withAlpha(20), blurRadius: 10)
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: image.isNotEmpty
                              ? Image.network(
                                  image,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported, color: AppTheme.subTextColor),
                                )
                              : const Icon(Icons.image, color: AppTheme.subTextColor),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textColor),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Text(
                                "₹${salePrice.toStringAsFixed(0)}",
                                style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.w800, fontSize: 17),
                              ),
                              if (displayPrice > salePrice) ...[
                                const SizedBox(width: 8),
                                Text(
                                  "₹${displayPrice.toStringAsFixed(0)}",
                                  style: const TextStyle(
                                    decoration: TextDecoration.lineThrough,
                                    color: AppTheme.subTextColor,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: (quantity > 0 ? Colors.green : Colors.red).withAlpha(30),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              quantity > 0 ? "In Stock: $quantity" : "Out of Stock",
                              style: TextStyle(
                                color: quantity > 0 ? Colors.green[700] : Colors.red[700],
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Actions
                    if (isManagement)
                      Column(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_note_rounded, color: AppTheme.primaryColor),
                            onPressed: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => EditData(
                                    pid: id,
                                    pname: name,
                                    dprice: product['dprice'],
                                    fprice: product['fprice'],
                                    quantity: product['quantity'],
                                    pimage: image,
                                  ),
                                ),
                              );
                              if (result == true) onRefresh?.call();
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_sweep_rounded, color: AppTheme.accentColor),
                            onPressed: () => _confirmDelete(context, id, name),
                          ),
                        ],
                      )
                    else
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withAlpha(30),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.add_shopping_cart_rounded, color: AppTheme.primaryColor, size: 20),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
