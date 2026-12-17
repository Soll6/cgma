import 'package:flutter/material.dart';

import '../routes.dart';
import '../screen_directory.dart';
import '../theme/tokens.dart';
import 'cgma_logo.dart';
import 'ui.dart';

class PortalNavItem {
  const PortalNavItem({required this.label, this.route, this.onTap, this.icon});

  final String label;
  final String? route;
  final VoidCallback? onTap;
  final IconData? icon;
}

/// Shared chrome for all portal screens: institutional bar, sticky-looking
/// header, page banner, scrollable body and footer. Collapses to a drawer on
/// widths below 1024px (Tailwind `lg`).
class PortalScaffold extends StatefulWidget {
  const PortalScaffold({
    super.key,
    required this.portalLabel,
    required this.body,
    this.navItems = const [],
    this.activeLabel,
    this.accountName,
    this.accountRole,
    this.onAccountTap,
    this.actions,
    this.showLogout = true,
    this.logoutLabel = 'Quitter',
    this.banner,
    this.footer,
    this.footerLeft,
    this.footerRight,
    this.topBarText,
    this.topBarHotline = 'Hotline : +241 01 76 42 10',
    this.topBarLocation = 'Libreville (UTC+1)',
    this.brandRoute = Routes.publicHome,
    this.background = CgmaColors.surface,
    this.maxBodyWidth,
    this.drawerFooter,
    this.scrollController,
    this.drawerItems = const [],
  });

  final String portalLabel;
  final Widget body;
  final List<PortalNavItem> navItems;
  final String? activeLabel;
  final String? accountName;
  final String? accountRole;
  final VoidCallback? onAccountTap;
  final List<Widget>? actions;
  final bool showLogout;
  final String logoutLabel;
  final Widget? banner;
  final Widget? footer;
  final String? footerLeft;
  final String? footerRight;
  final String? topBarText;
  final String topBarHotline;
  final String topBarLocation;
  final String brandRoute;
  final Color background;
  final double? maxBodyWidth;
  final Widget? drawerFooter;
  final ScrollController? scrollController;
  final List<PortalNavItem> drawerItems;

  @override
  State<PortalScaffold> createState() => _PortalScaffoldState();
}

class _PortalScaffoldState extends State<PortalScaffold> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _go(String? route, VoidCallback? onTap, {bool fromDrawer = false}) {
    if (fromDrawer) Navigator.of(context).pop();
    if (onTap != null) {
      onTap();
      return;
    }
    if (route == null) return;
    final current = ModalRoute.of(context)?.settings.name;
    if (route == current) return;
    Navigator.of(context).pushReplacementNamed(route);
  }

  void _logout() {
    Navigator.of(context).pushNamedAndRemoveUntil(Routes.accessPortal, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final desktop = isDesktopWidth(context);
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.banner != null) widget.banner!,
        widget.body,
        if (widget.footer != null)
          widget.footer!
        else
          PortalFooter(
            left: widget.footerLeft ?? 'Centre Gabonais de Machines Agricoles (CGMA) · ${widget.portalLabel}',
            right: widget.footerRight ?? 'Hotline +241 01 76 42 10',
          ),
      ],
    );
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: widget.background,
      drawer: _PortalDrawer(
        portalLabel: widget.portalLabel,
        navItems: [...widget.navItems, ...widget.drawerItems],
        activeLabel: widget.activeLabel,
        accountName: widget.accountName,
        accountRole: widget.accountRole,
        showLogout: widget.showLogout,
        logoutLabel: widget.logoutLabel,
        brandRoute: widget.brandRoute,
        onNavigate: (item) => _go(item.route, item.onTap, fromDrawer: true),
        onBrand: () => _go(widget.brandRoute, null, fromDrawer: true),
        onLogout: () {
          Navigator.of(context).pop();
          _logout();
        },
        footer: widget.drawerFooter,
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The institutional bar and the portal header stay pinned:
            // only the page content below scrolls.
            InstitutionalTopBar(
              text: widget.topBarText ?? 'République Gabonaise · Centre Gabonais de Machines Agricoles (CGMA)',
              hotline: widget.topBarHotline,
              location: widget.topBarLocation,
            ),
            _PortalHeader(
              portalLabel: widget.portalLabel,
              navItems: widget.navItems,
              activeLabel: widget.activeLabel,
              accountName: widget.accountName,
              accountRole: widget.accountRole,
              onAccountTap: widget.onAccountTap,
              actions: widget.actions,
              showLogout: widget.showLogout,
              logoutLabel: widget.logoutLabel,
              brandRoute: widget.brandRoute,
              desktop: desktop,
              onOpenDrawer: () => _scaffoldKey.currentState?.openDrawer(),
              onNavigate: _go,
              onLogout: _logout,
            ),
            Expanded(
              child: Scrollbar(
                controller: widget.scrollController,
                child: SingleChildScrollView(
                  controller: widget.scrollController,
                  primary: widget.scrollController == null,
                  child: content,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class InstitutionalTopBar extends StatelessWidget {
  const InstitutionalTopBar({
    super.key,
    required this.text,
    this.hotline = 'Hotline : +241 01 76 42 10',
    this.location = 'Libreville (UTC+1)',
  });

  final String text;
  final String hotline;
  final String location;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final mobile = width < 640;
    final wide = width >= 768;
    return Container(
      color: CgmaColors.primary,
      child: PageWidth(
        vertical: 6,
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.labelSm.copyWith(color: CgmaColors.onPrimary),
              ),
            ),
            const SizedBox(width: 12),
            if (wide) ...[
              Icon(Icons.call_outlined, size: 14, color: CgmaColors.onPrimary.withValues(alpha: 0.85)),
              const SizedBox(width: 4),
              Text(hotline, style: AppText.monoMd.copyWith(fontSize: 11.5, color: CgmaColors.onPrimary)),
              const SizedBox(width: 16),
              Text(
                location,
                style: AppText.labelSm.copyWith(color: CgmaColors.onPrimaryContainer, fontWeight: FontWeight.w400),
              ),
              const SizedBox(width: 12),
            ],
            Tooltip(
              message: 'Tous les écrans ($screenCount)',
              child: InkWell(
                onTap: () => showScreenIndex(context),
                borderRadius: BorderRadius.circular(4),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.grid_view_rounded, size: 14, color: CgmaColors.onPrimary.withValues(alpha: 0.9)),
                      if (!mobile) ...[
                        const SizedBox(width: 5),
                        Text('Écrans', style: AppText.labelSm.copyWith(color: CgmaColors.onPrimary, fontWeight: FontWeight.w500)),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PortalHeader extends StatelessWidget {
  const _PortalHeader({
    required this.portalLabel,
    required this.navItems,
    required this.activeLabel,
    required this.accountName,
    required this.accountRole,
    required this.onAccountTap,
    required this.actions,
    required this.showLogout,
    required this.logoutLabel,
    required this.brandRoute,
    required this.desktop,
    required this.onOpenDrawer,
    required this.onNavigate,
    required this.onLogout,
  });

  final String portalLabel;
  final List<PortalNavItem> navItems;
  final String? activeLabel;
  final String? accountName;
  final String? accountRole;
  final VoidCallback? onAccountTap;
  final List<Widget>? actions;
  final bool showLogout;
  final String logoutLabel;
  final String brandRoute;
  final bool desktop;
  final VoidCallback onOpenDrawer;
  final void Function(String? route, VoidCallback? onTap) onNavigate;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final brand = _Brand(portalLabel: portalLabel, onTap: () => onNavigate(brandRoute, null));
    final Widget trailing;
    if (!desktop) {
      trailing = IconButton(
        tooltip: 'Menu',
        onPressed: onOpenDrawer,
        icon: const Icon(Icons.menu, color: CgmaColors.onSurface),
      );
    } else {
      final items = <Widget>[];
      if (accountName != null) {
        items.add(
          InkWell(
            onTap: onAccountTap,
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(accountName!, style: AppText.labelLg.copyWith(color: CgmaColors.onSurface)),
                  if (accountRole != null)
                    Text(
                      accountRole!,
                      style: AppText.monoMd.copyWith(fontSize: 11.5, color: CgmaColors.onSurfaceVariant),
                    ),
                ],
              ),
            ),
          ),
        );
      }
      if (actions != null) {
        items.addAll(actions!);
      } else if (showLogout) {
        items.add(CgmaButton(
          label: logoutLabel,
          icon: Icons.logout,
          variant: CgmaButtonVariant.secondary,
          compact: true,
          onPressed: onLogout,
        ));
      }
      trailing = Row(mainAxisSize: MainAxisSize.min, children: _withGaps(items, 8));
    }
    return Container(
      decoration: const BoxDecoration(
        color: CgmaColors.surfaceContainerLowest,
        border: Border(bottom: BorderSide(color: CgmaColors.outlineVariant)),
      ),
      child: PageWidth(
        vertical: desktop ? 14 : 8,
        child: Row(
          children: [
            if (desktop) ...[
              Flexible(flex: 0, child: brand),
              if (navItems.isNotEmpty) ...[
                const SizedBox(width: 28),
                Expanded(
                  child: Wrap(
                    spacing: 22,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      for (final item in navItems)
                        _NavLink(
                          label: item.label,
                          active: item.label == activeLabel,
                          onTap: () => onNavigate(item.route, item.onTap),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
              ] else
                const Spacer(),
            ] else ...[
              Expanded(child: brand),
              const SizedBox(width: 4),
            ],
            trailing,
          ],
        ),
      ),
    );
  }

  List<Widget> _withGaps(List<Widget> items, double gap) {
    final out = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      if (i > 0) out.add(SizedBox(width: gap));
      out.add(items[i]);
    }
    return out;
  }
}

class _Brand extends StatelessWidget {
  const _Brand({required this.portalLabel, required this.onTap});

  final String portalLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final mobile = isMobileWidth(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CgmaLogo(size: mobile ? 34 : 42),
          const SizedBox(width: 8),
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: mobile ? 170 : 240),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'CGMA',
                    style: AppText.titleLg.copyWith(color: CgmaColors.primary, height: 1.05, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    portalLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({required this.label, required this.active, required this.onTap});

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.only(bottom: 6, top: 4),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: active ? CgmaColors.primary : Colors.transparent, width: 2),
          ),
        ),
        child: Text(
          label,
          style: AppText.labelLg.copyWith(
            color: active ? CgmaColors.primary : CgmaColors.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _PortalDrawer extends StatelessWidget {
  const _PortalDrawer({
    required this.portalLabel,
    required this.navItems,
    required this.activeLabel,
    required this.accountName,
    required this.accountRole,
    required this.showLogout,
    required this.logoutLabel,
    required this.brandRoute,
    required this.onNavigate,
    required this.onBrand,
    required this.onLogout,
    this.footer,
  });

  final String portalLabel;
  final List<PortalNavItem> navItems;
  final String? activeLabel;
  final String? accountName;
  final String? accountRole;
  final bool showLogout;
  final String logoutLabel;
  final String brandRoute;
  final ValueChanged<PortalNavItem> onNavigate;
  final VoidCallback onBrand;
  final VoidCallback onLogout;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Drawer(
      width: width < 360 ? width * 0.88 : 320,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: InkWell(
                onTap: onBrand,
                borderRadius: BorderRadius.circular(8),
                child: Row(
                  children: [
                    const CgmaLogo(size: 40),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('CGMA', style: AppText.titleLg.copyWith(color: CgmaColors.primary, fontWeight: FontWeight.w800)),
                          Text(portalLabel, style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  if (navItems.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                      child: Text('NAVIGATION', style: AppText.labelSm.copyWith(color: CgmaColors.outline, letterSpacing: 0.8, fontWeight: FontWeight.w700)),
                    ),
                  for (final item in navItems)
                    _DrawerNavTile(item: item, active: item.label == activeLabel, onTap: () => onNavigate(item)),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Divider(height: 1),
                  ),
                  if (accountName != null)
                    ListTile(
                      dense: true,
                      leading: const IconTile(Icons.person_outline, size: 36),
                      title: Text(accountName!, style: AppText.labelLg),
                      subtitle: accountRole != null ? Text(accountRole!, style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant)) : null,
                      onTap: onBrand,
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                    child: CgmaButton(
                      label: 'Tous les écrans ($screenCount)',
                      icon: Icons.grid_view_rounded,
                      variant: CgmaButtonVariant.secondary,
                      expand: true,
                      onPressed: () {
                        Navigator.of(context).pop();
                        showScreenIndex(context);
                      },
                    ),
                  ),
                  if (showLogout)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                      child: CgmaButton(
                        label: logoutLabel,
                        icon: Icons.logout,
                        variant: CgmaButtonVariant.tonal,
                        expand: true,
                        onPressed: onLogout,
                      ),
                    ),
                  if (footer != null) Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 4), child: footer),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Text(
                'Hotline +241 01 76 42 10 · Libreville (UTC+1)',
                style: AppText.labelSm.copyWith(color: CgmaColors.outline, fontWeight: FontWeight.w400),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerNavTile extends StatelessWidget {
  const _DrawerNavTile({required this.item, required this.active, required this.onTap});

  final PortalNavItem item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 1),
      child: Material(
        color: active ? CgmaColors.surfaceContainerLow : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              children: [
                Icon(item.icon ?? (active ? Icons.radio_button_checked : Icons.circle_outlined), size: 18, color: active ? CgmaColors.primary : CgmaColors.outline),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item.label,
                    style: AppText.labelLg.copyWith(color: active ? CgmaColors.primary : CgmaColors.onSurface),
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

/// Compact dark footer used by portal screens.
class PortalFooter extends StatelessWidget {
  const PortalFooter({super.key, required this.left, required this.right});

  final String left;
  final String right;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: CgmaColors.inverseSurface,
      width: double.infinity,
      child: PageWidth(
        vertical: 24,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 24,
          runSpacing: 8,
          children: [
            Text(left, style: AppText.bodyMd.copyWith(color: CgmaColors.inverseOnSurface)),
            Text(
              right,
              style: AppText.labelSm.copyWith(color: CgmaColors.inverseOnSurface.withValues(alpha: 0.75), fontWeight: FontWeight.w400),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full three-column institutional footer used on the public portal.
class PublicFooter extends StatelessWidget {
  const PublicFooter({super.key, this.onNavigate});

  /// Called with the anchor id: `disponibilite`, `tarifs` or `parcours`.
  final ValueChanged<String>? onNavigate;

  @override
  Widget build(BuildContext context) {
    final mobile = isMobileWidth(context);
    final brand = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CgmaLogo(size: 30, onDark: true),
            const SizedBox(width: 8),
            Text('CGMA Gabon', style: AppText.titleLg.copyWith(color: CgmaColors.inverseOnSurface)),
          ],
        ),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Text(
            'Centre Gabonais de Machines Agricoles — Siège national à Libreville, 9 antennes provinciales.',
            style: AppText.bodyMd.copyWith(color: CgmaColors.inverseOnSurface.withValues(alpha: 0.78)),
          ),
        ),
      ],
    );
    final links = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Transparence & Services', style: AppText.titleMd.copyWith(color: CgmaColors.inverseOnSurface)),
        const SizedBox(height: 10),
        _FooterLink('Disponibilité par province', () => onNavigate?.call('disponibilite')),
        _FooterLink('Grille tarifaire & subventions', () => onNavigate?.call('tarifs')),
        _FooterLink('Formations & certifications', () => onNavigate?.call('parcours')),
      ],
    );
    final assistance = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Assistance & Conformité', style: AppText.titleMd.copyWith(color: CgmaColors.inverseOnSurface)),
        const SizedBox(height: 10),
        _FooterText('Hotline : +241 01 76 42 10'),
        _FooterText('Traitement des réclamations ≤ 7 jours'),
        _FooterText('Conforme à la loi gabonaise n°001/2011'),
      ],
    );
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: CgmaColors.inverseSurface,
        border: Border(top: BorderSide(color: CgmaColors.outlineVariant)),
      ),
      child: PageWidth(
        vertical: 40,
        child: mobile
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [brand, const SizedBox(height: 28), links, const SizedBox(height: 28), assistance],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 5, child: brand),
                  const SizedBox(width: 32),
                  Expanded(flex: 3, child: links),
                  const SizedBox(width: 32),
                  Expanded(flex: 4, child: assistance),
                ],
              ),
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink(this.label, this.onTap);

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        onTap: onTap,
        child: Text(
          label,
          style: AppText.bodyMd.copyWith(
            color: CgmaColors.inverseOnSurface.withValues(alpha: 0.85),
            decoration: TextDecoration.underline,
            decorationColor: CgmaColors.inverseOnSurface.withValues(alpha: 0.4),
          ),
        ),
      ),
    );
  }
}

class _FooterText extends StatelessWidget {
  const _FooterText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(text, style: AppText.bodyMd.copyWith(color: CgmaColors.inverseOnSurface.withValues(alpha: 0.85))),
    );
  }
}

/// Full-width section band constrained to the 1280px content container.
class ContentSection extends StatelessWidget {
  const ContentSection({
    super.key,
    required this.child,
    this.background,
    this.topBorder = false,
    this.bottomBorder = false,
    this.vertical = 48,
    this.maxWidth = CgmaSpace.maxContentWidth,
  });

  final Widget child;
  final Color? background;
  final bool topBorder;
  final bool bottomBorder;
  final double vertical;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final mobile = isMobileWidth(context);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: background,
        border: (topBorder || bottomBorder)
            ? Border(
                top: topBorder ? const BorderSide(color: CgmaColors.outlineVariant) : BorderSide.none,
                bottom: bottomBorder ? const BorderSide(color: CgmaColors.outlineVariant) : BorderSide.none,
              )
            : null,
      ),
      child: PageWidth(
        vertical: mobile ? vertical * 0.68 : vertical,
        maxWidth: maxWidth,
        child: child,
      ),
    );
  }
}
