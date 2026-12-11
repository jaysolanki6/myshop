import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PdfService {
  static Future<void> generateAndShowBill({
    required BuildContext context,
    required String customerName,
    required String customerMobile,
    required List<Map<String, dynamic>> items,
    required double total,
  }) async {
    try {
      final pdf = pw.Document();

      final date = DateFormat('dd-MM-yyyy HH:mm').format(DateTime.now());

      final invoiceNumber =
          "INV-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}";

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build: (pdfContext) => [
            _buildHeader(invoiceNumber, date),
            pw.SizedBox(height: 30),
            _buildCustomerInfo(customerName, customerMobile),
            pw.SizedBox(height: 30),
            _buildInvoiceTable(items),
            pw.SizedBox(height: 30),
            _buildTotal(total),
            pw.SizedBox(height: 50),
            _buildFooter(),
          ],
        ),
      );

      final Uint8List pdfBytes = await pdf.save();

      if (!context.mounted) return;

      final selectedOption = await showModalBottomSheet<String>(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(22),
          ),
        ),
        builder: (sheetContext) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Invoice Generated Successfully",
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _optionButton(
                    context: sheetContext,
                    icon: Icons.picture_as_pdf,
                    title: "Preview PDF",
                    value: "preview",
                  ),
                  _optionButton(
                    context: sheetContext,
                    icon: Icons.print,
                    title: "Print PDF",
                    value: "print",
                  ),
                  _optionButton(
                    context: sheetContext,
                    icon: Icons.share,
                    title: "Share PDF",
                    value: "share",
                  ),
                  _optionButton(
                    context: sheetContext,
                    icon: Icons.save_alt,
                    title: "Save PDF",
                    value: "save",
                  ),
                ],
              ),
            ),
          );
        },
      );

      if (!context.mounted || selectedOption == null) return;

      switch (selectedOption) {
        case "preview":
        case "print":
          await Printing.layoutPdf(
            onLayout: (_) async => pdfBytes,
            name: "Invoice_$invoiceNumber.pdf",
          );
          break;

        case "share":
          await Printing.sharePdf(
            bytes: pdfBytes,
            filename: "Invoice_$invoiceNumber.pdf",
          );
          break;

        case "save":
          final directory = await getApplicationDocumentsDirectory();

          final file = File(
            "${directory.path}/Invoice_$invoiceNumber.pdf",
          );

          await file.writeAsBytes(pdfBytes);

          if (!context.mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("PDF saved at: ${file.path}"),
              duration: const Duration(seconds: 5),
            ),
          );
          break;
      }
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("PDF Error: $e")),
      );
    }
  }

  static Widget _optionButton({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String value,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () => Navigator.pop(context, value),
    );
  }

  static pw.Widget _buildHeader(String invoiceNumber, String date) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              "MY SHOP",
              style: pw.TextStyle(
                fontSize: 26,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blue700,
              ),
            ),
            pw.Text(
              "Product Sales Invoice",
              style: const pw.TextStyle(
                fontSize: 11,
                color: PdfColors.grey700,
              ),
            ),
          ],
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text(
              "INVOICE",
              style: pw.TextStyle(
                fontSize: 20,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.Text("No: $invoiceNumber"),
            pw.Text("Date: $date"),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildCustomerInfo(
      String name,
      String mobile,
      ) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(14),
      decoration: const pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: pw.BorderRadius.all(
          pw.Radius.circular(6),
        ),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            "BILL TO:",
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 5),
          pw.Text(
            name,
            style: pw.TextStyle(
              fontSize: 15,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.Text("Mobile: $mobile"),
        ],
      ),
    );
  }

  static pw.Widget _buildInvoiceTable(
      List<Map<String, dynamic>> items,
      ) {
    return pw.TableHelper.fromTextArray(
      headers: [
        "Product",
        "Qty",
        "Price",
        "Amount",
      ],
      data: items.map((item) {
        final price =
            double.tryParse(item['price'].toString()) ?? 0;

        final qty =
            int.tryParse(item['qty'].toString()) ?? 0;

        return [
          item['pname'].toString(),
          qty.toString(),
          "Rs. ${price.toStringAsFixed(2)}",
          "Rs. ${(price * qty).toStringAsFixed(2)}",
        ];
      }).toList(),
      headerStyle: pw.TextStyle(
        fontWeight: pw.FontWeight.bold,
        color: PdfColors.white,
      ),
      headerDecoration: const pw.BoxDecoration(
        color: PdfColors.blue700,
      ),
      cellHeight: 35,
      cellAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.center,
        2: pw.Alignment.centerRight,
        3: pw.Alignment.centerRight,
      },
    );
  }

  static pw.Widget _buildTotal(double total) {
    return pw.Container(
      alignment: pw.Alignment.centerRight,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          pw.Text(
            "Grand Total: Rs. ${total.toStringAsFixed(2)}",
            style: pw.TextStyle(
              fontSize: 20,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blue700,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Container(
            height: 1,
            width: 200,
            color: PdfColors.black,
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildFooter() {
    return pw.Center(
      child: pw.Column(
        children: [
          pw.Text(
            "Thank you for shopping with us!",
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 5),
          pw.Text(
            "Please come again.",
            style: const pw.TextStyle(fontSize: 10),
          ),
        ],
      ),
    );
  }
}