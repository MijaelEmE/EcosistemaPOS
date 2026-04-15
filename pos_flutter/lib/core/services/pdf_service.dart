import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../logic/models/cart_item.dart';
import '../../logic/models/payment.dart';

enum ReceiptMode { thermal, standard }

class PDFService {
  Future<Uint8List> generateReceipt({
    required String saleId,
    required List<CartItem> items,
    required List<Payment> payments,
    required int totalCents,
    ReceiptMode mode = ReceiptMode.thermal,
  }) async {
    final pdf = pw.Document();

    // Page configuration based on mode
    final format = mode == ReceiptMode.thermal
        ? const PdfPageFormat(80 * PdfPageFormat.mm, double.infinity,
            marginAll: 5 * PdfPageFormat.mm)
        : PdfPageFormat.a4;

    pdf.addPage(
      pw.Page(
        pageFormat: format,
        build: (pw.Context context) {
          return pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(12)),
              border: pw.Border.all(color: PdfColors.grey300),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              mainAxisSize: pw.MainAxisSize.min,
              children: [
                pw.Center(
                  child: pw.Text('ECOSISTEMA POS',
                      style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold, fontSize: 18)),
                ),
                pw.SizedBox(height: 8),
                pw.Text('Ticket: $saleId',
                    style: const pw.TextStyle(fontSize: 10)),
                pw.Text('Fecha: ${DateTime.now().toString().split('.')[0]}',
                    style: const pw.TextStyle(fontSize: 10)),
                pw.Divider(thickness: 1, color: PdfColors.grey300),
                pw.SizedBox(height: 8),
                ...items.map((item) => pw.Padding(
                      padding: const pw.EdgeInsets.symmetric(vertical: 2),
                      child: pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Expanded(
                            child: pw.Text('${item.quantity}x ${item.name}',
                                style: const pw.TextStyle(fontSize: 12)),
                          ),
                          pw.Text(
                              '\$${(item.subtotalCents / 100).toStringAsFixed(2)}',
                              style: const pw.TextStyle(fontSize: 12)),
                        ],
                      ),
                    )),
                pw.SizedBox(height: 8),
                pw.Divider(thickness: 1, color: PdfColors.grey300),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('TOTAL',
                        style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold, fontSize: 14)),
                    pw.Text('\$${(totalCents / 100).toStringAsFixed(2)}',
                        style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold, fontSize: 14)),
                  ],
                ),
                pw.SizedBox(height: 16),
                pw.Text('PAGOS:',
                    style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold, fontSize: 10)),
                ...payments.map((p) => pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(p.method.displayName,
                            style: const pw.TextStyle(fontSize: 10)),
                        pw.Text('\$${(p.amountCents / 100).toStringAsFixed(2)}',
                            style: const pw.TextStyle(fontSize: 10)),
                      ],
                    )),
                pw.SizedBox(height: 24),
                pw.Center(
                    child: pw.Text('¡Gracias por su compra!',
                        style: pw.TextStyle(
                            fontStyle: pw.FontStyle.italic,
                            fontSize: 10,
                            color: PdfColors.grey700))),
              ],
            ),
          );
        },
      ),
    );

    return pdf.save();
  }
}
