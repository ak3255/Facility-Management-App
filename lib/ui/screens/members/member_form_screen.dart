import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/validators.dart';
import '../../../models/member.dart';
import '../../../providers/member_provider.dart';
import '../../widgets/avatar_image.dart';

class MemberFormScreen extends StatefulWidget {
  const MemberFormScreen({super.key, this.existing});

  final Member? existing;

  @override
  State<MemberFormScreen> createState() => _MemberFormScreenState();
}

class _MemberFormScreenState extends State<MemberFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();

  String? _newPhotoPath;
  bool _removePhoto = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing != null) {
      _nameController.text = existing.fullName;
      _mobileController.text = existing.mobile;
      _emailController.text = existing.email;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (picked != null && mounted) {
      setState(() {
        _newPhotoPath = picked.path;
        _removePhoto = false;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final ok = await context.read<MemberProvider>().saveMember(
          existing: widget.existing,
          fullName: _nameController.text,
          mobile: _mobileController.text,
          email: _emailController.text,
          newLocalPhotoSourcePath: _newPhotoPath,
          removeExistingPhoto: _removePhoto,
        );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Member saved.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to save member.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final existingPhoto = widget.existing?.photoPath;
    final hasPhoto = !_removePhoto &&
        (_newPhotoPath != null ||
            (existingPhoto != null && existingPhoto.isNotEmpty));

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Add Member' : 'Edit Member'),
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
                    storedPath: _removePhoto ? null : existingPhoto,
                    localPreviewPath: _newPhotoPath,
                    width: 96,
                    height: 96,
                    isCircular: true,
                    fallbackLabel: _nameController.text,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _pickPhoto,
                        icon: const Icon(Icons.photo_camera_outlined),
                        label: Text(hasPhoto ? 'Change Photo' : 'Add Photo'),
                      ),
                      if (hasPhoto)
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
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Full Name *'),
              validator: (v) =>
                  Validators.requiredField(v, label: 'Full name'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _mobileController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Mobile Number *',
                hintText: 'e.g., +91 98401 10001',
              ),
              validator: (v) => Validators.mobileNumber(v),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email Address *',
                hintText: 'member@example.com',
              ),
              validator: (v) => Validators.email(v),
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
                  : const Text('Save Member'),
            ),
          ],
        ),
      ),
    );
  }
}
