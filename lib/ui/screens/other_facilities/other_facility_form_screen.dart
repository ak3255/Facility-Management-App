import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/validators.dart';
import '../../../models/other_facility.dart';
import '../../../providers/other_facility_provider.dart';
import '../../widgets/avatar_image.dart';

class OtherFacilityFormScreen extends StatefulWidget {
  const OtherFacilityFormScreen({super.key, this.existing});

  final OtherFacility? existing;

  @override
  State<OtherFacilityFormScreen> createState() =>
      _OtherFacilityFormScreenState();
}

class _OtherFacilityFormScreenState extends State<OtherFacilityFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _contactPersonController = TextEditingController();
  final _contactNumberController = TextEditingController();

  int? _selectedCategoryId;
  String? _newPhotoPath;
  bool _removePhoto = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final provider = context.read<OtherFacilityProvider>();
    final existing = widget.existing;
    if (existing != null) {
      _selectedCategoryId = existing.categoryId;
      _nameController.text = existing.name;
      _descriptionController.text = existing.description;
      _locationController.text = existing.location ?? '';
      _contactPersonController.text = existing.contactPerson ?? '';
      _contactNumberController.text = existing.contactNumber ?? '';
    } else if (provider.categories.isNotEmpty) {
      _selectedCategoryId = provider.categories.first.id;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _contactPersonController.dispose();
    _contactNumberController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (picked != null && mounted) {
      setState(() {
        _newPhotoPath = picked.path;
        _removePhoto = false;
      });
    }
  }

  Future<void> _addCustomCategory() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Custom Category'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Category Name',
            hintText: 'e.g., Fitness Center',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.isEmpty || !mounted) return;
    final created =
        await context.read<OtherFacilityProvider>().addCustomCategory(name);
    if (created != null && mounted) {
      setState(() => _selectedCategoryId = created.id);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _selectedCategoryId == null) {
      return;
    }
    setState(() => _saving = true);
    final ok = await context.read<OtherFacilityProvider>().saveFacility(
          existing: widget.existing,
          categoryId: _selectedCategoryId!,
          name: _nameController.text,
          description: _descriptionController.text,
          location: _locationController.text,
          contactPerson: _contactPersonController.text,
          contactNumber: _contactNumberController.text,
          newLocalPhotoSourcePath: _newPhotoPath,
          removeExistingPhoto: _removePhoto,
        );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Facility saved.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to save facility.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<OtherFacilityProvider>().categories;
    final existingPhoto = widget.existing?.photoPath;
    final hasPhoto = !_removePhoto &&
        (_newPhotoPath != null ||
            (existingPhoto != null && existingPhoto.isNotEmpty));

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Add Facility' : 'Edit Facility'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            PrivateMediaImage(
              storedPath: _removePhoto ? null : existingPhoto,
              localPreviewPath: _newPhotoPath,
              width: double.infinity,
              height: 160,
              borderRadius: 14,
              fallbackIcon: Icons.meeting_room_outlined,
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: _pickPhoto,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(hasPhoto ? 'Change Photo' : 'Select Photo'),
                ),
                if (hasPhoto) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _newPhotoPath = null;
                        _removePhoto = true;
                      });
                    },
                    child: const Text('Remove'),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: categories.any(
                      (c) => c.id == _selectedCategoryId,
                    )
                        ? _selectedCategoryId
                        : (categories.isNotEmpty ? categories.first.id : null),
                    decoration: const InputDecoration(labelText: 'Category *'),
                    items: categories
                        .map(
                          (cat) => DropdownMenuItem(
                            value: cat.id,
                            child: Text(cat.name),
                          ),
                        )
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _selectedCategoryId = value),
                    validator: (v) =>
                        v == null ? 'Select a category' : null,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: _addCustomCategory,
                  tooltip: 'Add custom category',
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Facility Name *'),
              validator: (v) =>
                  Validators.requiredField(v, label: 'Facility name'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description *',
                alignLabelWithHint: true,
              ),
              validator: (v) =>
                  Validators.requiredField(v, label: 'Description'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: 'Location (optional)',
                hintText: 'e.g., Ground Floor, East Wing',
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _contactPersonController,
              decoration: const InputDecoration(
                labelText: 'Contact Person (optional)',
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _contactNumberController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Contact Number (optional)',
              ),
              validator: (v) =>
                  Validators.mobileNumber(v, isRequired: false),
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
                  : const Text('Save Facility'),
            ),
          ],
        ),
      ),
    );
  }
}
