import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/date_utils.dart';
import '../../../core/utils/validators.dart';
import '../../../models/holiday.dart';
import '../../../providers/holiday_provider.dart';

class HolidayFormScreen extends StatefulWidget {
  const HolidayFormScreen({super.key, this.existing});

  final Holiday? existing;

  @override
  State<HolidayFormScreen> createState() => _HolidayFormScreenState();
}

class _HolidayFormScreenState extends State<HolidayFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  late DateTime _selectedDate;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _selectedDate = existing?.date ?? DateTime.now();
    if (existing != null) {
      _nameController.text = existing.name;
      _descriptionController.text = existing.description;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final ok = await context.read<HolidayProvider>().saveHoliday(
          existing: widget.existing,
          name: _nameController.text,
          date: _selectedDate,
          description: _descriptionController.text,
        );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Holiday saved.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to save holiday.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Add Holiday' : 'Edit Holiday'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Holiday Name *',
                hintText: 'e.g., Republic Day',
              ),
              validator: (v) =>
                  Validators.requiredField(v, label: 'Holiday name'),
            ),
            const SizedBox(height: 14),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Holiday Date *',
                  suffixIcon: Icon(Icons.calendar_today_outlined),
                ),
                child: Text(AppDateUtils.formatDisplayDate(_selectedDate)),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'Optional details about this holiday',
                alignLabelWithHint: true,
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
                  : const Text('Save Holiday'),
            ),
          ],
        ),
      ),
    );
  }
}
