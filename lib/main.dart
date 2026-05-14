import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(body: Center(child: MainPage())),
    );
  }
}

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

Future<String> _filePick() async {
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

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  String _resumeResult = "Aquí aparecerá el resumen...";
  bool _resumeLoading = false;

  // Función para manejar la selección y actualización
  Future<void> _selectAndSend() async {
    setState(() {
      _resumeLoading = true;
      _resumeResult = "Procesando archivo...";
    });

    String response = await _filePick();

    setState(() {
      _resumeResult = response;
      _resumeLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(title: const Text("Resumidor de Archivos")),
        body: SingleChildScrollView(
          child: Column(
            children: [
              Column(
                children: [
                  ElevatedButton(
                    child: Row(
                      children: [
                        Icon(Icons.file_upload_rounded),
                        Text("Selecciona un archivo txt"),
                      ],
                    ),
                    onPressed: () async => await _selectAndSend(),
                  ),
                  const SizedBox(height: 20),
                  if (_resumeLoading) const CircularProgressIndicator(),
                  const SizedBox(height: 20),
                  const Text(
                    "Resumen:",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Text(_resumeResult),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
