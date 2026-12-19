import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/validators.dart';
import '../../../providers/facility_provider.dart';
import '../../widgets/avatar_image.dart';

class FacilityFormScreen extends StatefulWidget {
  const FacilityFormScreen({super.key});

  @override
  State<FacilityFormScreen> createState() => _FacilityFormScreenState();
}

class _FacilityFormScreenState extends State<FacilityFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  final _contactController = TextEditingController();

  String? _existingPhotoPath;
  String? _newPickedPhotoPath;
  bool _removePhoto = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = context.read<FacilityProvider>().facility;
    if (existing != null) {
      _nameController.text = existing.name;
      _descriptionController.text = existing.description;
      _addressController.text = existing.address ?? '';
      _contactController.text = existing.contactInfo ?? '';
      _existingPhotoPath = existing.photoPath;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (picked != null && mounted) {
      setState(() {
        _newPickedPhotoPath = picked.path;
        _removePhoto = false;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final ok = await context.read<FacilityProvider>().saveFacility(
          name: _nameController.text,
          description: _descriptionController.text,
          address: _addressController.text,
          contactInfo: _contactController.text,
          newLocalPhotoSourcePath: _newPickedPhotoPath,
          removeExistingPhoto: _removePhoto,
        );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Facility details saved.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save facility details.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto = !_removePhoto &&
        (_newPickedPhotoPath != null ||
            (_existingPhotoPath != null && _existingPhotoPath!.isNotEmpty));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _existingPhotoPath != null || _nameController.text.isNotEmpty
              ? 'Edit Facility Details'
              : 'Add Facility Details',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: Column(
                children: [
                  PrivateMediaImage(
                    storedPath: _removePhoto ? null : _existingPhotoPath,
                    localPreviewPath: _newPickedPhotoPath,
                    width: double.infinity,
                    height: 170,
                    borderRadius: 16,
                    fallbackIcon: Icons.apartment_rounded,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _pickImage,
                        icon: const Icon(Icons.photo_library_outlined),
                        label: Text(hasPhoto ? 'Change Photo' : 'Select Photo'),
                      ),
                      if (hasPhoto)
                        TextButton.icon(
                          onPressed: () {
                            setState(() {
                              _newPickedPhotoPath = null;
                              _removePhoto = true;
                            });
                          },
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Remove'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Facility Name *',
                hintText: 'e.g., Greenwood Civic Complex',
              ),
              validator: (v) =>
                  Validators.requiredField(v, label: 'Facility name'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descriptionController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Facility Description *',
                hintText: 'Short overview of the facility and its purpose',
                alignLabelWithHint: true,
              ),
              validator: (v) =>
                  Validators.requiredField(v, label: 'Facility description'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _addressController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Facility Address (optional)',
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _contactController,
              decoration: const InputDecoration(
                labelText: 'Contact Information (optional)',
                hintText: 'Phone, desk extension, or office email',
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Save Facility Details'),
            ),
          ],
        ),
      ),
    );
  }
}
