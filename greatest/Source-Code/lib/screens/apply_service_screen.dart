import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../models/gov_service.dart';
import '../models/user_profile.dart';
import '../repositories/application_repository.dart';
import '../widgets/responsive_center.dart';

class ApplyServiceScreen extends StatefulWidget {
  final GovService service;
  final UserProfile user;
  final ApplicationRepository applicationRepository;

  const ApplyServiceScreen({
    super.key,
    required this.service,
    required this.user,
    required this.applicationRepository,
  });

  @override
  State<ApplyServiceScreen> createState() => _ApplyServiceScreenState();
}

class _ApplyServiceScreenState extends State<ApplyServiceScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  final _notesController = TextEditingController();

  final List<File> _attachments = [];
  final List<String> _attachmentNames = [];
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.fullName);
    _phoneController = TextEditingController(text: widget.user.phone);
    _addressController = TextEditingController(text: widget.user.address);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickAttachment() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (result == null || result.files.isEmpty) return;
    final picked = result.files.single;
    if (picked.path == null) return;
    setState(() {
      _attachments.add(File(picked.path!));
      _attachmentNames.add(picked.name);
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    try {
      final application = await widget.applicationRepository.submitApplication(
        userId: widget.user.uid,
        service: widget.service,
        applicantName: _nameController.text,
        applicantPhone: _phoneController.text,
        applicantAddress: _addressController.text,
        notes: _notesController.text,
        attachments: _attachments,
        attachmentFileNames: _attachmentNames,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Application ${application.id} submitted successfully!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Submission failed: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Apply: ${widget.service.title}')),
      body: SingleChildScrollView(
        child: ResponsiveCenter(
          maxWidth: 680,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Applicant Full Name',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Name is required' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Mobile Number',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  validator: (v) =>
                      v == null || v.trim().length < 8 ? 'Enter valid mobile number' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _addressController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Residential Address',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Address is required' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Additional Details / Remarks (Optional)',
                    prefixIcon: Icon(Icons.notes_outlined),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Supporting Documents (Firebase Storage)',
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _pickAttachment,
                  icon: const Icon(Icons.attach_file_rounded),
                  label: const Text('Attach PDF, JPG, or PNG'),
                ),
                if (_attachmentNames.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  ...List.generate(_attachmentNames.length, (i) {
                    return Card(
                      child: ListTile(
                        dense: true,
                        leading: const Icon(Icons.insert_drive_file_outlined),
                        title: Text(_attachmentNames[i]),
                        trailing: IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            setState(() {
                              _attachments.removeAt(i);
                              _attachmentNames.removeAt(i);
                            });
                          },
                        ),
                      ),
                    );
                  }),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : Text(
                          widget.service.fee == 0
                              ? 'Submit Application (Free)'
                              : 'Submit Application (₹${widget.service.fee.toStringAsFixed(0)})',
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
