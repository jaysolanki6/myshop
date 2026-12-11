import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class AddData extends StatefulWidget {
  const AddData({super.key});

  @override
  State<AddData> createState() => _AddDataState();
}

class _AddDataState extends State<AddData> {
  final _formKey = GlobalKey<FormState>();

  final pname = TextEditingController();
  final dprice = TextEditingController();
  final fprice = TextEditingController();
  final quantity = TextEditingController();

  File? _image;
  bool isLoading = false;

  @override
  void dispose() {
    pname.dispose();
    dprice.dispose();
    fprice.dispose();
    quantity.dispose();
    super.dispose();
  }

  Future<void> getImage() async {
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (pickedFile != null && mounted) {
      setState(() => _image = File(pickedFile.path));
    }
  }

  String? _validateNumber(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return "Enter $label";
    }

    final number = double.tryParse(value.trim());

    if (number == null || number < 0) {
      return "Enter valid $label";
    }

    return null;
  }

  Future<void> addata() async {
    if (!_formKey.currentState!.validate()) return;

    if (_image == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select product image")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final request = http.MultipartRequest(
        "POST",
        Uri.parse("https://shivaay.us.cc/Project2/upload.php"),
      );

      request.fields['pname'] = pname.text.trim();
      request.fields['dprice'] = dprice.text.trim();
      request.fields['fprice'] = fprice.text.trim();
      request.fields['quantity'] = quantity.text.trim();

      request.files.add(
        await http.MultipartFile.fromPath(
          'pimage',
          _image!.path,
        ),
      );

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (!mounted) return;

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Product added successfully"),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Upload failed: ${response.statusCode} $responseBody"),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Product")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: getImage,
                child: Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: _image == null
                      ? const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_a_photo_outlined, size: 45),
                      SizedBox(height: 8),
                      Text("Select Product Image"),
                    ],
                  )
                      : ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Image.file(
                      _image!,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              TextFormField(
                controller: pname,
                decoration: const InputDecoration(
                  labelText: "Product Name",
                  prefixIcon: Icon(Icons.shopping_bag_outlined),
                ),
                validator: (value) =>
                value == null || value.trim().isEmpty
                    ? "Enter product name"
                    : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: dprice,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: "Display Price",
                  prefixIcon: Icon(Icons.label_outline),
                ),
                validator: (value) => _validateNumber(value, "display price"),
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: fprice,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: "Sale Price",
                  prefixIcon: Icon(Icons.currency_rupee),
                ),
                validator: (value) => _validateNumber(value, "sale price"),
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: quantity,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Quantity",
                  prefixIcon: Icon(Icons.inventory_2_outlined),
                ),
                validator: (value) {
                  if (value == null ||
                      int.tryParse(value.trim()) == null ||
                      int.parse(value.trim()) < 0) {
                    return "Enter valid quantity";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : addata,
                  child: isLoading
                      ? const CircularProgressIndicator()
                      : const Text("Save Product"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}