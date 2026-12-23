import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../l10n/app_lang.dart';
import '../services/api_service.dart';
import '../widgets/app_page.dart';

class DiseaseScreen extends StatefulWidget {
  const DiseaseScreen({super.key});

  @override
  State<DiseaseScreen> createState() => _DiseaseScreenState();
}

class _DiseaseScreenState extends State<DiseaseScreen> {
  Uint8List? _image;
  String? _reply;
  bool _isLoading = false;

  Future<void> _pick(ImageSource source) async {
    try {
      final file = await ImagePicker()
          .pickImage(source: source, maxWidth: 1024, imageQuality: 80);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _image = bytes;
        _reply = null;
      });
      await _check();
    } catch (_) {
      if (mounted) showMessage(context, tr('photo_fail'), error: true);
    }
  }

  Future<void> _check() async {
    setState(() => _isLoading = true);
    try {
      final reply = await ApiService.checkLeaf(_image!);
      if (mounted) setState(() => _reply = reply);
    } catch (e) {
      if (mounted) {
        showMessage(context, e is AiException ? e.message : tr('unexpected'),
            error: true);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    AppLang.watch(context);
    return AppPage(
      title: tr('disease'),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(child: Text(tr('disease_intro'),
              style: const TextStyle(height: 1.6))),
          Row(children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: _isLoading ? null : () => _pick(ImageSource.camera),
                icon: const Icon(Icons.photo_camera_rounded),
                label: Text(tr('camera')),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _isLoading ? null : () => _pick(ImageSource.gallery),
                icon: const Icon(Icons.photo_library_rounded),
                label: Text(tr('gallery')),
              ),
            ),
          ]),
          const SizedBox(height: 16),
          if (_image != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.memory(_image!, height: 260, fit: BoxFit.cover),
            ),
          const SizedBox(height: 16),
          if (_isLoading) const Center(child: CircularProgressIndicator()),
          if (_reply != null)
            AppCard(
              title: tr('disease_result'),
              child: SelectableText(_reply!, style: const TextStyle(height: 1.7)),
            ),
          if (_image != null && _reply == null && !_isLoading)
            TextButton(onPressed: _check, child: Text(tr('try_again'))),
          Text(tr('ai_note'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, color: Colors.black54)),
        ],
      ),
    );
  }
}
