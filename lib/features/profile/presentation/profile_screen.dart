import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../features/profile/providers/profile_provider.dart';
import '../../auth/providers/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Premium Profile Header
          SliverToBoxAdapter(
            child: Container(
              padding: EdgeInsets.fromLTRB(AppSpacing.lg, MediaQuery.of(context).padding.top + 20, AppSpacing.lg, 40),
              decoration: const BoxDecoration(
                gradient: AppColors.emeraldMint,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
                        child: const CircleAvatar(
                          radius: 40,
                          backgroundImage: NetworkImage('https://api.dicebear.com/7.x/avataaars/png?seed=Arjun'),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.name,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 26, letterSpacing: -0.5),
                            ),
                            Text(
                              profile.phone,
                              style: TextStyle(color: Colors.white.withOpacity(0.8), fontWeight: FontWeight.w600, fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                      CircleAvatar(
                        backgroundColor: Colors.white24,
                        child: IconButton(
                          icon: const Icon(Icons.edit_rounded, color: Colors.white, size: 18),
                          onPressed: () {},
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Quick Stats
          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, -20),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.cardSurface,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 8)),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _QuickStat(label: 'Orders', value: '12', icon: Icons.shopping_bag_rounded),
                      _QuickStat(label: 'Offers', value: '08', icon: Icons.local_offer_rounded),
                      _QuickStat(label: 'Saved', value: '05', icon: Icons.favorite_rounded),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Menu Sections
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const _SectionTitle(title: 'Account Settings'),
                _ProfileTile(icon: Icons.person_outline_rounded, title: 'Personal Information', onTap: () {}),
                _ProfileTile(icon: Icons.location_on_outlined, title: 'My Addresses', onTap: () {}),
                _ProfileTile(icon: Icons.payment_rounded, title: 'Payment Methods', onTap: () {}),
                
                const SizedBox(height: 24),
                const _SectionTitle(title: 'Activity'),
                _ProfileTile(icon: Icons.history_rounded, title: 'Order History', onTap: () => context.push(AppRoutes.orders)),
                _ProfileTile(icon: Icons.favorite_border_rounded, title: 'My Wishlist', onTap: () => context.push(AppRoutes.wishlist)),
                
                const SizedBox(height: 24),
                const _SectionTitle(title: 'Support'),
                _ProfileTile(icon: Icons.help_outline_rounded, title: 'Help & FAQ', onTap: () {}),
                _ProfileTile(icon: Icons.shield_outlined, title: 'Privacy Policy', onTap: () {}),

                const SizedBox(height: 32),
                Padding(
                  padding: const EdgeInsets.only(bottom: 40),
                  child: GestureDetector(
                    onTap: () async {
                      await ref.read(authProvider.notifier).logout();
                      if (context.mounted) context.go(AppRoutes.landing);
                    },
                    child: Container(
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.danger.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Center(
                        child: Text(
                          'LOGOUT',
                          style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 1),
                        ),
                      ),
                    ),
                  ),
                ),
              ]),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
    );
  }
}

class _QuickStat extends StatelessWidget {
  const _QuickStat({required this.label, required this.value, required this.icon});
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppColors.brand, size: 20),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
        Text(label, style: const TextStyle(color: AppColors.secondaryText, fontSize: 10, fontWeight: FontWeight.w700)),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(color: AppColors.secondaryText.withOpacity(0.6), fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1.2),
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({required this.icon, required this.title, required this.onTap});
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border.withOpacity(0.5)),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.brand, size: 22),
              const SizedBox(width: 16),
              Expanded(
                child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.secondaryText),
            ],
          ),
        ),
      ),
    );
  }
}
