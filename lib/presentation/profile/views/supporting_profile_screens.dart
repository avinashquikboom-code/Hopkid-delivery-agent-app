import '../../../core/widgets/layout.dart';
import '../../../core/widgets/feedback.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/hopkid_app_bar.dart';
import '../../../core/widgets/responsive_container.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../../domain/entities/delivery_entities.dart';
import '../viewmodels/profile_viewmodel.dart';

Widget _field(
  TextEditingController controller,
  String label, {
  TextInputType? keyboard,
}) {
  return TextFormField(
    controller: controller,
    keyboardType: keyboard,
    textInputAction: TextInputAction.next,
    autovalidateMode: AutovalidateMode.onUserInteraction,
    decoration: InputDecoration(labelText: label),
    validator: (v) => (v ?? '').trim().isEmpty ? '$label is required' : null,
  );
}

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _vehicleCtrl = TextEditingController();
  bool _initialized = false;
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _cityCtrl.dispose();
    _vehicleCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      await ref
          .read(partnerProfileViewModelProvider.notifier)
          .updateProfile(
            name: _nameCtrl.text,
            email: _emailCtrl.text,
            city: _cityCtrl.text,
            vehicleNumber: _vehicleCtrl.text,
          );
      if (!mounted) return;
      showMessage(context, 'Profile updated');
      context.pop();
    } catch (e) {
      if (mounted) showMessage(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(partnerProfileViewModelProvider).value?.partner;
    if (data != null && !_initialized) {
      _nameCtrl.text = data.name;
      _emailCtrl.text = data.email;
      _cityCtrl.text = data.city;
      _vehicleCtrl.text = data.vehicleNumber;
      _initialized = true;
    }

    return Scaffold(
      appBar: const HopkidAppBar(title: 'Personal Details'),
      bottomNavigationBar: BottomActionBar(
        child: PrimaryButton(
          label: 'Save Changes',
          isLoading: _saving,
          onPressed: data == null ? null : _save,
        ),
      ),
      body: PageBody(
        children: [
          AppCard(
            child: Form(
              key: _formKey,
              child: Column(
                spacing: 14,
                children: [
                  _field(_nameCtrl, 'Full Name'),
                  _field(
                    _emailCtrl,
                    'Email',
                    keyboard: TextInputType.emailAddress,
                  ),
                  _field(_cityCtrl, 'City'),
                  _field(_vehicleCtrl, 'Vehicle Number'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Loading and error states for screens backed by the profile bundle.
Widget _withProfile(WidgetRef ref, Widget Function(ProfileBundle) builder) {
  return ref
      .watch(partnerProfileViewModelProvider)
      .when(
        loading: () => const LoadingStateWidget(),
        error: (err, _) => HopkidErrorWidget(
          message: err.toString(),
          onRetry: () => ref.invalidate(partnerProfileViewModelProvider),
        ),
        data: builder,
      );
}

class DocumentsScreen extends ConsumerWidget {
  const DocumentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: const HopkidAppBar(title: 'Documents'),
      body: SafeArea(
        child: _withProfile(ref, (bundle) {
          final docs = bundle.documents;
          if (docs.isEmpty) {
            return const EmptyStateWidget(
              icon: AppIcons.document,
              title: 'No documents',
              subtitle: 'Documents required for verification appear here.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, idx) {
              final doc = docs[idx];
              final (bg, fg) = switch (doc.status) {
                'Verified' => (AppColors.greenPastel, AppColors.brandSecondary),
                'Rejected' => (AppColors.peachPastel, AppColors.error),
                _ => (AppColors.lemonPastel, AppColors.primaryText),
              };
              return AppCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const IconBadge(icon: AppIcons.document),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(doc.title, style: AppTypography.label),
                          Text(
                            doc.fileName ?? 'Not uploaded',
                            style: AppTypography.caption,
                          ),
                          const SizedBox(height: 4),
                          Pill(
                            label: doc.status,
                            background: bg,
                            foreground: fg,
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => ref
                          .read(partnerProfileViewModelProvider.notifier)
                          .uploadDocument(doc.id, '${doc.id}_updated.jpg'),
                      child: const Text('Upload'),
                    ),
                  ],
                ),
              );
            },
          );
        }),
      ),
    );
  }
}

class BankAccountScreen extends ConsumerStatefulWidget {
  const BankAccountScreen({super.key});

  @override
  ConsumerState<BankAccountScreen> createState() => _BankAccountScreenState();
}

class _BankAccountScreenState extends ConsumerState<BankAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _holderCtrl = TextEditingController();
  final _bankCtrl = TextEditingController();
  final _accCtrl = TextEditingController();
  final _ifscCtrl = TextEditingController();
  bool _initialized = false;
  bool _saving = false;

  @override
  void dispose() {
    _holderCtrl.dispose();
    _bankCtrl.dispose();
    _accCtrl.dispose();
    _ifscCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      await ref
          .read(partnerProfileViewModelProvider.notifier)
          .updateBank(
            BankAccount(
              accountHolder: _holderCtrl.text,
              bankName: _bankCtrl.text,
              accountNumber: _accCtrl.text,
              ifscCode: _ifscCtrl.text,
            ),
          );
      if (!mounted) return;
      showMessage(context, 'Bank details saved');
      context.pop();
    } catch (e) {
      if (mounted) showMessage(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(partnerProfileViewModelProvider).value?.bankAccount;
    if (data != null && !_initialized) {
      _holderCtrl.text = data.accountHolder;
      _bankCtrl.text = data.bankName;
      _accCtrl.text = data.accountNumber;
      _ifscCtrl.text = data.ifscCode;
      _initialized = true;
    }

    return Scaffold(
      appBar: const HopkidAppBar(title: 'Bank Account'),
      bottomNavigationBar: BottomActionBar(
        child: PrimaryButton(
          label: 'Save Bank Details',
          isLoading: _saving,
          onPressed: data == null ? null : _save,
        ),
      ),
      body: PageBody(
        children: [
          AppCard(
            child: Form(
              key: _formKey,
              child: Column(
                spacing: 14,
                children: [
                  _field(_holderCtrl, 'Account Holder'),
                  _field(_bankCtrl, 'Bank Name'),
                  _field(_accCtrl, 'Account Number'),
                  _field(_ifscCtrl, 'IFSC Code'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AttendanceScreen extends ConsumerWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vm = ref.read(partnerProfileViewModelProvider.notifier);

    Future<void> run(Future<void> Function() action, String success) async {
      try {
        await action();
        if (context.mounted) showMessage(context, success);
      } catch (e) {
        if (context.mounted) {
          showMessage(context, e.toString(), isError: true);
        }
      }
    }

    return Scaffold(
      appBar: const HopkidAppBar(title: 'Attendance'),
      bottomNavigationBar: BottomActionBar(
        child: Row(
          children: [
            Expanded(
              child: PrimaryButton(
                label: 'Check In',
                onPressed: () => run(vm.checkIn, 'Checked in'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SecondaryButton(
                label: 'Check Out',
                onPressed: () => run(vm.checkOut, 'Checked out'),
              ),
            ),
          ],
        ),
      ),
      body: _withProfile(ref, (bundle) {
        if (bundle.attendance.isEmpty) {
          return const EmptyStateWidget(
            icon: AppIcons.calendar,
            title: 'No attendance yet',
            subtitle: 'Check in to start your first shift.',
          );
        }
        return PageBody(
          children: [
            const SectionTitle('Shift History'),
            for (final r in bundle.attendance) ...[
              AppCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const IconBadge(icon: AppIcons.calendar),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.date, style: AppTypography.label),
                          Text(
                            'In: ${r.checkIn} • Out: ${r.checkOut}',
                            style: AppTypography.caption,
                          ),
                        ],
                      ),
                    ),
                    Pill(label: r.workingHours),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        );
      }),
    );
  }
}

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const _faqs = [
    (
      'How do I receive new orders?',
      'Switch to Online on the Home tab. New order requests appear there.',
    ),
    (
      'How do I complete a delivery?',
      'Enter the customer\'s 4-digit OTP and capture at least one proof photo.',
    ),
    (
      'Where can I see my payouts?',
      'Open the Earnings tab and tap any entry under Payout History.',
    ),
  ];

  Future<void> _open(Uri uri) async {
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const HopkidAppBar(title: 'Help & Support'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionTitle('Hopkid Partner Support'),
                _contact(
                  AppIcons.phone,
                  'Helpline (24x7)',
                  '+91 1800 123 4567',
                  () => _open(Uri(scheme: 'tel', path: '+9118001234567')),
                ),
                const SizedBox(height: 10),
                _contact(
                  AppIcons.support,
                  'Email',
                  'partners@hopkid.in',
                  () =>
                      _open(Uri(scheme: 'mailto', path: 'partners@hopkid.in')),
                ),
                const SizedBox(height: 20),
                const SectionTitle('Frequently Asked Questions'),
                for (final (question, answer) in _faqs) ...[
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: ExpansionTile(
                      shape: const Border(),
                      trailing: const Icon(AppIcons.arrowDown),
                      title: Text(question, style: AppTypography.label),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      expandedAlignment: Alignment.centerLeft,
                      children: [Text(answer, style: AppTypography.caption)],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _contact(
    IconData icon,
    String title,
    String value,
    VoidCallback onTap,
  ) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          IconBadge(icon: icon),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.caption),
                Text(value, style: AppTypography.label),
              ],
            ),
          ),
          const Icon(AppIcons.chevronRight, color: AppColors.secondaryText),
        ],
      ),
    );
  }
}

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: const HopkidAppBar(title: 'Notifications'),
      body: SafeArea(
        child: _withProfile(ref, (bundle) {
          final items = bundle.notifications;
          if (items.isEmpty) {
            return const EmptyStateWidget(
              icon: AppIcons.notification,
              title: 'No notifications',
              subtitle: 'Order and earnings alerts will appear here.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, idx) {
              final n = items[idx];
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: n.isRead
                      ? AppColors.surfacePrimary
                      : AppColors.mintPastel.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconBadge(
                      icon: switch (n.type) {
                        'order' => AppIcons.box,
                        'earnings' => AppIcons.rupee,
                        _ => AppIcons.checkCircleFill,
                      },
                      background: n.isRead
                          ? AppColors.mintPastel
                          : AppColors.surfacePrimary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            n.title,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            n.body,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.secondaryText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            n.time,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        }),
      ),
    );
  }
}
