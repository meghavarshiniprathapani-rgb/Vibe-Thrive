import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/state/app_providers.dart';

class SupportScreen extends ConsumerWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(appConfigProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Material(
            color: AppColors.surface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: AppColors.border),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.call_rounded,
                    color: AppColors.forest,
                  ),
                  title: Text(
                    config.supportPhone,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('Kitchen support hotline (Configurable)'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.mail_outline_rounded,
                    color: AppColors.forest,
                  ),
                  title: Text(
                    config.supportEmail,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('Orders, subscriptions & queries'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Frequently Asked Questions',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          const _FaqTile(
            question: 'How do Daily, Weekly & Monthly meal plans work?',
            answer:
                'Choose your plan duration on the Home → Subscription Plans page or the Plans tab. You can pause, resume, skip days, or swap dishes according to the business policy configured in backend settings.',
          ),
          const SizedBox(height: 8),
          const _FaqTile(
            question: 'How can I track my delivery?',
            answer:
                'After payment confirmation, tap Track Live Order. The tracking interface supports both internal fleet partners and third-party delivery services with Google Maps integration.',
          ),
          const SizedBox(height: 8),
          _FaqTile(
            question: 'What are the compliance & kitchen details?',
            answer: '${config.kitchenHubLabel} · ${config.complianceNote}.',
          ),
        ],
      ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  const _FaqTile({
    required this.question,
    required this.answer,
  });

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
      child: ExpansionTile(
        title: Text(
          question,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        children: [
          Text(
            answer,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.inkSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
