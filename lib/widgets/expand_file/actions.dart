import "dart:convert";
import "package:http/http.dart" as http;

Future<String> sendResume(String name, String text) async {
  try {
    final response = await http.post(
      Uri.parse("http://10.0.2.2:8000/create-extense-file"),
      headers: {"Content-Type": "application/json; charset=UTF-8"},

      body: jsonEncode({"file_name": name, "resume": text}),
    );

    if (response.statusCode == 200) {
      return response.body;
    }

    return ("Error del servidor: ${response.statusCode}");
  } catch (e) {
    print("Error durante el proceso: $e");
    return "Error durante el proceso: $e";
  }
}
