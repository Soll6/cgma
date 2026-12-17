import 'package:flutter/material.dart';

import '../routes.dart';
import 'profile_template.dart';

class ProfileDgScreen extends StatelessWidget {
  const ProfileDgScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProfileScreen(config: _config);
  }
}

const _config = ProfileConfig(
  portalLabel: 'Profil Direction Générale',
  compactPortalLabel: 'Profil DG',
  activeLabel: 'Mon profil',
  accountName: 'Dr. Jean-Baptiste Ndong',
  accountRole: 'Directeur Général',
  initials: 'JN',
  roleTitle: 'Dr. Jean-Baptiste Ndong · Directeur Général',
  roleSubtitle: 'Siège National Libreville · dg@cgma.ga · Pilotage stratégique des 250 machines et 9 antennes',
  roleBadge: 'Autorité Visa > 500 000 FCFA',
  roleBadgeTone: CgmaBadgeTone.secondary,
  topBarText: 'CGMA · Direction Générale · Siège National (Libreville) · Périmètre : 9 Antennes Provinciales',
  scopeTag: 'Périmètre : 9 Antennes Provinciales',
  homeRoute: Routes.dgHome,
  accountRoute: Routes.profileDg,
  homeLabel: 'Tableau exécutif DG',
  portalNav: [
    ProfileNavEntry('Accueil DG', Routes.dgHome, icon: Icons.dashboard_outlined),
    ProfileNavEntry('Alertes SLA', Routes.dgSla, icon: Icons.timer_outlined),
    ProfileNavEntry('Visa achats > 500k', Routes.dgAchats, icon: Icons.approval_outlined),
    ProfileNavEntry('Subventions & antennes', Routes.dgProvinces, icon: Icons.insights_outlined),
    ProfileNavEntry('Rapports', Routes.dgRapports, icon: Icons.description_outlined),
  ],
  bannerActions: [
    ProfileAction(
      label: 'Viser achats > 500k (3)',
      icon: Icons.approval_outlined,
      route: Routes.dgAchats,
    ),
    ProfileAction(
      label: 'Alertes SLA',
      icon: Icons.timer_outlined,
      variant: CgmaButtonVariant.secondary,
      route: Routes.dgSla,
    ),
  ],
  stats: [
    ProfileStat(
      label: 'Disponibilité nationale',
      value: '86,4 %',
      footnote: '216 / 250 machines',
      icon: Icons.agriculture_outlined,
    ),
    ProfileStat(
      label: 'Revenus encaissés T4',
      value: '142,8 M FCFA',
      footnote: '+11,4 % vs M-1',
      icon: Icons.trending_up,
    ),
    ProfileStat(
      label: 'Dossiers en attente de visa',
      value: '3 achats',
      footnote: 'Seuil > 500 000 FCFA',
      icon: Icons.pending_actions_outlined,
    ),
    ProfileStat(
      label: 'Alertes SLA critiques',
      value: '2 actives',
      footnote: 'Franceville & Oyem',
      icon: Icons.warning_amber_rounded,
      valueColor: CgmaColors.error,
    ),
  ],
  identityTitle: 'Identité & périmètre exécutif',
  identitySubtitle: 'Direction Générale du CGMA · Siège National (Libreville).',
  identityRows: [
    ProfileRow('Profil', 'Directeur Général'),
    ProfileRow('Site', 'Siège National (Libreville)'),
    ProfileRow('E-mail', 'dg@cgma.ga'),
    ProfileRow('Périmètre', '9 antennes provinciales · 250 machines'),
    ProfileRow('Autorité', 'Visa > 500 000 FCFA'),
    ProfileRow('Pilotage', 'Stratégique · 9 antennes'),
  ],
  identityTags: [
    'Autorité Visa > 500 000 FCFA',
    '9 antennes provinciales',
    '250 machines',
    'Journal d’audit SHA-256 immuable',
  ],
  permissionsTitle: 'Périmètre exécutif & Gouvernance',
  permissions: [
    ProfilePermission(
      'Supervision consolidée des 9 antennes, recouvrement et subventions',
      'Accès total',
      tone: CgmaBadgeTone.success,
    ),
    ProfilePermission(
      'Signature des engagements financiers > 500 000 FCFA',
      'Autorisé',
      tone: CgmaBadgeTone.success,
    ),
    ProfilePermission(
      "Altération du journal d'audit SHA-256 (immuable)",
      'Impossible',
      tone: CgmaBadgeTone.danger,
    ),
  ],
  sections: [
    ProfileSection(
      title: 'Tableau de bord exécutif',
      subtitle: 'Pilotage stratégique des 250 machines et 9 antennes.',
      icon: Icons.insights_outlined,
      rows: [
        ProfileRow('Disponibilité nationale', '86,4 % · 216 / 250 machines'),
        ProfileRow('Revenus encaissés T4', '142,8 M FCFA · +11,4 % vs M-1'),
        ProfileRow('Dossiers en attente de visa', '3 achats > 500 000 FCFA'),
        ProfileRow('Alertes SLA critiques', '2 actives · Franceville & Oyem'),
      ],
      tags: ['Autorité Visa > 500 000 FCFA', '9 antennes provinciales', 'Visa > 500 000 FCFA'],
      note: "Le journal d'audit SHA-256 est immuable : même la Direction Générale ne peut en altérer le contenu.",
      noteTitle: 'Journal d’audit immuable',
      noteTone: CgmaBadgeTone.info,
      noteIcon: Icons.lock_outline,
    ),
  ],
  securityTitle: 'Sécurité exécutive',
  securityItems: [
    ProfileStatusItem(
      label: 'MFA TOTP + Clé matérielle',
      value: 'Actif',
      tone: CgmaBadgeTone.success,
      icon: Icons.security_outlined,
    ),
    ProfileStatusItem(
      label: "Journal d'audit SHA-256",
      value: 'Immuable',
      tone: CgmaBadgeTone.dark,
      icon: Icons.lock_outline,
    ),
  ],
  securityNotes: [
    "L'accès exécutif combine MFA TOTP et clé matérielle.",
    'Toute signature d’engagement financier > 500 000 FCFA est horodatée dans le journal d’audit.',
    "Le journal d'audit SHA-256 est immuable : aucune altération n'est possible.",
  ],
  securityAction: ProfileAction(
    label: 'Gérer MFA & Sécurité',
    icon: Icons.phonelink_lock,
    variant: CgmaButtonVariant.secondary,
    route: Routes.securityMfa,
  ),
  footerLeft: 'CGMA — Centre Gabonais de Machinisme Agricole · Direction Générale',
  footerRight: "Ministère de l'Agriculture · Libreville, Gabon",
);
