import 'package:files_resume/widgets/expand_file/expand_file.dart';
import 'package:files_resume/widgets/resume_file/resume_file.dart';
import 'package:flutter/material.dart';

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

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(title: const Text("Resumidor de Archivos")),
        body: SingleChildScrollView(
          child: Column(children: [ResumeFile(), Divider(), ExpandFile()]),
        ),
      ),
    );
  }
}
