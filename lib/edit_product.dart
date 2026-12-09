
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class EditData extends StatefulWidget {
  var pid, pname, dprice, fprice, quantity;

  EditData({
    required this.pid,
    required this.pname,
    required this.dprice,
    required this.fprice,
    required this.quantity,
  });

  @override
  State<EditData> createState() => _EditDataState();
}

class _EditDataState extends State<EditData> {
  TextEditingController name = TextEditingController();
  TextEditingController discount = TextEditingController();
  TextEditingController finalprice = TextEditingController();
  TextEditingController qty = TextEditingController();

  var pn, dp, fp, q;

  @override
  void initState() {
    super.initState();

    pn = widget.pname;
    dp = widget.dprice;
    fp = widget.fprice;
    q = widget.quantity;

    name.text = pn?.toString() ?? "";
    discount.text = dp?.toString() ?? "";
    finalprice.text = fp?.toString() ?? "";
    qty.text = q?.toString() ?? "";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Edit Product"),
      ),
      body: Center(
        child: Column(
          children: [
            TextFormField(
              controller: name,
              decoration: InputDecoration(
                hintText: "Enter Product Name",
              ),
            ),
            TextFormField(
              controller: discount,
              decoration: InputDecoration(
                hintText: "Enter Display Price",
              ),
            ),
            TextFormField(
              controller: finalprice,
              decoration: InputDecoration(
                hintText: "Enter Final Price",
              ),
            ),
            TextFormField(
              controller: qty,
              decoration: InputDecoration(
                hintText: "Enter Quantity",
              ),
            ),
            ElevatedButton(
              onPressed: () {
                pn = name.text.toString();
                dp = discount.text.toString();
                fp = finalprice.text.toString();
                q = qty.text.toString();

                editdata(pn, dp, fp, q);
              },
              child: Text("Edit"),
            )
          ],
        ),
      ),
    );
  }

  editdata(pn, dp, fp, q) async {
    var url = "https://shivaay.us.cc/Project2/update.php";

    try {
      var resp = await http.post(
        Uri.parse(url),
        body: {
          "id": widget.pid.toString(),
          "pname": pn.toString(),
          "dprice": dp.toString(),
          "fprice": fp.toString(),
          "quantity": q.toString(),
        },
      );

      print("Response: ${resp.body}");

      if (!mounted) return;

      if (resp.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Product Updated Successfully"),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Product Update Failed"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print("Error: $e");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
