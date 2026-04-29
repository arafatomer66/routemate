import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/profile_controller.dart';
import '../../../config/app_routes.dart';
import '../../../core/constants/app_colors.dart';
import '../../verification/views/add_vehicle_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(ProfileController());

    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: Obx(() {
        if (c.isLoading.value && c.me.value == null) {
          return const Center(child: CircularProgressIndicator());
        }
        final me = c.me.value;
        if (me == null) {
          return const Center(child: Text('Could not load profile.'));
        }
        final verified = me['verificationStatus'] == 'approved';
        final ratingAvg = (me['ratingAvg'] as num?)?.toDouble() ?? 0;
        final ratingCount = me['ratingCount'] as int? ?? 0;

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: AppColors.surfaceMuted,
                  backgroundImage: me['photoUrl'] != null
                      ? NetworkImage(me['photoUrl'])
                      : null,
                  child: me['photoUrl'] == null
                      ? const Icon(Icons.person,
                          color: AppColors.textPrimary, size: 36)
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Flexible(
                          child: Text(me['name'] ?? me['phone'],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 22, fontWeight: FontWeight.w700)),
                        ),
                        if (verified) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.verified,
                              size: 18, color: AppColors.accent),
                        ],
                      ]),
                      const SizedBox(height: 2),
                      Row(children: [
                        const Icon(Icons.star,
                            size: 14, color: AppColors.textPrimary),
                        const SizedBox(width: 3),
                        Text(
                          ratingCount == 0
                              ? 'New'
                              : '${ratingAvg.toStringAsFixed(2)}  ($ratingCount ratings)',
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.textSecondary),
                        ),
                      ]),
                    ],
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 12),
            _statusBanner(me['verificationStatus'] as String?),
            const SizedBox(height: 24),
            _sectionLabel('Account'),
            _menuGroup([
              _MenuItem(
                icon: Icons.verified_user_outlined,
                title: 'Verification',
                trailing: _statusPill(me['verificationStatus']),
                onTap: () => Get.toNamed(Routes.verification),
              ),
              _MenuItem(
                icon: Icons.directions_car_outlined,
                title: 'Vehicles',
                onTap: () => Get.to(() => const AddVehicleScreen()),
              ),
              _MenuItem(
                icon: Icons.person_outline,
                title: 'Name',
                subtitle: me['name'] ?? 'Add your name',
                onTap: () => _editName(context, c, me['name'] ?? ''),
              ),
              _MenuItem(
                icon: Icons.transgender_outlined,
                title: 'Gender',
                subtitle: me['gender'] ?? 'Not set',
                onTap: () => _pickGender(context, c),
              ),
            ]),
            const SizedBox(height: 24),
            _sectionLabel('Support'),
            _menuGroup([
              _MenuItem(
                  icon: Icons.help_outline,
                  title: 'Help center',
                  onTap: () {}),
              _MenuItem(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy & terms',
                  onTap: () {}),
            ]),
            const SizedBox(height: 32),
            OutlinedButton.icon(
              onPressed: c.logout,
              icon: const Icon(Icons.logout, size: 18),
              label: const Text('Log out'),
            ),
          ],
        );
      }),
    );
  }

  Widget _statusBanner(String? status) {
    if (status == 'approved') return const SizedBox.shrink();
    final isPending = status == 'pending';
    final color = isPending ? AppColors.warning : AppColors.danger;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(isPending ? Icons.schedule : Icons.warning_amber, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPending ? 'Verification in review' : 'Get verified',
                  style: TextStyle(
                      color: color, fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  isPending
                      ? 'We\'re reviewing your documents. This usually takes a few hours.'
                      : 'Verify your NID and vehicle to post routes and request rides.',
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 12, height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusPill(dynamic status) {
    final s = status?.toString() ?? 'unverified';
    final color = switch (s) {
      'approved' => AppColors.success,
      'pending' => AppColors.warning,
      'rejected' => AppColors.danger,
      _ => AppColors.textTertiary,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(s,
          style: TextStyle(
              color: color, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }

  Widget _sectionLabel(String text) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(
          text.toUpperCase(),
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textTertiary,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.0,
          ),
        ),
      );

  Widget _menuGroup(List<_MenuItem> items) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            items[i],
            if (i != items.length - 1)
              const Divider(
                  height: 1, indent: 56, color: AppColors.border, thickness: 0.6),
          ],
        ],
      ),
    );
  }

  Future<void> _editName(
      BuildContext context, ProfileController c, String initial) async {
    final controller = TextEditingController(text: initial);
    await Get.dialog(AlertDialog(
      title: const Text('Your name'),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Full name')),
      actions: [
        TextButton(onPressed: Get.back, child: const Text('Cancel')),
        FilledButton(
            onPressed: () async {
              await c.updateName(controller.text);
              Get.back();
            },
            child: const Text('Save')),
      ],
    ));
  }

  Future<void> _pickGender(BuildContext context, ProfileController c) async {
    await Get.bottomSheet(
      SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Text('Gender',
                  style:
                      TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            ),
            for (final g in const ['male', 'female', 'other', 'undisclosed'])
              ListTile(
                title: Text(g[0].toUpperCase() + g.substring(1)),
                onTap: () async {
                  await c.updateGender(g);
                  Get.back();
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Row(
          children: [
            Icon(icon, size: 22, color: AppColors.textPrimary),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 13)),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              trailing!,
              const SizedBox(width: 8),
            ],
            const Icon(Icons.chevron_right,
                color: AppColors.textTertiary, size: 22),
          ],
        ),
      ),
    );
  }
}
