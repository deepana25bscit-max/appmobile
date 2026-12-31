import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/gov_document.dart';
import '../models/user_profile.dart';
import '../repositories/document_repository.dart';
import '../widgets/empty_state.dart';
import '../widgets/responsive_center.dart';

class DocumentsScreen extends StatefulWidget {
  final UserProfile user;
  final DocumentRepository documentRepository;

  const DocumentsScreen({
    super.key,
    required this.user,
    required this.documentRepository,
  });

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  bool _isUploading = false;

  Future<void> _uploadNewDocument() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (result == null || result.files.isEmpty || result.files.single.path == null) {
      return;
    }

    final file = File(result.files.single.path!);
    final fileName = result.files.single.name;
    if (!mounted) return;

    final titleController = TextEditingController(
      text: fileName.replaceAll(RegExp(r'\.[^.]+$'), ''),
    );
    String category = 'Identity';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Upload Document'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Document Title'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: const [
                  DropdownMenuItem(value: 'Identity', child: Text('Identity')),
                  DropdownMenuItem(value: 'Address', child: Text('Address')),
                  DropdownMenuItem(value: 'Certificates', child: Text('Certificates')),
                  DropdownMenuItem(value: 'Property', child: Text('Property')),
                  DropdownMenuItem(value: 'Other', child: Text('Other')),
                ],
                onChanged: (value) {
                  if (value != null) setDialogState(() => category = value);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
              child: const Text('Upload'),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true) return;
    setState(() => _isUploading = true);
    try {
      await widget.documentRepository.uploadDocument(
        userId: widget.user.uid,
        title: titleController.text.isEmpty ? fileName : titleController.text,
        category: category,
        file: file,
        fileName: fileName,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Document uploaded to Firebase Storage.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Upload failed: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Future<void> _openDocument(GovDocument doc) async {
    final uri = Uri.tryParse(doc.downloadUrl);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dateFmt = DateFormat('dd MMM yyyy');
    return Scaffold(
      appBar: AppBar(title: const Text('Document Vault')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isUploading ? null : _uploadNewDocument,
        icon: _isUploading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.upload_file_rounded),
        label: Text(_isUploading ? 'Uploading...' : 'Upload'),
      ),
      body: StreamBuilder<List<GovDocument>>(
        stream: widget.documentRepository.watchUserDocuments(widget.user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data ?? const [];
          if (docs.isEmpty) {
            return EmptyState(
              icon: Icons.folder_open_rounded,
              title: 'Your document vault is empty',
              message:
                  'Securely store ID proofs, certificates, and address documents in Firebase Storage.',
              action: FilledButton.icon(
                onPressed: _uploadNewDocument,
                icon: const Icon(Icons.upload_file_rounded),
                label: const Text('Upload First Document'),
                style: FilledButton.styleFrom(minimumSize: const Size(200, 48)),
              ),
            );
          }

          return SingleChildScrollView(
            child: ResponsiveCenter(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
              child: Column(
                children: docs
                    .map(
                      (doc) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor:
                                  scheme.primaryContainer.withValues(alpha: 0.7),
                              child: Icon(
                                doc.fileName.toLowerCase().endsWith('.pdf')
                                    ? Icons.picture_as_pdf_outlined
                                    : Icons.image_outlined,
                                color: scheme.primary,
                              ),
                            ),
                            title: Text(
                              doc.title,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Text(
                              '${doc.category} • ${doc.formattedSize} • ${dateFmt.format(doc.uploadedAt)}',
                            ),
                            onTap: () => _openDocument(doc),
                            trailing: IconButton(
                              tooltip: 'Delete document',
                              icon: const Icon(Icons.delete_outline_rounded),
                              onPressed: () =>
                                  widget.documentRepository.deleteDocument(doc),
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          );
        },
      ),
    );
  }
}
