import 'package:flutter/material.dart';

import '../routes.dart';
import 'profile_template.dart';

class ProfileAgentScreen extends StatelessWidget {
  const ProfileAgentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProfileScreen(config: _config);
  }
}

const _config = ProfileConfig(
  portalLabel: "Profil Agent d'antenne",
  compactPortalLabel: 'Profil Agent',
  activeLabel: 'Mon profil',
  accountName: 'Claire Mboumba',
  accountRole: "Agent d'antenne",
  initials: 'CM',
  roleTitle: "Claire Mboumba · Agent d'antenne",
  roleSubtitle: 'Antenne Woleu-Ntem (Oyem) · c.mboumba@cgma.ga · Poste : Guichet & Caisse provinciale',
  roleBadge: 'Habilitation Comptabilité',
  roleBadgeTone: CgmaBadgeTone.success,
  topBarText: "CGMA · Portail Agent d'antenne · Woleu-Ntem (Oyem) · Matricule : AGT-WNT-019",
  scopeTag: 'Matricule : AGT-WNT-019',
  homeRoute: Routes.agentHome,
  accountRoute: Routes.profileAgent,
  homeLabel: 'Tableau de bord Agent',
  portalNav: [
    ProfileNavEntry('Accueil', Routes.agentHome, icon: Icons.dashboard_outlined),
    ProfileNavEntry('Demandes', Routes.agentDemandes, icon: Icons.build_outlined),
    ProfileNavEntry('Planning', Routes.agentPlanning, icon: Icons.calendar_month_outlined),
    ProfileNavEntry('Caisse', Routes.agentCaisse, icon: Icons.payments_outlined),
  ],
  bannerActions: [
    ProfileAction(label: 'Ouvrir la caisse', icon: Icons.point_of_sale, route: Routes.agentCaisse),
  ],
  stats: [
    ProfileStat(
      label: 'Demandes instruites (mois)',
      value: '34',
      footnote: 'Délai moyen : 1,8 h',
      icon: Icons.assignment_turned_in_outlined,
    ),
    ProfileStat(
      label: 'Caisse du jour',
      value: '640 000 FCFA',
      footnote: '5 quittances émises',
      icon: Icons.point_of_sale_outlined,
    ),
    ProfileStat(
      label: 'Missions planifiées',
      value: '12',
      footnote: 'Semaine en cours',
      icon: Icons.event_available_outlined,
    ),
    ProfileStat(
      label: 'Séparation des tâches',
      value: '§4.4 OK',
      footnote: 'Sans accès magasin',
      icon: Icons.verified_user_outlined,
    ),
  ],
  identityTitle: 'Identité & affectation',
  identitySubtitle: "Compte agent rattaché à l'antenne provinciale du Woleu-Ntem.",
  identityRows: [
    ProfileRow('Matricule', 'AGT-WNT-019'),
    ProfileRow('Profil', "Agent d'antenne"),
    ProfileRow('Antenne', 'Woleu-Ntem (Oyem)'),
    ProfileRow('Poste', 'Guichet & Caisse provinciale'),
    ProfileRow('E-mail', 'c.mboumba@cgma.ga'),
    ProfileRow('Habilitation', 'Comptabilité'),
  ],
  identityTags: ['Habilitation Comptabilité', 'Guichet & Caisse provinciale', 'Périmètre Woleu-Ntem (Oyem)'],
  permissionsTitle: 'Droits opérationnels & Restrictions',
  permissions: [
    ProfilePermission(
      'Instruction des devis, affectation planning & encaissement caisse',
      'Autorisé',
      tone: CgmaBadgeTone.success,
    ),
    ProfilePermission(
      "Validation des achats ou attribution d'habilitations",
      'Restreint (Responsable)',
      tone: CgmaBadgeTone.danger,
    ),
    ProfilePermission(
      "Visibilité limitée à l'antenne Woleu-Ntem (Oyem)",
      'Périmètre local',
      tone: CgmaBadgeTone.neutral,
    ),
  ],
  permissionLinks: [
    ProfileAction(
      label: 'Demandes',
      icon: Icons.build_outlined,
      variant: CgmaButtonVariant.secondary,
      route: Routes.agentDemandes,
    ),
    ProfileAction(
      label: 'Planning antenne',
      icon: Icons.calendar_month_outlined,
      variant: CgmaButtonVariant.secondary,
      route: Routes.agentPlanning,
    ),
  ],
  sections: [
    ProfileSection(
      title: 'Activité du guichet & caisse',
      subtitle: 'Antenne Woleu-Ntem (Oyem) · Poste Guichet & Caisse provinciale.',
      icon: Icons.storefront_outlined,
      rows: [
        ProfileRow('Demandes instruites (mois)', '34 · délai moyen 1,8 h'),
        ProfileRow('Caisse du jour', '640 000 FCFA · 5 quittances émises'),
        ProfileRow('Missions planifiées', '12 · semaine en cours'),
        ProfileRow('Séparation des tâches', '§4.4 OK · sans accès magasin'),
      ],
      tags: ['Habilitation Comptabilité', 'Guichet & Caisse', 'Sans accès magasin'],
      note: "Séparation des tâches §4.4 : la validation des achats et l'attribution des habilitations relèvent du Responsable d'antenne.",
      noteTitle: 'Séparation des tâches',
      noteTone: CgmaBadgeTone.info,
      noteIcon: Icons.info_outline,
    ),
  ],
  securityTitle: 'Sécurité du compte',
  securityItems: [
    ProfileStatusItem(
      label: 'MFA TOTP',
      value: 'Actif · Obligatoire',
      tone: CgmaBadgeTone.success,
      icon: Icons.phonelink_lock_outlined,
    ),
    ProfileStatusItem(
      label: 'Dernière session',
      value: '17/12/2026 07:55',
      isBadge: false,
      icon: Icons.history,
    ),
  ],
  securityNotes: [
    'Le MFA TOTP est obligatoire pour tous les agents d’antenne.',
    'Chaque ouverture de session est horodatée et tracée.',
    'La caisse du jour est clôturée sous la responsabilité de l’agent habilité Comptabilité.',
  ],
  securityAction: ProfileAction(
    label: 'Gérer MFA & Mot de passe',
    icon: Icons.phonelink_lock,
    variant: CgmaButtonVariant.secondary,
    route: Routes.securityMfa,
  ),
  footerLeft: 'CGMA — Centre Gabonais de Machinisme Agricole · Portail Agent',
  footerRight: "Ministère de l'Agriculture · Libreville, Gabon",
);
