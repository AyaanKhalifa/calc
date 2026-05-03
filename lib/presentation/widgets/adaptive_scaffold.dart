import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/responsive_helper.dart';
import '../../domain/providers/app_providers.dart';

const _navItems = [
  _NavItem(icon: Icons.calculate_outlined, label: 'Standard', tooltip: 'Standard Calculator'),
  _NavItem(icon: Icons.auto_awesome_rounded, label: 'Magic', tooltip: 'Magic Mode'),
  _NavItem(icon: Icons.history_rounded, label: 'History', tooltip: 'History'),
  _NavItem(icon: Icons.swap_horiz_rounded, label: 'Convert', tooltip: 'Unit Converter'),
  _NavItem(icon: Icons.calculate_rounded, label: 'Calc', tooltip: 'Calculators'),
];

class _NavItem {
  final IconData icon;
  final String label;
  final String tooltip;
  const _NavItem({required this.icon, required this.label, required this.tooltip});
}

class AdaptiveScaffold extends ConsumerWidget {
  final List<Widget> pages;

  const AdaptiveScaffold({super.key, required this.pages});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(selectedTabProvider);
    final isWide = ResponsiveHelper.isWide(context);

    if (isWide) {
      return _DesktopLayout(pages: pages, selectedIndex: selectedIndex, ref: ref);
    }
    return _MobileLayout(pages: pages, selectedIndex: selectedIndex, ref: ref);
  }
}

// ── Desktop Sidebar Layout ────────────────────────────────────────────────────
class _DesktopLayout extends StatelessWidget {
  final List<Widget> pages;
  final int selectedIndex;
  final WidgetRef ref;

  const _DesktopLayout({
    required this.pages,
    required this.selectedIndex,
    required this.ref,
  });

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper.isDesktop(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: Row(
        children: [
          // Sidebar
          AnimatedContainer(
            duration: 300.ms,
            width: isDesktop ? 220 : 72,
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.lightCard,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 20,
                ),
              ],
            ),
            child: SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  // Logo
                  if (isDesktop) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                AppColors.magicGradientStart,
                                AppColors.magicGradientEnd,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.auto_awesome,
                              color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Magic Calc',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            AppColors.magicGradientStart,
                            AppColors.magicGradientEnd,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.auto_awesome,
                          color: Colors.white, size: 22),
                    ),
                  ],
                  const SizedBox(height: 32),
                  // Nav items
                  ...List.generate(_navItems.length, (i) {
                    final item = _navItems[i];
                    final selected = selectedIndex == i;
                    return _SidebarItem(
                      icon: item.icon,
                      label: item.label,
                      selected: selected,
                      expanded: isDesktop,
                      onTap: () =>
                          ref.read(selectedTabProvider.notifier).state = i,
                    );
                  }),
                  const Spacer(),
                  // Theme toggle
                  _SidebarItem(
                    icon: ref.watch(themeModeProvider) == ThemeMode.dark
                        ? Icons.light_mode_rounded
                        : Icons.dark_mode_rounded,
                    label: ref.watch(themeModeProvider) == ThemeMode.dark
                        ? 'Light Mode'
                        : 'Dark Mode',
                    selected: false,
                    expanded: isDesktop,
                    onTap: () =>
                        ref.read(themeModeProvider.notifier).toggle(),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          // Content
          Expanded(
            child: AnimatedSwitcher(
              duration: 250.ms,
              child: KeyedSubtree(
                key: ValueKey(selectedIndex),
                child: pages[selectedIndex],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final bool expanded;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.expanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      child: Material(
        color: selected
            ? AppColors.primary.withValues(alpha: 0.15)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding:
                EdgeInsets.symmetric(horizontal: expanded ? 14 : 8, vertical: 12),
            child: Row(
              mainAxisAlignment:
                  expanded ? MainAxisAlignment.start : MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: selected ? AppColors.primary : theme.iconTheme.color,
                  size: 22,
                ),
                if (expanded) ...[
                  const SizedBox(width: 12),
                  Text(
                    label,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight:
                          selected ? FontWeight.w600 : FontWeight.normal,
                      color: selected ? AppColors.primary : null,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Mobile Bottom Nav Layout ──────────────────────────────────────────────────
class _MobileLayout extends StatelessWidget {
  final List<Widget> pages;
  final int selectedIndex;
  final WidgetRef ref;

  const _MobileLayout({
    required this.pages,
    required this.selectedIndex,
    required this.ref,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: 250.ms,
        transitionBuilder: (child, anim) => FadeTransition(
          opacity: anim,
          child: child,
        ),
        child: KeyedSubtree(
          key: ValueKey(selectedIndex),
          child: pages[selectedIndex],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (i) =>
            ref.read(selectedTabProvider.notifier).state = i,
        destinations: _navItems
            .map(
              (item) => NavigationDestination(
                icon: Icon(item.icon),
                label: item.label,
                tooltip: item.tooltip,
              ),
            )
            .toList(),
      ),
    );
  }
}
