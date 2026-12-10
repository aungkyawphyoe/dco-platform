import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../auth/account_security_providers.dart';
import '../../../auth/presentation/widgets/auth_feedback.dart';

import 'dart:io';

import 'package:dco_mobile/core/widgets/license_delete_button.dart';

import 'package:dco_mobile/core/entities/driving_license.dart';
import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/core/theme/dco_tokens.dart';
import 'package:dco_mobile/core/widgets/dco_avatar.dart';
import 'package:dco_mobile/core/widgets/dco_button.dart';
import 'package:dco_mobile/core/widgets/dco_text_field.dart';
import 'package:dco_mobile/features/auth/presentation/session_controller.dart';
import 'package:dco_mobile/features/vehicle_sharing/providers.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

/// Profile edit form: name, contact phone, address, profile photo, driving
/// license (number and expiry), and account deletion.
class ProfileFormScreen extends ConsumerStatefulWidget {
  const ProfileFormScreen({super.key});

  @override
  ConsumerState<ProfileFormScreen> createState() => _ProfileFormScreenState();
}

class _ProfileFormScreenState extends ConsumerState<ProfileFormScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _licenseNumberController;
  late final TextEditingController _expiryDateController;
  bool _saving = false;
  bool _licenseSaving = false;
  String? _photoPath;

  @override
  void initState() {
    super.initState();
    final user = ref.read(sessionControllerProvider).valueOrNull?.user;
    final license = user?.drivingLicense;
    _nameController = TextEditingController(text: user?.displayName ?? '');
    _phoneController = TextEditingController(text: user?.contactPhone ?? '');
    _addressController = TextEditingController(text: user?.address ?? '');
    _licenseNumberController = TextEditingController(
      text: license?.licenseNumber ?? '',
    );
    _expiryDateController = TextEditingController(
      text: license?.expiryDate?.toIso8601String().split('T').first ?? '',
    );
    ref.listenManual(myDrivingLicenseProvider, (_, next) {
      next.whenData((saved) {
        _licenseNumberController.text = saved?.licenseNumber ?? '';
        _expiryDateController.text =
            saved?.expiryDate?.toIso8601String().split('T').first ?? '';
      });
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _licenseNumberController.dispose();
    _expiryDateController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
    );
    if (image != null) {
      setState(() => _photoPath = image.path);
      try {
        final repo = ref.read(profileRepositoryProvider);
        await repo.uploadPhoto(image.path);
        if (mounted) {
          final session = await ref.read(profileRepositoryProvider).get();
          ref.read(sessionControllerProvider.notifier).updateUser(session);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('$e')));
        }
      }
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final repo = ref.read(profileRepositoryProvider);
      final updated = await repo.update(
        displayName: _nameController.text.trim(),
        contactPhone: _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
        address: _addressController.text.trim().isEmpty
            ? null
            : _addressController.text.trim(),
      );
      ref.read(sessionControllerProvider.notifier).updateUser(updated);
      if (mounted) {
        final s = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(s.profileSaved)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _saveLicense() async {
    final number = _licenseNumberController.text.trim();
    final requiredFields = ref.read(driverOrganizationIdProvider) != null;
    if (requiredFields &&
        (number.isEmpty || _expiryDateController.text.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Fleet drivers must enter both license fields.'),
        ),
      );
      return;
    }
    if (number.isNotEmpty && !RegExp(r'^[A-Za-z0-9]{1,50}$').hasMatch(number)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Use up to 50 letters and numbers.')),
      );
      return;
    }
    setState(() => _licenseSaving = true);
    try {
      final repo = ref.read(licenseRepositoryProvider);
      final saved = await repo.upsertLicense(
        licenseNumber: number.isEmpty ? null : number,
        expiryDate: _expiryDateController.text.trim(),
      );

      if (mounted) {
        final user = ref.read(sessionControllerProvider).valueOrNull?.user;
        if (user != null && user.id == saved.userId) {
          ref
              .read(sessionControllerProvider.notifier)
              .updateUser(user.copyWith(drivingLicense: saved));
          ref.invalidate(userDetailProvider(user.id));
        }
        ref.invalidate(myDrivingLicenseProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.profileLicenseSaved),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      if (mounted) setState(() => _licenseSaving = false);
    }
  }

  Future<void> _pickExpiryDate() async {
    final now = DateTime.now();
    final initialDate = _expiryDateController.text.isNotEmpty
        ? DateTime.tryParse(_expiryDateController.text) ?? now
        : now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(initialDate.year < 1900 ? initialDate.year : 1900),
      lastDate: DateTime(
        initialDate.year > 2200 ? initialDate.year : 2200,
        12,
        31,
      ),
    );
    if (picked != null) {
      _expiryDateController.text = picked.toIso8601String().split('T').first;
    }
  }

  bool _deleting = false;

  Future<void> _deleteAccount() async {
    if (_deleting) return;
    final s = AppLocalizations.of(context)!;
    final userId = ref.read(sessionControllerProvider).valueOrNull?.user.id;
    if (userId == null) return;
    final session = ref.read(sessionControllerProvider.notifier);
    setState(() => _deleting = true);
    final password = TextEditingController();
    try {
      final api = ref.read(accountSecurityProvider);
      final connections = await api.connections();
      if (!mounted) return;
      final hasPassword = connections['has_password'] == true;
      final providers = connections['providers'] as List? ?? [];
      final ios = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
      final method = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(s.profileDeleteAccountTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.profileDeleteAccountBody),
                TextButton(
                  onPressed: () => launchUrl(
                    Uri.https('apps.apple.com', '/account/subscriptions'),
                  ),
                  child: const Text('App Store'),
                ),
                if (!ios)
                  TextButton(
                    onPressed: () => launchUrl(
                      Uri.https(
                        'play.google.com',
                        '/store/account/subscriptions',
                      ),
                    ),
                    child: const Text('Google Play'),
                  ),
                if (hasPassword)
                  DcoTextField(
                    label: s.profileDeleteAccountPassword,
                    controller: password,
                    obscureText: true,
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(s.cancel),
            ),
            if (hasPassword)
              TextButton(
                onPressed: () => Navigator.pop(ctx, 'password'),
                child: Text(s.delete),
              ),
            if (providers.contains('google'))
              TextButton(
                onPressed: () => Navigator.pop(ctx, 'google'),
                child: Text(s.authGoogle),
              ),
            if (ios && providers.contains('apple'))
              TextButton(
                onPressed: () => Navigator.pop(ctx, 'apple'),
                child: Text(s.authApple),
              ),
          ],
        ),
      );
      if (!mounted || method == null) return;
      final proof = method == 'password'
          ? {'password': password.text}
          : await api.authorize(method);
      if (!mounted ||
          ref.read(sessionControllerProvider).valueOrNull?.user.id != userId) {
        return;
      }
      if (method == 'password' && password.text.isEmpty) return;
      await api.request('/users/me/erase', proof);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(s.profileDeleteAccountSuccess)));
      }
      await session.signOut(discardUnsynced: true, expectedUserId: userId);
    } catch (error) {
      if (mounted) {
        final message = authFeedback(context, error);
        if (message.isNotEmpty) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(message)));
        }
      }
    } finally {
      password.dispose();
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final tokens = context.tokens;
    final user = ref.watch(sessionControllerProvider).valueOrNull?.user;
    final credential = ref.watch(myDrivingLicenseProvider);
    final license = credential.valueOrNull;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.profileTitle),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: tokens.text.accent,
                    ),
                  )
                : Text(s.save, style: TextStyle(color: tokens.text.accent)),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(tokens.space.s5),
        children: [
          Center(
            child: GestureDetector(
              onTap: _pickPhoto,
              child: Stack(
                children: [
                  if (_photoPath != null)
                    CircleAvatar(
                      radius: 50,
                      backgroundImage: FileImage(File(_photoPath!)),
                    )
                  else
                    DcoAvatar(
                      name: user?.displayName ?? user?.email ?? '?',
                      radius: 50,
                    ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: tokens.background.card,
                        shape: BoxShape.circle,
                        border: Border.all(color: tokens.border.defaultColor),
                      ),
                      child: Icon(
                        Icons.camera_alt,
                        size: 18,
                        color: tokens.icon.inactive,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: tokens.space.s2),
          Center(
            child: Text(
              s.profilePhotoTapToChange,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: tokens.text.caption),
            ),
          ),
          SizedBox(height: tokens.space.s5),
          DcoTextField(
            label: s.profileName,
            controller: _nameController,
            hint: s.profileNameHint,
          ),
          SizedBox(height: tokens.space.s3),
          DcoTextField(
            label: s.profileContactPhone,
            controller: _phoneController,
            hint: s.profileContactPhoneHint,
            keyboardType: TextInputType.phone,
          ),
          SizedBox(height: tokens.space.s3),
          DcoTextField(
            label: s.profileAddress,
            controller: _addressController,
            hint: s.profileAddressHint,
            maxLines: 2,
          ),
          SizedBox(height: tokens.space.s3),
          Container(
            padding: EdgeInsets.all(tokens.space.s3),
            decoration: BoxDecoration(
              color: tokens.background.card,
              borderRadius: BorderRadius.circular(tokens.radius.lg),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.email_outlined,
                  color: tokens.icon.inactive,
                  size: 20,
                ),
                SizedBox(width: tokens.space.s2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.email ?? '',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      Text(
                        user?.emailVerified == true
                            ? s.profileEmailVerified
                            : s.profileEmailNotVerified,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: user?.emailVerified == true
                              ? tokens.status.successFg
                              : tokens.text.caption,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: tokens.space.s3),
          if (user?.createdAt != null)
            Text(
              '${s.profileMemberSince} ${DateFormat.yMMMd().format(DateTime.parse(user!.createdAt!))}',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: tokens.text.caption),
            ),
          SizedBox(height: tokens.space.s5),
          if (credential.hasError)
            TextButton(
              onPressed: () => ref.invalidate(myDrivingLicenseProvider),
              child: const Text('Retry loading license details'),
            )
          else if (credential.isLoading)
            const LinearProgressIndicator()
          else
            _DrivingLicenseSection(
              license: license,
              requiredFields: ref.watch(driverOrganizationIdProvider) != null,
              tokens: tokens,
              numberController: _licenseNumberController,
              expiryController: _expiryDateController,
              onPickExpiry: _pickExpiryDate,
              onSaveLicense: _saveLicense,
              saving: _licenseSaving,
            ),
          if (license != null &&
              ref.watch(driverOrganizationIdProvider) == null)
            LicenseDeleteButton(
              onDeleted: () {
                ref.invalidate(myDrivingLicenseProvider);
                _licenseNumberController.clear();
                _expiryDateController.clear();
              },
            ),
          SizedBox(height: tokens.space.s7),
          DcoButton(
            label: s.profileDeleteAccount,
            variant: DcoButtonVariant.destructive,
            onPressed: _deleting ? null : _deleteAccount,
          ),
          SizedBox(height: tokens.space.s5),
        ],
      ),
    );
  }
}

class _DrivingLicenseSection extends StatelessWidget {
  const _DrivingLicenseSection({
    required this.license,
    required this.requiredFields,
    required this.tokens,
    required this.numberController,
    required this.expiryController,
    required this.onPickExpiry,
    required this.onSaveLicense,
    required this.saving,
  });

  final DrivingLicense? license;
  final bool requiredFields;
  final DcoTokens tokens;
  final TextEditingController numberController;
  final TextEditingController expiryController;
  final VoidCallback onPickExpiry;
  final VoidCallback onSaveLicense;
  final bool saving;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;

    return Container(
      padding: EdgeInsets.all(tokens.space.s4),
      decoration: BoxDecoration(
        color: tokens.background.card,
        borderRadius: BorderRadius.circular(tokens.radius.md),
        border: Border.all(color: tokens.border.defaultColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.profileLicenseSection,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SizedBox(height: tokens.space.s3),
          SizedBox(height: tokens.space.s3),
          DcoTextField(
            label: s.profileLicenseNumber,
            controller: numberController,
            hint: s.profileLicenseNumberHint,
          ),
          SizedBox(height: tokens.space.s3),
          DcoTextField(
            label: requiredFields
                ? s.profileLicenseExpiry
                : '${s.profileLicenseExpiry} (${s.optional})',
            controller: expiryController,
            hint: s.profileLicenseExpiryHint,
            readOnly: true,
            onTap: onPickExpiry,
            suffix: IconButton(
              tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
              icon: const Icon(Icons.clear),
              onPressed: expiryController.clear,
            ),
          ),
          if (license?.expiryDate != null) ...[
            SizedBox(height: tokens.space.s3),
            _LicenseStatusBadge(status: license!.status, tokens: tokens),
          ],
          SizedBox(height: license != null ? tokens.space.s4 : tokens.space.s3),
          DcoButton(
            label: s.profileLicenseSave,
            loading: saving,
            onPressed: onSaveLicense,
          ),
        ],
      ),
    );
  }
}

class _LicenseStatusBadge extends StatelessWidget {
  const _LicenseStatusBadge({required this.status, required this.tokens});

  final LicenseStatus status;
  final DcoTokens tokens;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    Color color;
    IconData icon;
    String label;

    switch (status) {
      case LicenseStatus.valid:
        color = tokens.status.successFg;
        icon = Icons.check_circle;
        label = s.userDetailLicenseValid;
        break;
      case LicenseStatus.expiringSoon:
        color = tokens.status.warningFg;
        icon = Icons.schedule;
        label = s.userDetailLicenseExpiringSoon;
        break;
      case LicenseStatus.expired:
        color = tokens.status.dangerFg;
        icon = Icons.cancel;
        label = s.userDetailLicenseExpired;
        break;
      case LicenseStatus.none:
        color = tokens.text.tertiary;
        icon = Icons.help;
        label = s.userDetailLicenseNone;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: tokens.space.s3, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(tokens.radius.md),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
