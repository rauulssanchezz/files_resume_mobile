import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:files_resume/widgets/expand_file/actions.dart';
import 'package:flutter/material.dart';

class ExpandFile extends StatefulWidget {
  const ExpandFile({super.key});

  @override
  State<ExpandFile> createState() => _ExpandFile();
}

class _ExpandFile extends State<ExpandFile> {
  String _result = "Aquí aparecerá el archivo...";
  bool _loading = false;
  String _fileName = "";
  String _fileResume = "";
  bool _hasResult = false;

  Future<void> _processRequest() async {
    if (_fileName.isEmpty || _fileResume.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Por favor, rellena el título y el texto"),
        ),
      );
      return;
    }

    if (_fileName.length > 10 || _fileResume.length > 500) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "El título debe contener menos de 10 caracteres y el texto menos de 500.",
          ),
        ),
      );
      return;
    }

    setState(() {
      _loading = true;
      _hasResult = false;
    });

    String response = await sendResume(_fileName, _fileResume);

    setState(() {
      _result = response;
      _loading = false;
      if (!response.contains("Error")) {
        _hasResult = true;
      } else {
        _hasResult = false;
      }
    });
  }

  Future<void> _downloadFile() async {
    try {
      final List<int> encodedText = utf8.encode(_result);
      final Uint8List fileBytes = Uint8List.fromList(encodedText);

      // 2. Llamamos a saveFile pasándole los bytes directamente
      String? outputFile = await FilePicker.saveFile(
        dialogTitle: '¿Dónde quieres guardar el archivo?',
        fileName: '$_fileName.txt',
        type: FileType.custom,
        allowedExtensions: ['txt'],
        bytes: fileBytes, // <--- AQUÍ está la solución al error
      );

      // En las versiones nuevas, si outputFile no es null, el plugin
      // ya se encargó de escribir el archivo en la ruta elegida.
      if (outputFile != null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("¡Archivo guardado con éxito!"),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error al guardar el archivo: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 50),
        Text(
          "Expandir resumen y crear archivo",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 25),
        Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 0),
          child: TextField(
            onChanged: (value) {
              _fileName = value;
            },
            maxLines: 1,
            decoration: InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'Título del archivo',
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: TextField(
            onChanged: (value) {
              _fileResume = value;
            },
            maxLines: null,
            minLines: null,
            decoration: InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'Texto',
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(0, 20, 0, 0),
          child: ElevatedButton(
            child: Text("Procesar", textAlign: TextAlign.center),
            onPressed: () async => await _processRequest(),
          ),
        ),
        const SizedBox(height: 20),
        if (_loading) const CircularProgressIndicator(),
        const SizedBox(height: 20),
        const Text(
          "Texto expandido:",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        Padding(padding: const EdgeInsets.all(20.0), child: Text(_result)),
        if (_hasResult)
          Padding(
            padding: const EdgeInsets.only(bottom: 30),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
              ),
              onPressed: _downloadFile,
              icon: const Icon(Icons.save_alt),
              label: Text("Guardar '$_fileName.txt'"),
            ),
          ),
      ],
    );
  }
}
