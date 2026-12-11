import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class EditData extends StatefulWidget {
  final dynamic pid;
  final dynamic pname;
  final dynamic dprice;
  final dynamic fprice;
  final dynamic quantity;
  final dynamic pimage;

  const EditData({
    super.key,
    required this.pid,
    required this.pname,
    required this.dprice,
    required this.fprice,
    required this.quantity,
    this.pimage,
  });

  @override
  State<EditData> createState() => _EditDataState();
}

class _EditDataState extends State<EditData> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController name;
  late final TextEditingController displayPrice;
  late final TextEditingController salePrice;
  late final TextEditingController qty;

  File? selectedImage;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    name = TextEditingController(text: widget.pname.toString());
    displayPrice =
        TextEditingController(text: widget.dprice.toString());
    salePrice =
        TextEditingController(text: widget.fprice.toString());
    qty = TextEditingController(text: widget.quantity.toString());
  }

  @override
  void dispose() {
    name.dispose();
    displayPrice.dispose();
    salePrice.dispose();
    qty.dispose();
    super.dispose();
  }

  Future<void> getImage() async {
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (pickedFile != null && mounted) {
      setState(() {
        selectedImage = File(pickedFile.path);
      });
    }
  }

  String? _validatePrice(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Required";
    }

    final number = double.tryParse(value.trim());

    if (number == null || number < 0) {
      return "Enter valid price";
    }

    return null;
  }

  Future<void> editdata() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      final request = http.MultipartRequest(
        "POST",
        Uri.parse("https://shivaay.us.cc/Project2/update.php"),
      );

      request.fields['id'] = widget.pid.toString();
      request.fields['pname'] = name.text.trim();
      request.fields['dprice'] = displayPrice.text.trim();
      request.fields['fprice'] = salePrice.text.trim();
      request.fields['quantity'] = qty.text.trim();

      // નવી image ન હોય તો જૂની image path મોકલાશે.
      request.fields['pimage'] = (widget.pimage ?? '').toString();

      if (selectedImage != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'pimage',
            selectedImage!.path,
          ),
        );
      }

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (!mounted) return;

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Product updated successfully"),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Update failed: ${response.statusCode} $responseBody",
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Network Error: $e")),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final oldImage = (widget.pimage ?? '').toString();

    return Scaffold(
      appBar: AppBar(title: const Text("Edit Product")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: selectedImage != null
                      ? Image.file(
                    selectedImage!,
                    fit: BoxFit.contain,
                  )
                      : oldImage.isNotEmpty
                      ? Image.network(
                    oldImage,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) =>
                    const Icon(Icons.image_not_supported, size: 60),
                  )
                      : const Icon(Icons.image, size: 60),
                ),
              ),
              TextButton.icon(
                onPressed: getImage,
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text("Change Photo"),
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: name,
                decoration: const InputDecoration(
                  labelText: "Product Name",
                ),
                validator: (value) =>
                value == null || value.trim().isEmpty
                    ? "Enter product name"
                    : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: displayPrice,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: "Display Price",
                ),
                validator: _validatePrice,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: salePrice,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: "Sale Price",
                ),
                validator: _validatePrice,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: qty,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Quantity",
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
                  onPressed: isLoading ? null : editdata,
                  child: isLoading
                      ? const CircularProgressIndicator()
                      : const Text("Update Product"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}