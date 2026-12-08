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
  TextEditingController pname = TextEditingController();
  TextEditingController dprice = TextEditingController();
  TextEditingController fprice = TextEditingController();
  TextEditingController quantity = TextEditingController();

  File? _image;
  final picker = ImagePicker();

  // ગેલેરીમાંથી ઈમેજ પસંદ કરવા માટે
  Future getImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    setState(() {
      if (pickedFile != null) {
        _image = File(pickedFile.path);
      }
    });
  }

  // સર્વર પર ડેટા અને ઈમેજ મોકલવા માટે
  Future<void> addata() async {
    if (_image == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select an image")),
      );
      return;
    }

    var url = Uri.parse("https://shivaay.us.cc/Project2/upload.php");
    var request = http.MultipartRequest("POST", url);

    // ટેક્સ્ટ ડેટા ઉમેરો
    request.fields['pname'] = pname.text;
    request.fields['dprice'] = dprice.text;
    request.fields['fprice'] = fprice.text;
    request.fields['quantity'] = quantity.text;

    // ઈમેજ ફાઈલ ઉમેરો (સર્વર પર 'pimage' નામથી જશે)
    var pic = await http.MultipartFile.fromPath("pimage", _image!.path);
    request.files.add(pic);

    try {
      var response = await request.send();
      var responseData = await response.stream.toBytes();
      var responseString = String.fromCharCodes(responseData);

      print("Response: $responseString");

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Product Added Successfully")),
        );
        // ફિલ્ડ ક્લિયર કરો
        pname.clear();
        dprice.clear();
        fprice.clear();
        quantity.clear();
        setState(() {
          _image = null;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to upload: ${response.statusCode}")),
        );
      }
    } catch (e) {
      print("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Product")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextFormField(controller: pname, decoration: const InputDecoration(hintText: "Enter Product Name")),
            TextFormField(controller: dprice, decoration: const InputDecoration(hintText: "Enter Discount Price")),
            TextFormField(controller: fprice, decoration: const InputDecoration(hintText: "Enter Final Price")),
            TextFormField(controller: quantity, decoration: const InputDecoration(hintText: "Enter Quantity")),
            const SizedBox(height: 20),
            
            // ઈમેજ ડિસ્પ્લે
            _image == null
                ? const Text("No image selected.")
                : Image.file(_image!, height: 150),
            
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: getImage,
              icon: const Icon(Icons.image),
              label: const Text("Pick Product Image"),
            ),
            
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: addata,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: Colors.blue,
              ),
              child: const Text("Add Product", style: TextStyle(color: Colors.white, fontSize: 18)),
            )
          ],
        ),
      ),
    );
  }
}
