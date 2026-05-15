import 'package:files_resume/widgets/resume_file/actions.dart';
import 'package:flutter/material.dart';

class ResumeFile extends StatefulWidget {
  const ResumeFile({super.key});

  @override
  State<ResumeFile> createState() => _ResumeFile();
}

class _ResumeFile extends State<ResumeFile> {
  String _result = "Aquí aparecerá el resumen...";
  bool _loading = false;

  Future<void> _selectAndSend() async {
    setState(() {
      _loading = true;
      _result = "Procesando archivo...";
    });

    String response = await filePick();

    setState(() {
      _result = response;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 25),
        Text(
          "Crear resumen a partir de un archivo.",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20, 25, 20, 0),
          child: ElevatedButton(
            child: Row(
              children: [
                Icon(Icons.file_upload_rounded),
                Text("Selecciona un archivo txt"),
              ],
            ),
            onPressed: () async => await _selectAndSend(),
          ),
        ),
        const SizedBox(height: 20),
        if (_loading) const CircularProgressIndicator(),
        const SizedBox(height: 20),
        const Text("Resumen:", style: TextStyle(fontWeight: FontWeight.bold)),
        Padding(padding: const EdgeInsets.all(20.0), child: Text(_result)),
      ],
    );
  }
}
