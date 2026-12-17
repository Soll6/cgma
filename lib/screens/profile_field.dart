import 'package:flutter/material.dart';

import '../routes.dart';
import 'profile_template.dart';

class ProfileFieldScreen extends StatelessWidget {
  const ProfileFieldScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProfileScreen(config: _config);
  }
}

const _config = ProfileConfig(
  portalLabel: 'Profil Technicien de terrain',
  compactPortalLabel: 'Technicien',
  activeLabel: 'Mon profil',
  accountName: 'Emmanuel Bongo',
  accountRole: 'Technicien de terrain',
  initials: 'EB',
  roleTitle: 'Emmanuel Bongo · Technicien de terrain',
  roleSubtitle:
      'Antenne Haut-Ogooué (Franceville) · Matricule TEC-HOG-008 · Équipe mobile Atelier #2',
  roleBadge: 'Habilitation Tracteur 90 CV',
  roleBadgeTone: CgmaBadgeTone.success,
  topBarText: 'CGMA · Portail Agent technique de terrain · Haut-Ogooué (Franceville) · Mode Offline-First · Sync OK',
  scopeTag: 'Mode Offline-First · Sync OK',
  homeRoute: Routes.fieldHome,
  accountRoute: Routes.profileField,
  homeLabel: 'Mes missions',
  portalNav: [
    ProfileNavEntry('Accueil', Routes.fieldHome, icon: Icons.dashboard_outlined),
    ProfileNavEntry('Missions', Routes.mission, icon: Icons.fact_check_outlined),
    ProfileNavEntry('OT & pannes (mobile)', Routes.mobileWorkOrders, icon: Icons.phone_android_outlined),
  ],
  bannerActions: [
    ProfileAction(
      label: 'Checklist départ/retour',
      icon: Icons.checklist,
      route: Routes.mission,
    ),
  ],
  stats: [
    ProfileStat(
      label: 'Ordres de travail actifs',
      value: '3 OT',
      footnote: '1 SLA critique < 2 h',
      icon: Icons.assignment_outlined,
    ),
    ProfileStat(
      label: 'Respect SLA terrain',
      value: '94,2 %',
      footnote: '18 interventions clôturées',
      icon: Icons.timer_outlined,
    ),
    ProfileStat(
      label: 'Stock embarqué (cache)',
      value: '12 pièces',
      footnote: 'Sync offline : 0 lot en attente',
      icon: Icons.inventory_2_outlined,
    ),
    ProfileStat(
      label: 'Certifications sécurité',
      value: 'À jour',
      footnote: 'CACES + Hydraulique',
      icon: Icons.verified_user_outlined,
    ),
  ],
  identityTitle: 'Identité & équipe mobile',
  identitySubtitle: "Technicien rattaché à l'antenne Haut-Ogooué (Franceville).",
  identityRows: [
    ProfileRow('Matricule', 'TEC-HOG-008'),
    ProfileRow('Profil', 'Technicien de terrain'),
    ProfileRow('Antenne', 'Haut-Ogooué (Franceville)'),
    ProfileRow('Équipe', 'Équipe mobile Atelier #2'),
    ProfileRow('Habilitation', 'Tracteur 90 CV'),
    ProfileRow('Mode', 'Offline-First · Sync OK'),
  ],
  identityTags: ['Habilitation Tracteur 90 CV', 'CACES', 'Hydraulique', 'Équipe mobile Atelier #2'],
  permissionsTitle: 'Droits terrain & Visibilité',
  permissions: [
    ProfilePermission(
      'Saisie checklists départ/retour, diagnostic pannes & consommation pièces',
      'Autorisé',
      tone: CgmaBadgeTone.success,
    ),
    ProfilePermission(
      'Facturation, caisse et tarification producteur',
      'Masqué',
      tone: CgmaBadgeTone.danger,
    ),
  ],
  permissionLinks: [
    ProfileAction(
      label: 'Ouvrir app mobile OT & Pannes',
      icon: Icons.phone_android_outlined,
      variant: CgmaButtonVariant.secondary,
      route: Routes.mobileWorkOrders,
    ),
  ],
  sections: [
    ProfileSection(
      title: 'Interventions & équipement terrain',
      subtitle: 'Équipe mobile Atelier #2 · Antenne Haut-Ogooué (Franceville).',
      icon: Icons.handyman_outlined,
      rows: [
        ProfileRow('Ordres de travail actifs', '3 OT · 1 SLA critique < 2 h'),
        ProfileRow('Respect SLA terrain', '94,2 % · 18 interventions clôturées'),
        ProfileRow('Stock embarqué (cache)', '12 pièces · 0 lot en attente de sync'),
        ProfileRow('Certifications sécurité', 'À jour · CACES + Hydraulique'),
      ],
      tags: ['Habilitation Tracteur 90 CV', 'CACES', 'Hydraulique', 'Offline-First'],
      note: "Mode hors-ligne : les checklists et diagnostics sont enregistrés localement puis synchronisés dès le retour réseau.",
      noteTitle: 'Fonctionnement hors-ligne',
      noteTone: CgmaBadgeTone.info,
      noteIcon: Icons.cloud_sync_outlined,
    ),
  ],
  securityTitle: 'Sécurité mobile hors-ligne',
  securityItems: [
    ProfileStatusItem(
      label: 'Biométrie + PIN local (offline)',
      value: 'Activé',
      tone: CgmaBadgeTone.success,
      icon: Icons.fingerprint,
    ),
    ProfileStatusItem(
      label: 'Synchronisation mobile',
      value: 'Sync OK · 0 lot en attente',
      tone: CgmaBadgeTone.success,
      icon: Icons.cloud_done_outlined,
    ),
  ],
  securityNotes: [
    "L'accès à l'application mobile est protégé par biométrie + PIN local, même hors connexion.",
    'Les données de mission sont stockées localement puis synchronisées dès le retour réseau.',
    "En cas de perte de l'appareil, réinitialisez le PIN depuis la hotline ou l'antenne.",
  ],
  securityAction: ProfileAction(
    label: 'Réinitialiser PIN / Mot de passe',
    icon: Icons.lock_reset,
    variant: CgmaButtonVariant.secondary,
    route: Routes.securityMfa,
  ),
  footerLeft: 'CGMA — Centre Gabonais de Machinisme Agricole · Portail Technicien',
  footerRight: "Ministère de l'Agriculture · Libreville, Gabon",
);
