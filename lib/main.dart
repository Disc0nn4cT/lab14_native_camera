import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lab 14 — Native + Camera',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _channel = MethodChannel('lab14/native');

  String _nativeDate = '—';
  File? _photo;
  bool _loadingDate = false;

  Future<void> _getNativeDate() async {
    setState(() => _loadingDate = true);
    try {
      final String result = await _channel.invokeMethod<String>('getDate') ?? '—';
      setState(() => _nativeDate = result);
    } catch (e) {
      setState(() => _nativeDate = 'Error: $e');
    } finally {
      setState(() => _loadingDate = false);
    }
  }

  Future<void> _takePhoto() async {
    try {
      final picker = ImagePicker();
      final xfile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 60,     // було 85 -> менше
        maxWidth: 1280,       // важливо: стискає зображення
        maxHeight: 1280,
      );

      if (xfile == null) return;

      setState(() => _photo = File(xfile.path));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Camera error: $e')),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Lab 14 — Native + Camera')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Native date (dd.MM.yyyy):', style: TextStyle(color: cs.onSurfaceVariant)),
                    const SizedBox(height: 8),
                    Text(_nativeDate, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _loadingDate ? null : _getNativeDate,
                      child: Text(_loadingDate ? 'Loading...' : 'Get date from native code'),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _takePhoto,
                      icon: const Icon(Icons.photo_camera),
                      label: const Text('Take photo'),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      height: 260,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: cs.outlineVariant),
                      ),
                      child: _photo == null
                          ? const Center(child: Text('No photo yet'))
                          : ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(_photo!, fit: BoxFit.cover),
                      ),
                    )
                  ],
                ),
              ),
            ),

            const Spacer(),
            Text(
              'Variant 2: native code returns current date as dd.MM.yyyy',
              textAlign: TextAlign.center,
              style: TextStyle(color: cs.onSurfaceVariant),
            )
          ],
        ),
      ),
    );
  }
}
