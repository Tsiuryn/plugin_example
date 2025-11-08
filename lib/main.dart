import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_eval/flutter_eval.dart';
import 'package:path_provider/path_provider.dart';

const pluginCode = '''
import 'package:flutter/material.dart';

class PluginWidget extends StatelessWidget{

  const PluginWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
        child: Text(
          '👋 Привет из плагина!',
          style: TextStyle(fontSize: 24),
        ),
      );
  }
}

''';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Plugin Loader',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: const PluginHomePage(),
    );
  }
}

class PluginHomePage extends StatefulWidget {
  const PluginHomePage({super.key});

  @override
  State<PluginHomePage> createState() => _PluginHomePageState();
}

class _PluginHomePageState extends State<PluginHomePage> {
  late Directory pluginDir;

  @override
  void initState() {
    super.initState();
    _initPluginDir();
  }

  Future<void> _initPluginDir() async {
    final dir = await getApplicationDocumentsDirectory();
    pluginDir = Directory('${dir.path}/plugins');
    if (!pluginDir.existsSync()) {
      await pluginDir.create(recursive: true);
    }
  }

  Future<void> _createPlugin() async {
    final pluginFile = File('${pluginDir.path}/hello_plugin.dart');

    await pluginFile.writeAsString(pluginCode);

    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('✅ Плагин создан')));
    }
  }

  Future<void> _loadPlugin() async {
    final pluginFile = File('${pluginDir.path}/hello_plugin.dart');
    if (!pluginFile.existsSync()) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('❌ Плагин не найден')));
      return;
    }

    final code = await pluginFile.readAsString();

    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => PluginRunner(pluginCode: code)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flutter Plugin Loader')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.create),
              onPressed: _createPlugin,
              label: const Text('Создать плагин'),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.play_arrow),
              onPressed: _loadPlugin,
              label: const Text('Загрузить и запустить плагин'),
            ),
          ],
        ),
      ),
    );
  }
}

class PluginRunner extends StatefulWidget {
  final String pluginCode;
  const PluginRunner({super.key, required this.pluginCode});

  @override
  State<PluginRunner> createState() => _PluginRunnerState();
}

class _PluginRunnerState extends State<PluginRunner> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CompilerWidget(
        packages: {
          'plugin_example': {'main.dart': widget.pluginCode},
        },
        // обязательно объявляем entrypoint!
        library: 'package:plugin_example/main.dart',

        function: 'PluginWidget.',
        args: [null],
      ),
    );
  }
}
