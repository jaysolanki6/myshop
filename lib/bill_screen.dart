import 'package:flutter/material.dart';
import 'pdf_service.dart';

class BillScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;

  const BillScreen({
    super.key,
    required this.cartItems,
  });

  @override
  State<BillScreen> createState() => _BillScreenState();
}

class _BillScreenState extends State<BillScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController customerName = TextEditingController();
  final TextEditingController customerMobile = TextEditingController();

  double get subtotal {
    return widget.cartItems.fold(0.0, (sum, item) {
      final price =
          double.tryParse(item['price'].toString()) ?? 0;
      final qty = int.tryParse(item['qty'].toString()) ?? 0;

      return sum + (price * qty);
    });
  }

  @override
  void dispose() {
    customerName.dispose();
    customerMobile.dispose();
    super.dispose();
  }

  void _removeItem(int index) {
    setState(() {
      widget.cartItems.removeAt(index);
    });

    if (widget.cartItems.isEmpty && mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _generateBill() async {
    if (!_formKey.currentState!.validate()) return;

    if (widget.cartItems.isEmpty) return;

    await PdfService.generateAndShowBill(
      context: context,
      customerName: customerName.text.trim(),
      customerMobile: customerMobile.text.trim(),
      items: widget.cartItems,
      total: subtotal,
    );

    if (mounted) {
      // Cart clear થાય છે, પરંતુ stock API હજી જોડેલી નથી.
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Generate Invoice"),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Customer Details",
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: customerName,
                          decoration: const InputDecoration(
                            labelText: "Customer Name",
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? "Enter customer name"
                              : null,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: customerMobile,
                          keyboardType: TextInputType.phone,
                          maxLength: 10,
                          decoration: const InputDecoration(
                            labelText: "Mobile Number",
                            prefixIcon: Icon(Icons.phone),
                          ),
                          validator: (value) {
                            if (value == null ||
                                !RegExp(r'^[0-9]{10}$')
                                    .hasMatch(value.trim())) {
                              return "Enter valid 10 digit mobile number";
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    "Selected Products",
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: widget.cartItems.length,
                    itemBuilder: (context, index) {
                      final item = widget.cartItems[index];

                      final price =
                          double.tryParse(item['price'].toString()) ?? 0;
                      final qty =
                          int.tryParse(item['qty'].toString()) ?? 0;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          title: Text(
                            item['pname'].toString(),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            "₹${price.toStringAsFixed(2)} × $qty",
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "₹${(price * qty).toStringAsFixed(2)}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              IconButton(
                                onPressed: () => _removeItem(index),
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 15,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Total Amount",
                        style: TextStyle(fontSize: 17),
                      ),
                      Text(
                        "₹${subtotal.toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _generateBill,
                      icon: const Icon(Icons.picture_as_pdf),
                      label: const Text("Generate PDF Bill"),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}