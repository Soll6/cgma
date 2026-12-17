import 'package:flutter/material.dart';

import '../routes.dart';
import 'profile_template.dart';

class ProfileProducerScreen extends StatelessWidget {
  const ProfileProducerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProfileScreen(config: _config);
  }
}

const _config = ProfileConfig(
  portalLabel: 'Profil Producteur / Coopérative',
  compactPortalLabel: 'Producteur',
  activeLabel: 'Mon profil',
  accountName: 'P. Mba-Ndong',
  accountRole: 'Producteur / Coopérative',
  initials: 'PM',
  roleTitle: 'P. Mba-Ndong · Coopérative Agricole de Ntoum',
  roleSubtitle: 'Producteur / Coopérative · Antenne Estuaire · +241 06 44 18 90 · mba.ndong@coop-ntoum.ga',
  roleBadge: 'Éligible Tarif Social (-50 %)',
  roleBadgeTone: CgmaBadgeTone.success,
  topBarText: 'CGMA · Espace Producteur / Coopérative · Antenne Estuaire (Ntoum) · N° Coop : COOP-EST-0142',
  scopeTag: 'N° Coop : COOP-EST-0142',
  homeRoute: Routes.producerHome,
  accountRoute: Routes.profileProducer,
  homeLabel: 'Tableau de bord',
  portalNav: [
    ProfileNavEntry('Accueil', Routes.producerHome, icon: Icons.dashboard_outlined),
    ProfileNavEntry('Catalogue', Routes.catalogue, icon: Icons.agriculture_outlined),
    ProfileNavEntry('Devis', Routes.quoteRequest, icon: Icons.request_quote_outlined),
    ProfileNavEntry('Réservations', Routes.reservations, icon: Icons.event_note_outlined),
    ProfileNavEntry('Notifications', Routes.notifications, icon: Icons.notifications_none),
    ProfileNavEntry('Parcelles', Routes.parcelles, icon: Icons.map_outlined),
    ProfileNavEntry('Formations', Routes.formations, icon: Icons.school_outlined),
  ],
  bannerActions: [
    ProfileAction(label: 'Nouveau devis', icon: Icons.request_quote_outlined, route: Routes.quoteRequest),
    ProfileAction(label: 'Catalogue machines', icon: Icons.agriculture_outlined, variant: CgmaButtonVariant.secondary, route: Routes.catalogue, arguments: Routes.producerHome),
  ],
  stats: [
    ProfileStat(
      label: 'Parcelles déclarées',
      value: '3 · 42,5 ha',
      footnote: 'Manioc & Banane plantain',
      icon: Icons.map_outlined,
    ),
    ProfileStat(
      label: 'Contrats actifs',
      value: '2 en cours',
      footnote: 'Prochaine mission : 19/12/2026',
      icon: Icons.event_note_outlined,
    ),
    ProfileStat(
      label: 'Solde & Cautions',
      value: '280 000 FCFA',
      footnote: 'Caution bloquée · 0 impayé',
      icon: Icons.account_balance_wallet_outlined,
    ),
    ProfileStat(
      label: 'Certifications membres',
      value: '4 valides',
      footnote: 'Conduite & Sécurité attelage',
      icon: Icons.school_outlined,
    ),
  ],
  identityTitle: 'Identité & périmètre',
  identitySubtitle: 'Compte rattaché à la Coopérative Agricole de Ntoum.',
  identityRows: [
    ProfileRow('N° Coopérative', 'COOP-EST-0142'),
    ProfileRow('Profil', 'Producteur / Coopérative'),
    ProfileRow('Antenne', 'Estuaire (Ntoum)'),
    ProfileRow('Téléphone', '+241 06 44 18 90'),
    ProfileRow('E-mail', 'mba.ndong@coop-ntoum.ga'),
    ProfileRow('Éligibilité', 'Éligible Tarif Social (-50 %)'),
  ],
  identityTags: ['Manioc', 'Banane plantain', 'Conduite & Sécurité attelage', '0 impayé'],
  permissionsTitle: "Périmètre d'accès & Visibilité des données",
  permissions: [
    ProfilePermission(
      'Demande de devis & suivi des contrats de la coopérative',
      'Autorisé',
      tone: CgmaBadgeTone.success,
    ),
    ProfilePermission(
      'Gestion des parcelles GPS & membres de la coopérative',
      'Autorisé',
      tone: CgmaBadgeTone.success,
    ),
    ProfilePermission(
      "Données d'autres producteurs, caisse antenne et achats internes",
      'Masqué',
      tone: CgmaBadgeTone.danger,
    ),
  ],
  permissionLinks: [
    ProfileAction(
      label: 'Catalogue des machines',
      icon: Icons.agriculture_outlined,
      variant: CgmaButtonVariant.secondary,
      route: Routes.catalogue,
      arguments: Routes.producerHome,
    ),
    ProfileAction(
      label: 'Mes réservations',
      icon: Icons.event_note_outlined,
      variant: CgmaButtonVariant.secondary,
      route: Routes.reservations,
    ),
    ProfileAction(
      label: 'Parcelles & membres',
      icon: Icons.map_outlined,
      variant: CgmaButtonVariant.secondary,
      route: Routes.parcelles,
    ),
    ProfileAction(
      label: 'Formations',
      icon: Icons.school_outlined,
      variant: CgmaButtonVariant.secondary,
      route: Routes.formations,
    ),
  ],
  sections: [
    ProfileSection(
      title: "Synthèse de l'activité coopérative",
      subtitle: "Données déclarées auprès de l'antenne Estuaire (Ntoum).",
      icon: Icons.agriculture_outlined,
      rows: [
        ProfileRow('Parcelles déclarées', '3 · 42,5 ha'),
        ProfileRow('Cultures', 'Manioc & Banane plantain'),
        ProfileRow('Contrats actifs', '2 en cours'),
        ProfileRow('Prochaine mission', '19/12/2026'),
        ProfileRow('Solde & cautions', '280 000 FCFA · caution bloquée, 0 impayé'),
        ProfileRow('Certifications membres', '4 valides · Conduite & Sécurité attelage'),
      ],
      tags: ['Manioc', 'Banane plantain', 'Conduite & Sécurité attelage', '4 membres certifiés'],
      note: "Le tarif Social (-50 %) est appliqué à chaque devis de la coopérative ; le périmètre d'accès reste limité aux données de COOP-EST-0142.",
      noteTitle: 'Tarif Social -50 %',
      noteTone: CgmaBadgeTone.success,
      noteIcon: Icons.verified_outlined,
    ),
  ],
  securityTitle: 'Sécurité & Notifications',
  securityItems: [
    ProfileStatusItem(
      label: 'Vérification OTP SMS',
      value: 'Active (+241 06••90)',
      tone: CgmaBadgeTone.success,
      icon: Icons.sms_outlined,
    ),
    ProfileStatusItem(
      label: 'Alertes SMS intervention',
      value: 'Activées',
      tone: CgmaBadgeTone.success,
      icon: Icons.notifications_active_outlined,
    ),
  ],
  securityNotes: [
    "L'OTP SMS sécurise chaque connexion et chaque validation sensible.",
    "Les alertes SMS préviennent des interventions planifiées sur vos parcelles.",
    "Les données d'autres producteurs, la caisse antenne et les achats internes restent masqués.",
  ],
  securityAction: ProfileAction(
    label: 'Modifier mot de passe / OTP',
    icon: Icons.lock_reset,
    variant: CgmaButtonVariant.secondary,
    route: Routes.securityMfa,
  ),
  footerLeft: 'CGMA — Centre Gabonais de Machinisme Agricole · Espace Producteur',
  footerRight: "Ministère de l'Agriculture · Libreville, Gabon",
);
