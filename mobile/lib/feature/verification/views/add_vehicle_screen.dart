import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../config/network_service.dart';
import '../../../core/widgets/loading_button.dart';
import 'package:image_picker/image_picker.dart';

class AddVehicleScreen extends StatefulWidget {
  const AddVehicleScreen({super.key});

  @override
  State<AddVehicleScreen> createState() => _AddVehicleScreenState();
}

class _AddVehicleScreenState extends State<AddVehicleScreen> {
  String _type = 'car';
  final _make = TextEditingController();
  final _plate = TextEditingController();
  final _color = TextEditingController();
  String _docPath = '';
  bool _loading = false;
  String _error = '';

  Future<void> _pick() async {
    final f = await ImagePicker()
        .pickImage(source: ImageSource.gallery, maxWidth: 1600);
    if (f != null) setState(() => _docPath = f.path);
  }

  Future<void> _submit() async {
    if (_docPath.isEmpty) {
      setState(() => _error = 'Upload registration document.');
      return;
    }
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      await NetworkService.instance.dio.post('/vehicles', data: {
        'type': _type,
        'makeModel': _make.text,
        'plateNumber': _plate.text,
        'color': _color.text,
        'registrationDocUrl': 'file://$_docPath',
      });
      if (!mounted) return;
      Get.back(result: true);
      Get.snackbar('Submitted', 'Vehicle awaits admin approval.');
    } catch (_) {
      setState(() => _error = 'Could not save vehicle.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add vehicle')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            initialValue: _type,
            decoration: const InputDecoration(labelText: 'Type'),
            items: const [
              DropdownMenuItem(value: 'car', child: Text('Car')),
              DropdownMenuItem(value: 'bike', child: Text('Motorbike')),
              DropdownMenuItem(value: 'cng', child: Text('CNG')),
            ],
            onChanged: (v) => setState(() => _type = v ?? 'car'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _make,
            decoration: const InputDecoration(labelText: 'Make / model'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _plate,
            decoration: const InputDecoration(labelText: 'Plate number'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _color,
            decoration: const InputDecoration(labelText: 'Color'),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            icon: const Icon(Icons.upload_file),
            label: Text(_docPath.isEmpty
                ? 'Upload registration / blue book'
                : 'Document selected'),
            onPressed: _pick,
          ),
          const SizedBox(height: 16),
          if (_error.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(_error, style: const TextStyle(color: Colors.red)),
            ),
          LoadingButton(
              label: 'Save', loading: _loading, onPressed: _submit),
        ],
      ),
    );
  }
}
