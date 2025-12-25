import 'package:example/widgets/shad_date_time_brick.dart';
import 'package:example/widgets/shad_multi_select_dropdown_brick.dart';
import 'package:example/widgets/shad_numeric_brick.dart';
import 'package:example/widgets/shad_radio_brick.dart';
import 'package:example/widgets/shad_single_select_dropdown_brick.dart';
import 'package:example/widgets/shad_text_area_brick.dart';
import 'package:example/widgets/shad_text_brick.dart';
import 'package:example/widgets/shad_time_brick.dart';
import 'package:example/widgets/shad_toggle_brick.dart';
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
  final formKey = GlobalKey<ShadFormState>();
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
          final values = formKey.currentState?.saveAndValidate();
          if (values == null) return;
          print(values);
          // final regularFields = values.fields;
          // final fileFields = values.files;
          // showDialog(
          //   context: context,
          //   builder: (_) => AlertDialog(
          //     title: const Text("Form Data"),
          //     content: SingleChildScrollView(
          //       child: Column(
          //         crossAxisAlignment: CrossAxisAlignment.start,
          //         children: [
          //           const Text(
          //             "Fields:",
          //             style: TextStyle(fontWeight: FontWeight.bold),
          //           ),
          //           ...regularFields.entries.map(
          //             (e) => Text("${e.key}: ${e.value}"),
          //           ),
          //           const SizedBox(height: 16),
          //           const Text(
          //             "Files:",
          //             style: TextStyle(fontWeight: FontWeight.bold),
          //           ),
          //           if (fileFields.isEmpty)
          //             const Text("(none)")
          //           else
          //             ...fileFields.entries.map(
          //               (e) => Text("${e.key}: ${e.value?.join(', ')}"),
          //             ),
          //         ],
          //       ),
          //     ),
          //     actions: [
          //       TextButton(
          //         child: const Text("OK"),
          //         onPressed: () => Navigator.of(context).pop(),
          //       ),
          //     ],
          //   ),
          // )
        },
        child: Icon(Icons.check),
      ),
      body: formJson.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : FormArchitect(
              json: formJson,
              formBuilder: (context, child) {
                return ShadForm(key: formKey, child: child);
              },
              customBricks: {
                FormBrickType.text: (context, brick) {
                  return ShadTextBrick(brick: brick);
                },
                FormBrickType.password: (context, brick) {
                  return ShadTextBrick(brick: brick);
                },
                FormBrickType.textArea: (context, brick) {
                  return ShadTextAreaBrick(brick: brick);
                },
                FormBrickType.float: (context, brick) {
                  return ShadNumericBrick(brick: brick);
                },
                FormBrickType.integer: (context, brick) {
                  return ShadNumericBrick(brick: brick);
                },
                FormBrickType.radio: (context, brick) {
                  return ShadRadioBrick(brick: brick);
                },
                FormBrickType.singleSelectdropdown: (context, brick) {
                  return ShadSingleSelectDropdownBrick(brick: brick);
                },
                FormBrickType.multiSelectDropdown: (context, brick) {
                  return ShadMultiSelectDropdownBrick(brick: brick);
                },
                FormBrickType.date: (context, brick) {
                  return ShadDateTimeBrick(brick: brick);
                },
                FormBrickType.time: (context, brick) {
                  return ShadTimeBrick(brick: brick);
                },
                FormBrickType.toggle: (context, brick) {
                  return ShadToggleBrick(brick: brick);
                },
              },
            ),
    );
  }
}
