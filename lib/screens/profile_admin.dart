import 'package:flutter/material.dart';

import '../routes.dart';
import 'profile_template.dart';

class ProfileAdminScreen extends StatelessWidget {
  const ProfileAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProfileScreen(config: _config);
  }
}

const _config = ProfileConfig(
  portalLabel: 'Profil Administrateur Système',
  compactPortalLabel: 'Profil Admin',
  activeLabel: 'Mon profil',
  accountName: 'Kévin Mbourou',
  accountRole: 'Administrateur Système',
  initials: 'KM',
  roleTitle: 'Kévin Mbourou · Administrateur Système',
  roleSubtitle:
      'NOC Siège Libreville · k.mbourou@cgma.ga · Administration RBAC (8 rôles), infrastructure et référentiels',
  roleBadge: 'Privilèges NOC · Clé matérielle',
  roleBadgeTone: CgmaBadgeTone.success,
  topBarText: 'CGMA · Administration Système & Infrastructure · NOC Siège · 9/9 nœuds actifs · Uptime 99,97 %',
  scopeTag: '9/9 nœuds actifs · Uptime 99,97 %',
  homeRoute: Routes.adminHome,
  accountRoute: Routes.profileAdmin,
  homeLabel: 'Supervision NOC',
  portalNav: [
    ProfileNavEntry('Supervision NOC', Routes.adminHome, icon: Icons.dns_outlined),
    ProfileNavEntry('Utilisateurs & rôles', Routes.adminUsers, icon: Icons.group_outlined),
    ProfileNavEntry('Référentiels', Routes.adminReferentiels, icon: Icons.tune),
    ProfileNavEntry('Parc & catalogue', Routes.adminParc, icon: Icons.agriculture_outlined),
    ProfileNavEntry('Formations', Routes.adminFormations, icon: Icons.school_outlined),
    ProfileNavEntry('Notifications', Routes.adminNotifications, icon: Icons.campaign_outlined),
    ProfileNavEntry('Parcelles & membres', Routes.adminParcelles, icon: Icons.map_outlined),
    ProfileNavEntry('Subventions', Routes.adminSubventions, icon: Icons.account_balance_outlined),
    ProfileNavEntry('Fournisseurs & pièces', Routes.adminFournisseurs, icon: Icons.local_shipping_outlined),
  ],
  bannerActions: [
    ProfileAction(
      label: 'Utilisateurs & Rôles',
      icon: Icons.admin_panel_settings_outlined,
      route: Routes.adminUsers,
    ),
    ProfileAction(
      label: 'Référentiels',
      icon: Icons.tune,
      variant: CgmaButtonVariant.secondary,
      route: Routes.adminReferentiels,
    ),
  ],
  stats: [
    ProfileStat(
      label: 'Comptes gérés',
      value: '184',
      footnote: 'Couverture MFA : 96,2 %',
      icon: Icons.group_outlined,
    ),
    ProfileStat(
      label: 'Version référentiel',
      value: 'v2026.4',
      footnote: '9 antennes synchronisées',
      icon: Icons.tune,
    ),
    ProfileStat(
      label: 'Alertes sécurité 24h',
      value: '2 critiques',
      footnote: 'IP & 403 bloqués auto',
      icon: Icons.security_outlined,
      valueColor: CgmaColors.error,
    ),
    ProfileStat(
      label: 'Jetons API actifs',
      value: '2 clés',
      footnote: 'Rotation : 30 jours',
      icon: Icons.vpn_key_outlined,
    ),
  ],
  identityTitle: 'Identité & périmètre technique',
  identitySubtitle: 'Administration système et infrastructure du NOC Siège (Libreville).',
  identityRows: [
    ProfileRow('Profil', 'Administrateur Système'),
    ProfileRow('Site', 'NOC Siège Libreville'),
    ProfileRow('E-mail', 'k.mbourou@cgma.ga'),
    ProfileRow('Périmètre', 'RBAC (8 rôles), infrastructure et référentiels'),
    ProfileRow('Privilèges', 'NOC · Clé matérielle'),
    ProfileRow('Infrastructure', '9/9 nœuds actifs · Uptime 99,97 %'),
  ],
  identityTags: ['RBAC · 8 rôles', 'Clé matérielle FIDO2', '9/9 nœuds actifs', 'Uptime 99,97 %'],
  permissionsTitle: 'Périmètre technique & Séparation métier',
  permissions: [
    ProfilePermission(
      'Gestion RBAC, politiques MFA, monitoring serveurs & référentiels',
      'Autorisé',
      tone: CgmaBadgeTone.success,
    ),
    ProfilePermission(
      "Validation financière d'achats, caisse ou modification de l'audit SHA-256",
      'Interdit §4.4',
      tone: CgmaBadgeTone.danger,
    ),
  ],
  sections: [
    ProfileSection(
      title: 'Supervision NOC & infrastructure',
      subtitle: 'NOC Siège Libreville · RBAC (8 rôles), infrastructure et référentiels.',
      icon: Icons.dns_outlined,
      rows: [
        ProfileRow('Comptes gérés', '184 · couverture MFA 96,2 %'),
        ProfileRow('Version référentiel', 'v2026.4 · 9 antennes synchronisées'),
        ProfileRow('Alertes sécurité 24h', '2 critiques · IP & 403 bloqués auto'),
        ProfileRow('Jetons API actifs', '2 clés · rotation 30 jours'),
        ProfileRow('Infrastructure', '9/9 nœuds actifs · uptime 99,97 %'),
      ],
      tags: ['RBAC · 8 rôles', 'MFA 96,2 %', '9/9 nœuds actifs', 'Rotation 30 jours'],
      note: "Séparation métier §4.4 : la validation financière d'achats, la caisse et la modification du journal d'audit SHA-256 sont interdites à l'Administrateur Système.",
      noteTitle: 'Séparation métier §4.4',
      noteTone: CgmaBadgeTone.warning,
      noteIcon: Icons.warning_amber_rounded,
    ),
  ],
  securityTitle: 'Sécurité NOC',
  securityItems: [
    ProfileStatusItem(
      label: 'MFA TOTP + Clé FIDO2',
      value: 'Actif',
      tone: CgmaBadgeTone.success,
      icon: Icons.security_outlined,
    ),
    ProfileStatusItem(
      label: 'Couverture MFA des comptes',
      value: '96,2 %',
      tone: CgmaBadgeTone.info,
      icon: Icons.verified_user_outlined,
    ),
    ProfileStatusItem(
      label: 'Alertes sécurité 24h',
      value: '2 critiques',
      tone: CgmaBadgeTone.danger,
      icon: Icons.gpp_maybe_outlined,
    ),
  ],
  securityNotes: [
    "Le MFA TOTP + clé FIDO2 est requis pour toute opération d'administration.",
    'La rotation des jetons API est fixée à 30 jours.',
    "L'Administrateur Système ne peut ni valider d'achats, ni toucher à la caisse, ni modifier le journal d'audit SHA-256.",
  ],
  securityAction: ProfileAction(
    label: 'Rotation MFA & Clés',
    icon: Icons.key,
    variant: CgmaButtonVariant.secondary,
    route: Routes.securityMfa,
  ),
  footerLeft: 'CGMA — Centre Gabonais de Machinisme Agricole · Administration Système',
  footerRight: "Ministère de l'Agriculture · Libreville, Gabon",
);
