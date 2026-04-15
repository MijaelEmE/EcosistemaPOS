import 'dart:typed_data';
import 'package:share_plus/share_plus.dart';
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class ShareService {
  Future<void> shareFile(Uint8List data, String fileName) async {
    final tempDir = await getTemporaryDirectory();
    final file = await File('${tempDir.path}/$fileName').create();
    await file.writeAsBytes(data);

    await Share.shareXFiles([XFile(file.path)],
        subject: 'Comprobante de pago',
        text: 'Adjuntamos el comprobante de su compra.');
  }

  Future<void> printFile(Uint8List data, String jobName) async {
    await Printing.layoutPdf(
      onLayout: (format) async => data,
      name: jobName,
    );
  }
}
