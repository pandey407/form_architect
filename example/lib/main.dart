import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:form_architect/form_architect.dart';

import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ShadApp(
      title: 'Form Architect From JSON Demo',
      theme: ShadThemeData(
        brightness: Brightness.light,
        colorScheme: const ShadSlateColorScheme.light(),
      ),
      home: const MyHomePage(title: 'Form Architect Demo'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final _formKey = GlobalKey<FormArchitectState>();
  String formJson = '';

  @override
  void initState() {
    super.initState();
    _loadFormJson();
  }

  Future<void> _loadFormJson() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/form.json');
      setState(() {
        formJson = jsonString;
      });
    } catch (e) {
      debugPrint('Error loading form JSON: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final values = _formKey.currentState?.validateBricks();
          if (values == null) return;
          final regularFields = values.fields;
          final fileFields = values.files;
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text("Form Data"),
              content: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Fields:",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    ...regularFields.entries.map(
                      (e) => Text("${e.key}: ${e.value}"),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "Files:",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    if (fileFields.isEmpty)
                      const Text("(none)")
                    else
                      ...fileFields.entries.map(
                        (e) => Text("${e.key}: ${e.value?.join(', ')}"),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  child: const Text("OK"),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          );
        },
        child: Icon(Icons.check),
      ),
      body: formJson.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : FormArchitect(key: _formKey, json: formJson, useShadcn: true),
    );
  }
}
