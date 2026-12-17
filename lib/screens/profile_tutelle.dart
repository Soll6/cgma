import 'package:flutter/material.dart';

import '../routes.dart';
import 'profile_template.dart';

class ProfileTutelleScreen extends StatelessWidget {
  const ProfileTutelleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProfileScreen(config: _config);
  }
}

const _config = ProfileConfig(
  portalLabel: 'Profil Tutelle / Auditeur',
  compactPortalLabel: 'Profil Tutelle',
  activeLabel: 'Mon profil',
  accountName: 'Insp. Auguste Mba',
  accountRole: 'Auditeur Externe',
  initials: 'AM',
  roleTitle: 'Insp. Auguste Mba · Auditeur Externe',
  roleSubtitle:
      "Cour des Comptes & Ministère de l'Agriculture · a.mba@courdescomptes.ga · Accréditation T4 2026",
  roleBadge: 'Lecture seule · SHA-256',
  roleBadgeTone: CgmaBadgeTone.success,
  topBarText: 'CGMA · Portail Tutelle & Cour des Comptes · Contrôle Externe · Accès strictement Lecture Seule',
  scopeTag: 'Accès strictement Lecture Seule',
  homeRoute: Routes.tutelleHome,
  accountRoute: Routes.profileTutelle,
  homeLabel: 'Portail Tutelle & Audit',
  portalNav: [
    ProfileNavEntry('Accueil Tutelle', Routes.tutelleHome, icon: Icons.dashboard_outlined),
    ProfileNavEntry('Subventions', Routes.tutelleSubventions, icon: Icons.account_balance_wallet_outlined),
    ProfileNavEntry('Rapports trimestriels', Routes.tutelleRapports, icon: Icons.summarize_outlined),
    ProfileNavEntry("Journal d'audit", Routes.tutelleAudit, icon: Icons.verified_user_outlined),
  ],
  bannerActions: [
    ProfileAction(
      label: 'Rapports trimestriels',
      icon: Icons.summarize_outlined,
      route: Routes.tutelleRapports,
    ),
    ProfileAction(
      label: "Journal d'audit",
      icon: Icons.verified_user_outlined,
      variant: CgmaButtonVariant.secondary,
      route: Routes.tutelleAudit,
    ),
  ],
  stats: [
    ProfileStat(
      label: "Journal d'audit",
      value: '100 % intègre',
      footnote: 'Chaînage SHA-256 vérifié',
      icon: Icons.verified_outlined,
    ),
    ProfileStat(
      label: 'Subventions auditées T4',
      value: '98,4 M FCFA',
      footnote: '9 provinces couvertes',
      icon: Icons.payments_outlined,
    ),
    ProfileStat(
      label: 'Rapports édités',
      value: '6 dossiers',
      footnote: 'Trimestre T4 2026',
      icon: Icons.description_outlined,
    ),
    ProfileStat(
      label: "Mode d'accès",
      value: 'Lecture seule',
      footnote: 'Aucune écriture possible',
      icon: Icons.visibility_outlined,
    ),
  ],
  identityTitle: 'Identité & accréditation',
  identitySubtitle: 'Contrôle externe exercé au titre du trimestre T4 2026.',
  identityRows: [
    ProfileRow('Profil', 'Auditeur Externe'),
    ProfileRow('Organisation', "Cour des Comptes & Ministère de l'Agriculture"),
    ProfileRow('E-mail', 'a.mba@courdescomptes.ga'),
    ProfileRow('Accréditation', 'T4 2026'),
    ProfileRow('Mode d’accès', 'Lecture seule · SHA-256'),
  ],
  identityTags: ['Lecture seule', 'Chaînage SHA-256', 'Accréditation T4 2026', 'Contrôle externe'],
  permissionsTitle: "Garanties d'indépendance & Visibilité",
  permissions: [
    ProfilePermission(
      "Consultation intégrale des KPIs nationaux, subventions et logs d'audit",
      'Lecture seule',
      tone: CgmaBadgeTone.success,
    ),
    ProfilePermission(
      "Modification de données métier, validation d'achats ou habilitations",
      'Strictement interdit',
      tone: CgmaBadgeTone.danger,
    ),
  ],
  sections: [
    ProfileSection(
      title: "Mission d'audit T4 2026",
      subtitle: "Cour des Comptes & Ministère de l'Agriculture · Contrôle externe.",
      icon: Icons.fact_check_outlined,
      rows: [
        ProfileRow("Journal d'audit", '100 % intègre · chaînage SHA-256 vérifié'),
        ProfileRow('Subventions auditées T4', '98,4 M FCFA · 9 provinces couvertes'),
        ProfileRow('Rapports édités', '6 dossiers · trimestre T4 2026'),
        ProfileRow("Mode d'accès", 'Lecture seule · aucune écriture possible'),
        ProfileRow('Accréditation', 'T4 2026'),
      ],
      tags: ['Lecture seule', 'Chaînage SHA-256', '9 provinces couvertes', 'Accréditation T4 2026'],
      note: "Garantie d'indépendance : l'accès est strictement en lecture seule, sans aucune possibilité de modification des données métier.",
      noteTitle: 'Indépendance du contrôle',
      noteTone: CgmaBadgeTone.info,
      noteIcon: Icons.balance_outlined,
    ),
  ],
  securityTitle: "Sécurité d'audit",
  securityItems: [
    ProfileStatusItem(
      label: 'MFA TOTP obligatoire',
      value: 'Actif',
      tone: CgmaBadgeTone.success,
      icon: Icons.phonelink_lock_outlined,
    ),
    ProfileStatusItem(
      label: "Mode d'accès",
      value: 'Lecture seule · SHA-256',
      tone: CgmaBadgeTone.success,
      icon: Icons.lock_outline,
    ),
  ],
  securityNotes: [
    'Le MFA TOTP est obligatoire pour accéder au portail Tutelle & Audit.',
    "L'accès est strictement en lecture seule : aucune écriture n'est possible.",
    'Les consultations sont tracées et vérifiables par chaînage SHA-256.',
  ],
  securityAction: ProfileAction(
    label: 'Gérer MFA & Accès',
    icon: Icons.phonelink_lock,
    variant: CgmaButtonVariant.secondary,
    route: Routes.securityMfa,
  ),
  footerLeft: 'CGMA — Centre Gabonais de Machinisme Agricole · Tutelle & Auditeurs',
  footerRight: 'Cour des Comptes · Libreville, Gabon',
);
