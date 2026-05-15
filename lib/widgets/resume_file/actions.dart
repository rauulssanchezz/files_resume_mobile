import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:syncfusion_flutter_pdf/pdf.dart';

Future<String> _extractPdfText(File pdfFile) async {
  final PdfDocument document = PdfDocument(
    inputBytes: await pdfFile.readAsBytes(),
  );

  PdfTextExtractor extractor = PdfTextExtractor(document);

  String texto = extractor.extractText();

  document.dispose();

  return texto;
}

Future<String> _sendFile(File file) async {
  try {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse('http://10.0.2.2:8000/resume-file'),
    );

    if (file.path.toLowerCase().endsWith(".pdf")) {
      String text = await _extractPdfText(file);
      List<int> bytesTexto = utf8.encode(text);

      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytesTexto,
          filename: 'conversion.txt',
          contentType: http.MediaType('text', 'plain'),
        ),
      );
    } else {
      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          file.path,
          contentType: http.MediaType('text', 'plain'),
        ),
      );
    }

    var response = await request.send();

    if (response.statusCode == 200) {
      return response.stream.bytesToString();
    }

    return ("Error del servidor: ${response.statusCode}");
  } catch (e) {
    print("Error durante el proceso: $e");
    return "Error durante el proceso: $e";
  }
}

Future<String> filePick() async {
  String error = "Error inesperado";

  FilePickerResult? filePicker = await FilePicker.pickFiles(
    type: FileType.custom,
    allowedExtensions: ["txt", "pdf"],
  );

  if (filePicker == null) {
    return error;
  }

  File file = File(filePicker.files.single.path!);

  try {
    String result = await _sendFile(file);
    return result.replaceAll(r'\n', '\n').replaceAll('"', '');
  } catch (e) {
    return error;
  }
}
