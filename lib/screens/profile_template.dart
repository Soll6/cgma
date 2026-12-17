import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

export '../theme/tokens.dart' show CgmaColors;
export '../widgets/ui.dart' show CgmaBadgeTone, CgmaButtonVariant;

/// Navigation entry used by [ProfileConfig.portalNav] and [ProfileConfig.drawerItems].
class ProfileNavEntry {
  const ProfileNavEntry(this.label, this.route, {this.icon});

  final String label;
  final String route;
  final IconData? icon;
}

/// Call-to-action rendered inside a profile. Navigates to [route] when set,
/// otherwise shows [message] as a snackbar.
class ProfileAction {
  const ProfileAction({
    required this.label,
    this.icon,
    this.variant = CgmaButtonVariant.primary,
    this.route,
    this.arguments,
    this.message,
  }) : assert(route != null || message != null, 'A profile action needs a route or a message.');

  final String label;
  final IconData? icon;
  final CgmaButtonVariant variant;
  final String? route;
  final Object? arguments;
  final String? message;
}

/// KPI displayed in the profile banner.
class ProfileStat {
  const ProfileStat({
    required this.label,
    required this.value,
    this.footnote,
    this.icon,
    this.badge,
    this.badgeTone = CgmaBadgeTone.neutral,
    this.valueColor,
  });

  final String label;
  final String value;
  final String? footnote;
  final IconData? icon;
  final String? badge;
  final CgmaBadgeTone badgeTone;
  final Color? valueColor;
}

/// Key/value row used in identity and role-specific sections.
class ProfileRow {
  const ProfileRow(this.label, this.value);

  final String label;
  final String value;
}

/// Permission line rendered as label + status badge.
class ProfilePermission {
  const ProfilePermission(this.label, this.badge, {required this.tone, this.icon});

  final String label;
  final String badge;
  final CgmaBadgeTone tone;
  final IconData? icon;
}

/// Structured content block shown in the main column.
class ProfileSection {
  const ProfileSection({
    required this.title,
    this.subtitle,
    this.icon,
    this.rows = const [],
    this.tags = const [],
    this.note,
    this.noteTitle,
    this.noteTone = CgmaBadgeTone.info,
    this.noteIcon = Icons.info_outline,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final List<ProfileRow> rows;
  final List<String> tags;
  final String? note;
  final String? noteTitle;
  final CgmaBadgeTone noteTone;
  final IconData noteIcon;
}

/// Security / MFA / session line shown in the side column.
class ProfileStatusItem {
  const ProfileStatusItem({
    required this.label,
    required this.value,
    this.tone,
    this.icon,
    this.isBadge = true,
  });

  final String label;
  final String value;
  final CgmaBadgeTone? tone;
  final IconData? icon;
  final bool isBadge;
}

/// Everything a role profile page needs to render. Each `profile_*.dart`
/// screen supplies one const instance of this configuration.
class ProfileConfig {
  const ProfileConfig({
    required this.portalLabel,
    this.compactPortalLabel,
    required this.activeLabel,
    required this.accountName,
    required this.accountRole,
    required this.initials,
    required this.roleTitle,
    required this.roleSubtitle,
    required this.roleBadge,
    this.roleBadgeTone = CgmaBadgeTone.success,
    this.avatarIcon,
    this.avatarBackground = CgmaColors.primary,
    this.avatarForeground = CgmaColors.onPrimary,
    required this.topBarText,
    this.scopeTag,
    this.bannerActions = const [],
    this.stats = const [],
    required this.homeRoute,
    required this.accountRoute,
    this.homeLabel = 'Tableau de bord',
    this.portalNav = const [],
    this.drawerItems = const [],
    this.showLogout = true,
    required this.identityTitle,
    this.identitySubtitle,
    this.identityRows = const [],
    this.identityTags = const [],
    required this.permissionsTitle,
    this.permissionsSubtitle,
    required this.permissions,
    this.permissionLinks = const [],
    this.sections = const [],
    required this.securityTitle,
    this.securityDescription,
    this.securityIcon = Icons.shield_outlined,
    this.securityItems = const [],
    required this.securityNotes,
    this.securityNotesTitle = 'Bonnes pratiques',
    this.securityAction,
    this.footerLeft,
    this.footerRight,
  });

  /// Portal label shown in the header brand block and default footer.
  final String portalLabel;

  /// Short header label used on narrow phones (< 520 px) where the portal
  /// shell brand block only has ~98 px for its subtitle.
  final String? compactPortalLabel;

  /// Label of the active nav entry (e.g. `Mon profil`).
  final String activeLabel;

  /// Account name shown in the desktop header.
  final String accountName;

  /// Account role shown under the account name in the header.
  final String accountRole;

  /// Initials drawn inside the banner avatar circle.
  final String initials;

  /// Optional icon used instead of initials (anonymous visitor).
  final IconData? avatarIcon;

  final Color avatarBackground;
  final Color avatarForeground;

  /// Full name + organisation line (h1 of the outline).
  final String roleTitle;

  /// Contact / scope line under the role title.
  final String roleSubtitle;

  /// Main status badge next to the role title.
  final String roleBadge;
  final CgmaBadgeTone roleBadgeTone;

  /// Institutional top bar text (left side).
  final String topBarText;

  /// Reference tag shown in the banner eyebrow (matricule, n° coop, seuil...).
  final String? scopeTag;

  /// Primary / secondary actions shown on the identity banner card.
  final List<ProfileAction> bannerActions;

  /// Four KPI cards in the banner.
  final List<ProfileStat> stats;

  /// Route of the role's dashboard (header back button + quick links).
  final String homeRoute;

  /// Route of this profile page (active `Mon profil` entry).
  final String accountRoute;

  /// Label of the header button returning to the role dashboard.
  final String homeLabel;

  /// Real nav entries of the role's portal.
  final List<ProfileNavEntry> portalNav;

  /// Extra drawer-only entries (e.g. Espace Pro for visitors).
  final List<ProfileNavEntry> drawerItems;

  /// Whether the portal shell shows the logout entry.
  final bool showLogout;

  /// Identity card in the main column.
  final String identityTitle;
  final String? identitySubtitle;
  final List<ProfileRow> identityRows;
  final List<String> identityTags;

  /// Permissions matrix card.
  final String permissionsTitle;
  final String? permissionsSubtitle;
  final List<ProfilePermission> permissions;
  final List<ProfileAction> permissionLinks;

  /// Role-specific structured blocks.
  final List<ProfileSection> sections;

  /// Security / MFA / session card in the side column.
  final String securityTitle;
  final String? securityDescription;
  final IconData securityIcon;
  final List<ProfileStatusItem> securityItems;
  final List<String> securityNotes;
  final String securityNotesTitle;
  final ProfileAction? securityAction;

  final String? footerLeft;
  final String? footerRight;
}

/// Shared `Mon profil / Profil rôle` template used by the 8 role profiles.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.config});

  final ProfileConfig config;

  void _runAction(BuildContext context, ProfileAction action) {
    final route = action.route;
    if (route != null) {
      Navigator.of(context).pushReplacementNamed(route, arguments: action.arguments);
      return;
    }
    final message = action.message;
    if (message != null) showCgmaMessage(context, message);
  }

  void _goHome(BuildContext context) {
    final current = ModalRoute.of(context)?.settings.name;
    if (current == config.homeRoute) return;
    Navigator.of(context).pushReplacementNamed(config.homeRoute);
  }

  @override
  Widget build(BuildContext context) {
    final navItems = <PortalNavItem>[
      for (final entry in config.portalNav)
        PortalNavItem(label: entry.label, route: entry.route, icon: entry.icon),
      PortalNavItem(label: config.activeLabel, route: config.accountRoute, icon: Icons.person_outline),
    ];
    final screenWidth = MediaQuery.sizeOf(context).width;
    final portalLabel = screenWidth < 520 ? (config.compactPortalLabel ?? config.portalLabel) : config.portalLabel;
    return PortalScaffold(
      portalLabel: portalLabel,
      navItems: navItems,
      activeLabel: config.activeLabel,
      accountName: config.accountName,
      accountRole: config.accountRole,
      showLogout: config.showLogout,
      topBarText: config.topBarText,
      drawerItems: [
        for (final entry in config.drawerItems)
          PortalNavItem(label: entry.label, route: entry.route, icon: entry.icon),
      ],
      actions: [
        CgmaButton(
          label: config.homeLabel,
          icon: Icons.arrow_back,
          variant: CgmaButtonVariant.secondary,
          compact: true,
          onPressed: () => _goHome(context),
        ),
      ],
      banner: _buildBanner(context),
      body: _buildBody(context),
      footerLeft: config.footerLeft,
      footerRight: config.footerRight,
    );
  }

  // ---------------------------------------------------------------------------
  // Banner: role identity + KPI row.
  // ---------------------------------------------------------------------------

  Widget _buildBanner(BuildContext context) {
    final mobile = isMobileWidth(context);
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: CgmaColors.surfaceContainerLow,
        border: Border(bottom: BorderSide(color: CgmaColors.outlineVariant)),
      ),
      child: PageWidth(
        vertical: mobile ? 24 : 32,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                BannerEyebrow(config.portalLabel, icon: Icons.badge_outlined),
                if (config.scopeTag != null)
                  CgmaBadge(config.scopeTag!, tone: CgmaBadgeTone.outline, icon: Icons.tag),
              ],
            ),
            const SizedBox(height: 16),
            _buildIdentityBanner(context),
            if (config.stats.isNotEmpty) ...[
              const SizedBox(height: 20),
              ResponsiveGrid(
                columns: 4,
                tabletColumns: 2,
                mobileColumns: 1,
                spacing: 16,
                runSpacing: 16,
                children: [
                  for (final stat in config.stats)
                    KpiCard(
                      label: stat.label,
                      value: stat.value,
                      footnote: stat.footnote,
                      icon: stat.icon,
                      badge: stat.badge,
                      badgeTone: stat.badgeTone,
                      valueColor: stat.valueColor,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildIdentityBanner(BuildContext context) {
    return CgmaCard(
      radius: CgmaRadius.lg,
      padding: const EdgeInsets.all(20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stacked = constraints.maxWidth < 820;
          final info = _identityInfo(context);
          if (stacked) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _avatar(56),
                    const SizedBox(width: 12),
                    Expanded(child: info),
                  ],
                ),
                if (config.bannerActions.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  for (var i = 0; i < config.bannerActions.length; i++) ...[
                    if (i > 0) const SizedBox(height: 8),
                    _actionButton(context, config.bannerActions[i], expand: true),
                  ],
                ],
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _avatar(68),
              const SizedBox(width: 20),
              Expanded(child: info),
              if (config.bannerActions.isNotEmpty) ...[
                const SizedBox(width: 24),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 300),
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final action in config.bannerActions) _actionButton(context, action),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _avatar(double size) {
    final icon = config.avatarIcon;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: config.avatarBackground, shape: BoxShape.circle),
      child: icon != null
          ? Icon(icon, size: size * 0.46, color: config.avatarForeground)
          : Text(
              config.initials,
              style: AppText.headlineMd.copyWith(color: config.avatarForeground, fontWeight: FontWeight.w800),
            ),
    );
  }

  Widget _identityInfo(BuildContext context) {
    final mobile = isMobileWidth(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(config.roleTitle, style: mobile ? AppText.headlineLgMobile : AppText.headlineLg),
        const SizedBox(height: 8),
        CgmaBadge(config.roleBadge, tone: config.roleBadgeTone),
        const SizedBox(height: 8),
        Text(
          config.roleSubtitle,
          style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant, height: 1.45),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Body: main column (identity, permissions, role sections) + side column.
  // ---------------------------------------------------------------------------

  Widget _buildBody(BuildContext context) {
    final twoColumns = isDesktopWidth(context);
    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildIdentityCard(context),
        const SizedBox(height: 20),
        _buildPermissionsCard(context),
        for (final section in config.sections) ...[
          const SizedBox(height: 20),
          _buildSectionCard(context, section),
        ],
      ],
    );
    final right = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSecurityCard(context),
        const SizedBox(height: 20),
        _buildQuickLinksCard(context),
      ],
    );
    return ContentSection(
      vertical: 32,
      child: twoColumns
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 7, child: left),
                const SizedBox(width: 24),
                Expanded(flex: 5, child: right),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [left, const SizedBox(height: 20), right],
            ),
    );
  }

  double _cardPadding(BuildContext context) => isMobileWidth(context) ? 18 : 24;

  Widget _cardHeader(String title, {String? subtitle, IconData? icon}) {
    final header = SectionHeader(title: title, subtitle: subtitle, titleStyle: AppText.titleLg);
    if (icon == null) return header;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconTile(
          icon,
          size: 40,
          background: CgmaColors.primaryContainer.withValues(alpha: 0.12),
          color: CgmaColors.primary,
        ),
        const SizedBox(width: 12),
        Expanded(child: header),
      ],
    );
  }

  Widget _buildIdentityCard(BuildContext context) {
    return CgmaCard(
      padding: EdgeInsets.all(_cardPadding(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(config.identityTitle, subtitle: config.identitySubtitle, icon: Icons.badge_outlined),
          const SizedBox(height: 10),
          for (final row in config.identityRows)
            DetailRow(label: row.label, value: row.value, padding: const EdgeInsets.symmetric(vertical: 7)),
          if (config.identityTags.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final tag in config.identityTags) _tagChip(tag)],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPermissionsCard(BuildContext context) {
    return CgmaCard(
      padding: EdgeInsets.all(_cardPadding(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _cardHeader(
            config.permissionsTitle,
            subtitle: config.permissionsSubtitle,
            icon: Icons.verified_user_outlined,
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < config.permissions.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            _permissionTile(config.permissions[i]),
          ],
          if (config.permissionLinks.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final link in config.permissionLinks) _actionButton(context, link, compact: true),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _permissionTile(ProfilePermission permission) {
    final visual = _permissionVisual(permission.tone);
    final leading = Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: visual.$2.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Icon(permission.icon ?? visual.$1, size: 16, color: visual.$2),
    );
    final badge = CgmaBadge(permission.badge, tone: permission.tone);
    final labelText = Text(
      permission.label,
      style: AppText.bodyMd.copyWith(color: CgmaColors.onSurface, fontWeight: FontWeight.w500),
    );
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: CgmaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(CgmaRadius.base),
        border: Border.all(color: CgmaColors.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 380) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [leading, const SizedBox(width: 10), Expanded(child: labelText)],
                ),
                const SizedBox(height: 8),
                Padding(padding: const EdgeInsets.only(left: 38), child: badge),
              ],
            );
          }
          return Row(
            children: [
              leading,
              const SizedBox(width: 10),
              Expanded(child: labelText),
              const SizedBox(width: 12),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.45),
                child: badge,
              ),
            ],
          );
        },
      ),
    );
  }

  (IconData, Color) _permissionVisual(CgmaBadgeTone tone) {
    switch (tone) {
      case CgmaBadgeTone.success:
        return (Icons.check_circle_outline, CgmaColors.success);
      case CgmaBadgeTone.danger:
        return (Icons.block, CgmaColors.error);
      case CgmaBadgeTone.warning:
        return (Icons.warning_amber_rounded, CgmaColors.warning);
      case CgmaBadgeTone.info:
        return (Icons.info_outline, CgmaColors.info);
      case CgmaBadgeTone.secondary:
        return (Icons.verified_outlined, CgmaColors.secondary);
      case CgmaBadgeTone.primary:
        return (Icons.key_outlined, CgmaColors.primary);
      case CgmaBadgeTone.teal:
        return (Icons.visibility_outlined, CgmaColors.teal);
      case CgmaBadgeTone.plum:
        return (Icons.lock_outline, CgmaColors.plum);
      case CgmaBadgeTone.dark:
        return (Icons.shield_outlined, CgmaColors.inverseSurface);
      case CgmaBadgeTone.outline:
      case CgmaBadgeTone.neutral:
        return (Icons.visibility_off_outlined, CgmaColors.onSurfaceVariant);
    }
  }

  Widget _buildSectionCard(BuildContext context, ProfileSection section) {
    return CgmaCard(
      padding: EdgeInsets.all(_cardPadding(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _cardHeader(section.title, subtitle: section.subtitle, icon: section.icon),
          if (section.rows.isNotEmpty) ...[
            const SizedBox(height: 8),
            for (final row in section.rows)
              DetailRow(label: row.label, value: row.value, padding: const EdgeInsets.symmetric(vertical: 7)),
          ],
          if (section.tags.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final tag in section.tags) _tagChip(tag)],
            ),
          ],
          if (section.note != null) ...[
            const SizedBox(height: 14),
            CgmaCallout(
              icon: section.noteIcon,
              tone: section.noteTone,
              title: section.noteTitle,
              child: Text(section.note!),
            ),
          ],
        ],
      ),
    );
  }

  Widget _tagChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: CgmaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: CgmaColors.outlineVariant),
      ),
      child: Text(
        label,
        style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w500),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Side column: security summary + quick links.
  // ---------------------------------------------------------------------------

  Widget _buildSecurityCard(BuildContext context) {
    final action = config.securityAction;
    return CgmaCard(
      padding: EdgeInsets.all(_cardPadding(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _cardHeader(config.securityTitle, icon: config.securityIcon),
          if (config.securityDescription != null) ...[
            const SizedBox(height: 10),
            Text(
              config.securityDescription!,
              style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
            ),
          ],
          if (config.securityItems.isNotEmpty) ...[
            const SizedBox(height: 12),
            for (final item in config.securityItems) _securityItem(item),
          ],
          if (config.securityNotes.isNotEmpty) ...[
            const SizedBox(height: 16),
            CgmaCallout(
              icon: Icons.verified_user_outlined,
              tone: CgmaBadgeTone.info,
              title: config.securityNotesTitle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < config.securityNotes.length; i++) ...[
                    if (i > 0) const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('•  '),
                        Expanded(child: Text(config.securityNotes[i])),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (action != null) ...[
            const SizedBox(height: 16),
            _actionButton(context, action, expand: true),
          ],
        ],
      ),
    );
  }

  Widget _securityItem(ProfileStatusItem item) {
    final Widget value;
    if (item.isBadge && item.tone != null) {
      value = CgmaBadge(item.value, tone: item.tone!);
    } else {
      value = Text(
        item.value,
        style: AppText.monoMd.copyWith(color: CgmaColors.onSurface, fontWeight: FontWeight.w600),
      );
    }
    final label = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (item.icon != null) ...[
          Icon(item.icon, size: 18, color: CgmaColors.onSurfaceVariant),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(item.label, style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant)),
        ),
      ],
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: CgmaColors.outlineVariant.withValues(alpha: 0.6))),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 360) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [label, const SizedBox(height: 8), value],
            );
          }
          return Row(
            children: [
              Expanded(flex: 5, child: label),
              const SizedBox(width: 12),
              Flexible(
                flex: 4,
                child: Align(alignment: Alignment.centerRight, child: value),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildQuickLinksCard(BuildContext context) {
    return CgmaCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
            child: _cardHeader('Accès rapides', subtitle: 'Portail et navigation du rôle', icon: Icons.link),
          ),
          const Divider(height: 1),
          for (final entry in config.portalNav) ...[
            _quickLinkTile(context, entry),
            const Divider(height: 1),
          ],
          _quickLinkTile(
            context,
            ProfileNavEntry(config.activeLabel, config.accountRoute, icon: Icons.person_outline),
            active: true,
          ),
        ],
      ),
    );
  }

  Widget _quickLinkTile(BuildContext context, ProfileNavEntry entry, {bool active = false}) {
    return Material(
      color: active ? CgmaColors.surfaceContainerLow : CgmaColors.surfaceContainerLowest,
      child: InkWell(
        onTap: () {
          if (active) return;
          final current = ModalRoute.of(context)?.settings.name;
          if (entry.route == current) return;
          Navigator.of(context).pushReplacementNamed(entry.route);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          child: Row(
            children: [
              IconTile(
                entry.icon ?? Icons.dashboard_outlined,
                size: 34,
                background: active ? CgmaColors.primary : CgmaColors.surfaceContainer,
                color: active ? CgmaColors.onPrimary : CgmaColors.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  entry.label,
                  style: AppText.labelLg.copyWith(color: active ? CgmaColors.primary : CgmaColors.onSurface),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              if (active)
                const CgmaBadge('Actif', tone: CgmaBadgeTone.success)
              else
                const Icon(Icons.chevron_right, size: 18, color: CgmaColors.outline),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionButton(BuildContext context, ProfileAction action, {bool expand = false, bool compact = false}) {
    return CgmaButton(
      label: action.label,
      icon: action.icon,
      variant: action.variant,
      expand: expand,
      compact: compact,
      onPressed: () => _runAction(context, action),
    );
  }
}
