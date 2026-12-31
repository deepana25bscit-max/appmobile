import 'package:flutter/material.dart';

import '../widgets/responsive_center.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final faqs = const [
      (
        'How do I apply for a government service?',
        'Open the Services tab, select the required service, review eligibility and required documents, then tap Start Application to submit.'
      ),
      (
        'Where are my uploaded documents stored?',
        'All documents uploaded in the Document Vault or attached to applications are stored securely in Firebase Storage linked to your account.'
      ),
      (
        'How can I track my application status?',
        'Open the Applications tab to view real-time status updates (Submitted, In Review, Approved, or Rejected) synced from Cloud Firestore.'
      ),
      (
        'Who do I contact for technical support?',
        'Reach out to the Citizen Services Helpline at 1800-000-1234 (Mon-Sat, 9 AM - 6 PM) or email support@citizenservices.gov.'
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Help & Citizen Guide')),
      body: SingleChildScrollView(
        child: ResponsiveCenter(
          maxWidth: 720,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Frequently Asked Questions',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              ...faqs.map(
                (faq) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ExpansionTile(
                      title: Text(
                        faq.$1,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      children: [Text(faq.$2)],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
