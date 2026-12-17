import 'package:flutter/material.dart';

import '../routes.dart';
import 'profile_template.dart';

class ProfileVisitorScreen extends StatelessWidget {
  const ProfileVisitorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProfileScreen(config: _config);
  }
}

const _config = ProfileConfig(
  portalLabel: 'Profil Visiteur Public',
  compactPortalLabel: 'Profil Visiteur',
  activeLabel: 'Mon profil',
  accountName: 'Visiteur Public',
  accountRole: 'Session anonyme',
  initials: 'VP',
  avatarIcon: Icons.person_outline,
  avatarBackground: CgmaColors.surfaceContainer,
  avatarForeground: CgmaColors.primary,
  roleTitle: 'Visiteur Public · Session anonyme',
  roleSubtitle:
      "Consultation ouverte des informations publiques de mécanisation agricole : catalogue, tarifs officiels et antennes.",
  roleBadge: 'Accès libre',
  roleBadgeTone: CgmaBadgeTone.success,
  topBarText:
      "République Gabonaise · Ministère de l'Agriculture · Portail Public CGMA · Accès libre sans authentification",
  scopeTag: 'Accès libre sans authentification',
  homeRoute: Routes.publicHome,
  accountRoute: Routes.profileVisitor,
  homeLabel: 'Accueil Public',
  showLogout: false,
  portalNav: [
    ProfileNavEntry('Accueil public', Routes.publicHome, icon: Icons.public),
    ProfileNavEntry('Catalogue machines', Routes.catalogue, icon: Icons.agriculture_outlined),
  ],
  drawerItems: [
    ProfileNavEntry('Espace Pro (connexion)', Routes.accessPortal, icon: Icons.login),
  ],
  bannerActions: [
    ProfileAction(
      label: 'Créer un compte Producteur',
      icon: Icons.person_add_alt_1,
      route: Routes.accessPortal,
    ),
  ],
  stats: [
    ProfileStat(
      label: 'Parc national consultable',
      value: '250 machines',
      footnote: 'Tracteurs, charrues, remorques',
      icon: Icons.agriculture_outlined,
    ),
    ProfileStat(
      label: 'Grille tarifaire publique',
      value: '3 paliers',
      footnote: 'Social -50 %, Interm., Commercial',
      icon: Icons.payments_outlined,
    ),
    ProfileStat(
      label: 'Antennes provinciales',
      value: '9 antennes',
      footnote: 'Coordonnées & disponibilités',
      icon: Icons.location_on_outlined,
    ),
    ProfileStat(
      label: 'Demande de devis',
      value: 'Ouverte',
      footnote: 'Via inscription Producteur',
      icon: Icons.request_quote_outlined,
    ),
  ],
  identityTitle: 'Identité & session',
  identitySubtitle: 'Session publique anonyme, sans compte ni authentification.',
  identityRows: [
    ProfileRow('Session', 'Anonyme'),
    ProfileRow('Authentification', 'Aucune · accès libre'),
    ProfileRow('Périmètre', 'Catalogue, tarifs officiels et antennes'),
    ProfileRow('Données privées', 'Non accessibles'),
  ],
  identityTags: ['Accès libre', 'Sans authentification', 'Lecture publique'],
  permissionsTitle: 'Visibilité publique & Services accessibles',
  permissions: [
    ProfilePermission(
      'Catalogue des équipements, tarifs publics en FCFA et contacts antennes',
      'Ouvert',
      tone: CgmaBadgeTone.success,
    ),
    ProfilePermission(
      "Suivi de contrats, parcelles privées et données d'exploitation",
      'Compte requis',
      tone: CgmaBadgeTone.warning,
    ),
  ],
  permissionLinks: [
    ProfileAction(
      label: 'Explorer le catalogue',
      icon: Icons.agriculture_outlined,
      variant: CgmaButtonVariant.secondary,
      route: Routes.catalogue,
    ),
  ],
  sections: [
    ProfileSection(
      title: 'Services publics accessibles',
      subtitle: 'Consultation ouverte des informations publiques de mécanisation agricole.',
      icon: Icons.public,
      rows: [
        ProfileRow('Parc national consultable', '250 machines · tracteurs, charrues, remorques'),
        ProfileRow('Grille tarifaire publique', '3 paliers · Social -50 %, Intermédiaire, Commercial'),
        ProfileRow('Antennes provinciales', '9 antennes · coordonnées & disponibilités'),
        ProfileRow('Demande de devis', 'Ouverte via inscription Producteur'),
      ],
      tags: ['Catalogue machines', 'Tarifs FCFA', '9 antennes', 'Sans authentification'],
      note: "Créez un compte Producteur / Coopérative pour soumettre une demande de devis et bénéficier des tarifs subventionnés.",
      noteTitle: 'Aller plus loin',
      noteTone: CgmaBadgeTone.info,
      noteIcon: Icons.info_outline,
    ),
  ],
  securityTitle: 'Passer à un espace authentifié',
  securityDescription:
      "Connectez-vous ou créez un compte Producteur / Coopérative pour soumettre une demande de devis et bénéficier des tarifs subventionnés.",
  securityIcon: Icons.login,
  securityItems: [
    ProfileStatusItem(
      label: "Mode d'accès",
      value: 'Accès libre sans authentification',
      tone: CgmaBadgeTone.neutral,
      icon: Icons.public,
    ),
  ],
  securityNotes: [
    "Aucune donnée personnelle n'est collectée en session anonyme.",
    'La demande de devis et le suivi des contrats nécessitent un compte Producteur / Coopérative.',
    "Le portail d'accès global gère la connexion multi-rôles et l'enrôlement MFA.",
  ],
  securityNotesTitle: 'À savoir',
  securityAction: ProfileAction(
    label: "Portail d'accès global",
    icon: Icons.login,
    route: Routes.accessPortal,
  ),
  footerLeft: 'CGMA — Centre Gabonais de Machinisme Agricole · Portail Public',
  footerRight: "Ministère de l'Agriculture · Libreville, Gabon",
);
