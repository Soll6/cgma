import 'package:flutter/material.dart';

import '../routes.dart';
import 'profile_template.dart';

class ProfileManagerScreen extends StatelessWidget {
  const ProfileManagerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProfileScreen(config: _config);
  }
}

const _config = ProfileConfig(
  portalLabel: "Profil Responsable d'antenne",
  compactPortalLabel: 'Responsable',
  activeLabel: 'Mon profil',
  accountName: 'Marc Obiang',
  accountRole: "Responsable d'antenne",
  initials: 'MO',
  roleTitle: "Marc Obiang · Responsable d'antenne",
  roleSubtitle: 'Antenne Estuaire (Ntoum) · m.obiang@cgma.ga · Supervision de 42 équipements & 18 agents',
  roleBadge: 'Habilitation Formateur',
  roleBadgeTone: CgmaBadgeTone.success,
  topBarText: "CGMA · Portail Responsable d'antenne · Estuaire (Ntoum) · Délégation achats : ≤ 500 000 FCFA",
  scopeTag: 'Délégation achats : ≤ 500 000 FCFA',
  homeRoute: Routes.managerHome,
  accountRoute: Routes.profileManager,
  homeLabel: 'Tableau de bord Responsable',
  portalNav: [
    ProfileNavEntry('Accueil', Routes.managerHome, icon: Icons.dashboard_outlined),
    ProfileNavEntry('Habilitations', Routes.habilitations, icon: Icons.admin_panel_settings_outlined),
    ProfileNavEntry('Achats & stocks', Routes.achatsStocks, icon: Icons.inventory_2_outlined),
  ],
  bannerActions: [
    ProfileAction(
      label: 'Valider achats sous seuil',
      icon: Icons.fact_check_outlined,
      route: Routes.achatsStocks,
    ),
  ],
  stats: [
    ProfileStat(
      label: 'Disponibilité parc antenne',
      value: '88,1 %',
      footnote: '37 / 42 machines actives',
      icon: Icons.agriculture_outlined,
    ),
    ProfileStat(
      label: 'Achats sous seuil en attente',
      value: '2 demandes',
      footnote: 'Montant max : 385 000 FCFA',
      icon: Icons.pending_actions_outlined,
    ),
    ProfileStat(
      label: 'Habilitations gérées',
      value: '9 agents',
      footnote: 'Magasin & Formateur (§4.4)',
      icon: Icons.admin_panel_settings_outlined,
    ),
    ProfileStat(
      label: 'Taux recouvrement Estuaire',
      value: '95,4 %',
      footnote: 'SLA réparation : 96 %',
      icon: Icons.trending_up,
    ),
  ],
  identityTitle: 'Identité & périmètre de supervision',
  identitySubtitle: "Responsable de l'antenne provinciale de l'Estuaire (Ntoum).",
  identityRows: [
    ProfileRow('Profil', "Responsable d'antenne"),
    ProfileRow('Antenne', 'Estuaire (Ntoum)'),
    ProfileRow('E-mail', 'm.obiang@cgma.ga'),
    ProfileRow('Périmètre', 'Supervision de 42 équipements & 18 agents'),
    ProfileRow('Habilitation', 'Formateur'),
    ProfileRow('Délégation achats', '≤ 500 000 FCFA'),
  ],
  identityTags: [
    'Habilitation Formateur',
    'Délégation ≤ 500 000 FCFA',
    '42 équipements',
    '18 agents',
  ],
  permissionsTitle: 'Autorisations & Séparation des tâches (§4.4)',
  permissions: [
    ProfilePermission(
      "Approbation des demandes d'achat ≤ 500 000 FCFA",
      'Autorisé',
      tone: CgmaBadgeTone.success,
    ),
    ProfilePermission(
      'Attribution / suspension des habilitations Magasin & Formateur',
      'Autorisé',
      tone: CgmaBadgeTone.success,
    ),
    ProfilePermission(
      'Réception physique en magasin (incompatibilité §4.4)',
      'Bloqué §4.4',
      tone: CgmaBadgeTone.danger,
    ),
  ],
  permissionLinks: [
    ProfileAction(
      label: 'Gestion habilitations',
      icon: Icons.admin_panel_settings_outlined,
      variant: CgmaButtonVariant.secondary,
      route: Routes.habilitations,
    ),
  ],
  sections: [
    ProfileSection(
      title: "Pilotage de l'antenne Estuaire",
      subtitle: 'Supervision de 42 équipements & 18 agents.',
      icon: Icons.insights_outlined,
      rows: [
        ProfileRow('Disponibilité parc antenne', '88,1 % · 37 / 42 machines actives'),
        ProfileRow('Achats sous seuil en attente', '2 demandes · montant max 385 000 FCFA'),
        ProfileRow('Habilitations gérées', '9 agents · Magasin & Formateur (§4.4)'),
        ProfileRow('Taux recouvrement Estuaire', '95,4 %'),
        ProfileRow('SLA réparation', '96 %'),
      ],
      tags: ['Habilitation Formateur', 'Magasin & Formateur (§4.4)', 'Délégation ≤ 500 000 FCFA'],
      note: "Incompatibilité §4.4 : la réception physique en magasin est bloquée pour le Responsable d'antenne afin de garantir la séparation des tâches.",
      noteTitle: 'Séparation des tâches §4.4',
      noteTone: CgmaBadgeTone.warning,
      noteIcon: Icons.warning_amber_rounded,
    ),
  ],
  securityTitle: 'Sécurité & Délégation',
  securityItems: [
    ProfileStatusItem(
      label: 'MFA TOTP',
      value: 'Actif · Vérifié',
      tone: CgmaBadgeTone.success,
      icon: Icons.phonelink_lock_outlined,
    ),
    ProfileStatusItem(
      label: 'Délégation achats',
      value: '≤ 500 000 FCFA',
      tone: CgmaBadgeTone.secondary,
      icon: Icons.account_balance_outlined,
    ),
  ],
  securityNotes: [
    'Le MFA TOTP est requis pour valider les achats sous seuil et gérer les habilitations.',
    'La réception physique en magasin est bloquée (incompatibilité §4.4).',
    'Toute demande au-delà de 500 000 FCFA est transmise à la Direction Générale pour visa.',
  ],
  securityAction: ProfileAction(
    label: 'Paramètres MFA & Mot de passe',
    icon: Icons.phonelink_lock,
    variant: CgmaButtonVariant.secondary,
    route: Routes.securityMfa,
  ),
  footerLeft: 'CGMA — Centre Gabonais de Machinisme Agricole · Portail Responsable',
  footerRight: "Ministère de l'Agriculture · Libreville, Gabon",
);
