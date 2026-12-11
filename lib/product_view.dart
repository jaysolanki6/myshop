import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'ProductModel.dart';
import 'add_product.dart';
import 'bill_screen.dart';

class ProductView extends StatefulWidget {
  final bool isManagement;

  const ProductView({super.key, this.isManagement = false});

  @override
  State<ProductView> createState() => _ProductViewState();
}

class _ProductViewState extends State<ProductView> {
  final TextEditingController searchController = TextEditingController();

  List<Map<String, dynamic>> allProducts = [];
  List<Map<String, dynamic>> filteredProducts = [];
  List<Map<String, dynamic>> cartItems = [];

  bool isLoading = true;
  String? errorMessage;

  final String viewUrl =
      "https://shivaay.us.cc/Project2/view.php";

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchProducts() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
      final response = await http.get(Uri.parse(viewUrl));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded is List) {
          final products = decoded
              .map((e) => Map<String, dynamic>.from(e))
              .toList();

          if (!mounted) return;

          setState(() {
            allProducts = products;
            _filterProducts(searchController.text);
            isLoading = false;
          });
        } else {
          throw Exception("Invalid API response");
        }
      } else {
        throw Exception("Server Error: ${response.statusCode}");
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  void _filterProducts(String value) {
    final query = value.toLowerCase().trim();

    setState(() {
      filteredProducts = allProducts.where((product) {
        final name = (product['pname'] ?? '').toString().toLowerCase();
        return name.contains(query);
      }).toList();
    });
  }

  int _stockOf(Map<String, dynamic> product) {
    return int.tryParse(
      (product['quantity'] ?? '0').toString(),
    ) ??
        0;
  }

  double _priceOf(Map<String, dynamic> product) {
    return double.tryParse(
      (product['fprice'] ?? '0').toString(),
    ) ??
        0;
  }

  void _addToCart(Map<String, dynamic> product, int selectedQty) {
    final id = product['id'].toString();
    final stock = _stockOf(product);

    final existingIndex =
    cartItems.indexWhere((item) => item['id'].toString() == id);

    final currentQty =
    existingIndex == -1 ? 0 : cartItems[existingIndex]['qty'] as int;

    if (selectedQty <= 0 || currentQty + selectedQty > stock) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Available stock: $stock"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      if (existingIndex != -1) {
        cartItems[existingIndex]['qty'] += selectedQty;
      } else {
        cartItems.add({
          'id': product['id'],
          'pname': product['pname'],
          'price': _priceOf(product),
          'qty': selectedQty,
          'stock': stock,
          'pimage': product['pimage'] ?? '',
        });
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Product added to cart"),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showProductDetails(Map<String, dynamic> product) {
    int selectedQty = 1;
    final stock = _stockOf(product);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.all(22),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Image.network(
                        (product['pimage'] ?? '').toString(),
                        height: 170,
                        width: double.infinity,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.image_not_supported,
                          size: 80,
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      (product['pname'] ?? '').toString(),
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "₹${_priceOf(product).toStringAsFixed(2)}",
                      style: const TextStyle(
                        fontSize: 20,
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text("Available Stock: $stock"),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          onPressed: selectedQty > 1
                              ? () => setSheetState(() => selectedQty--)
                              : null,
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text(
                          "$selectedQty",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          onPressed: selectedQty < stock
                              ? () => setSheetState(() => selectedQty++)
                              : null,
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: stock <= 0
                            ? null
                            : () {
                          Navigator.pop(sheetContext);
                          _addToCart(product, selectedQty);
                        },
                        icon: const Icon(Icons.add_shopping_cart),
                        label: const Text("Add to Bill"),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openCart() async {
    if (cartItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Your cart is empty")),
      );
      return;
    }

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BillScreen(cartItems: cartItems),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      setState(() => cartItems.clear());
      await _fetchProducts();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isManagement ? "Product Management" : "Store Inventory",
        ),
        actions: [
          if (widget.isManagement)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddData()),
                );

                if (result == true) _fetchProducts();
              },
            )
          else
            Stack(
              alignment: Alignment.topRight,
              children: [
                IconButton(
                  onPressed: _openCart,
                  icon: const Icon(Icons.shopping_cart_outlined),
                ),
                if (cartItems.isNotEmpty)
                  CircleAvatar(
                    radius: 9,
                    backgroundColor: Colors.red,
                    child: Text(
                      "${cartItems.fold<int>(0, (sum, item) => sum + (item['qty'] as int))}",
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              onChanged: _filterProducts,
              decoration: InputDecoration(
                hintText: "Search product...",
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  onPressed: () {
                    searchController.clear();
                    _filterProducts('');
                  },
                  icon: const Icon(Icons.clear),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : errorMessage != null
                ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(errorMessage!),
                  ElevatedButton(
                    onPressed: _fetchProducts,
                    child: const Text("Retry"),
                  ),
                ],
              ),
            )
                : RefreshIndicator(
              onRefresh: _fetchProducts,
              child: filteredProducts.isEmpty
                  ? ListView(
                children: const [
                  SizedBox(height: 100),
                  Center(child: Text("No products found")),
                ],
              )
                  : ProductModel(
                list: filteredProducts,
                isManagement: widget.isManagement,
                onProductTap: _showProductDetails,
                onRefresh: _fetchProducts,
              ),
            ),
          ),
        ],
      ),
    );
  }
}