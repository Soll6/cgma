import 'package:flutter/material.dart';

import 'routes.dart';
import 'theme/tokens.dart';
import 'widgets/ui.dart';

class ScreenLink {
  const ScreenLink(this.title, this.route, this.icon, {this.subtitle});

  final String title;
  final String route;
  final IconData icon;
  final String? subtitle;
}

class ScreenGroup {
  const ScreenGroup(this.portal, this.links);

  final String portal;
  final List<ScreenLink> links;
}

/// All screens listed in the directory (Stitch imports + portal extensions).
const List<ScreenGroup> screenGroups = [
  ScreenGroup('Public & accès', [
    ScreenLink('Accueil — Portail Public CGMA', Routes.publicHome, Icons.public, subtitle: 'Landing transparence, KPI, 9 antennes, tarifs'),
    ScreenLink('Catalogue des machines et équipements', Routes.catalogue, Icons.agriculture_outlined, subtitle: '6 équipements, filtres et recherche'),
    ScreenLink("Portail d'accès global", Routes.accessPortal, Icons.login, subtitle: 'Connexion multi-rôles, inscription, MFA'),
    ScreenLink('Récupération mot de passe & Enrôlement MFA', Routes.securityMfa, Icons.phonelink_lock_outlined, subtitle: 'Sécurité du compte & TOTP'),
  ]),
  ScreenGroup('Producteur / Coopérative', [
    ScreenLink('Accueil — Portail Producteur', Routes.producerHome, Icons.dashboard_outlined, subtitle: 'Tableau de bord coopérative'),
    ScreenLink('Demande de devis', Routes.quoteRequest, Icons.request_quote_outlined, subtitle: 'Formulaire équipement, surface, agent'),
    ScreenLink('Mes réservations et contrats', Routes.reservations, Icons.event_note_outlined, subtitle: '6 dossiers, checklists, contrats PDF'),
    ScreenLink('Notifications et alertes', Routes.notifications, Icons.notifications_none, subtitle: 'Push FCM, SMS, filtres'),
    ScreenLink('Parcelles et membres', Routes.parcelles, Icons.map_outlined, subtitle: 'Cartographie OSM & annuaire membres'),
    ScreenLink('Formations et certifications', Routes.formations, Icons.school_outlined, subtitle: 'Certifications, QR, sessions'),
  ]),
  ScreenGroup("Agent d'antenne", [
    ScreenLink("Accueil — Portail Agent d'antenne", Routes.agentHome, Icons.dashboard_outlined, subtitle: 'Guichet, affectations, caisse'),
    ScreenLink('Gestion des demandes et interventions', Routes.agentDemandes, Icons.build_outlined, subtitle: 'OT, SLA, réclamations'),
    ScreenLink("Planning et affectations de l'antenne", Routes.agentPlanning, Icons.calendar_month_outlined, subtitle: 'Créneaux, flotte, transport'),
    ScreenLink('Caisse et gestion des paiements', Routes.agentCaisse, Icons.payments_outlined, subtitle: 'Guichet, Mobile Money, cautions'),
  ]),
  ScreenGroup("Responsable d'antenne", [
    ScreenLink("Accueil — Portail Responsable d'antenne", Routes.managerHome, Icons.dashboard_outlined, subtitle: "Pilotage antenne & validations"),
    ScreenLink('Gestion des habilitations', Routes.habilitations, Icons.admin_panel_settings_outlined, subtitle: 'Matrice, attribution, historique'),
    ScreenLink("Validation des demandes d'achat et stocks", Routes.achatsStocks, Icons.inventory_2_outlined, subtitle: 'Achats, seuils, mouvements stock'),
  ]),
  ScreenGroup('Agent technique de terrain', [
    ScreenLink('Accueil — Portail Agent technique', Routes.fieldHome, Icons.handyman_outlined, subtitle: 'Missions du jour, OT, checklist'),
    ScreenLink('Exécution de mission et checklist', Routes.mission, Icons.fact_check_outlined, subtitle: 'Départ/retour, journal, signature'),
    ScreenLink('Ordres de travail et suivi des pannes (Mobile)', Routes.mobileWorkOrders, Icons.phone_android_outlined, subtitle: 'Vue mobile 390 px, hors-ligne'),
  ]),
  ScreenGroup('Direction, Tutelle & Administration', [
    ScreenLink('Accueil — Portail Direction Générale', Routes.dgHome, Icons.insights_outlined, subtitle: 'Moniteur SLA, achats > 500k'),
    ScreenLink('Portail Tutelle et Auditeurs', Routes.tutelleHome, Icons.fact_check_outlined, subtitle: 'Subventions, rapports, audit SHA-256'),
    ScreenLink("Portail de l'Administrateur Système", Routes.adminHome, Icons.dns_outlined, subtitle: 'Sync provinces, serveurs, alertes'),
    ScreenLink('Gestion des utilisateurs et des rôles', Routes.adminUsers, Icons.group_outlined, subtitle: 'RBAC, 8 rôles, MFA'),
    ScreenLink('Référentiels et paramètres système', Routes.adminReferentiels, Icons.tune, subtitle: 'SLA, seuils, tarifs, provinces, filières'),
  ]),
  ScreenGroup('Direction Générale · Parcours DG', [
    ScreenLink('Alertes SLA & retards maintenance', Routes.dgSla, Icons.timer_outlined, subtitle: 'Moniteur 72 h, escalades, charge par antenne'),
    ScreenLink('Visa des achats > 500 000 FCFA', Routes.dgAchats, Icons.approval_outlined, subtitle: 'File de visa DG, décisions, enveloppe achats'),
    ScreenLink('Subventions & performance des antennes', Routes.dgProvinces, Icons.insights_outlined, subtitle: '9 provinces, enveloppe T4, arbitrages'),
    ScreenLink('Rapports & synthèse ministérielle', Routes.dgRapports, Icons.description_outlined, subtitle: 'Synthèse T4, diffusion, rapports certifiés'),
  ]),
  ScreenGroup('Tutelle & Auditeurs · Parcours Tutelle', [
    ScreenLink('Subventions publiques par province', Routes.tutelleSubventions, Icons.account_balance_wallet_outlined, subtitle: 'Exécution T4, conformité §4.4, justificatifs'),
    ScreenLink('Rapports trimestriels certifiés', Routes.tutelleRapports, Icons.summarize_outlined, subtitle: 'Génération scellée SHA-256, archive, diffusion'),
    ScreenLink("Journal d'audit immuable", Routes.tutelleAudit, Icons.verified_user_outlined, subtitle: 'Chaîne SHA-256, vérification d\'intégrité, export'),
  ]),
  ScreenGroup('Administration · Backoffices métier', [
    ScreenLink('Parc & catalogue machines', Routes.adminParc, Icons.agriculture_outlined, subtitle: 'Machines, statuts, tarifs, fiches QR'),
    ScreenLink('Formations & certifications', Routes.adminFormations, Icons.school_outlined, subtitle: 'Catalogue, sessions, inscriptions, attestations'),
    ScreenLink('Modèles & diffusion notifications', Routes.adminNotifications, Icons.campaign_outlined, subtitle: 'Modèles FCM/SMS/e-mail, audiences, historique'),
    ScreenLink('Parcelles & membres des coopératives', Routes.adminParcelles, Icons.map_outlined, subtitle: 'Validation GPS, annuaire membres, certifications'),
    ScreenLink('Enveloppe & dotations subventions', Routes.adminSubventions, Icons.account_balance_outlined, subtitle: 'Répartition 9 provinces, validation DG'),
    ScreenLink('Fournisseurs & pièces détachées', Routes.adminFournisseurs, Icons.local_shipping_outlined, subtitle: 'Fournisseurs agréés, références, réapprovisionnement'),
  ]),
  ScreenGroup('Profils (8 rôles)', [
    ScreenLink('Profil — Producteur / Coopérative', Routes.profileProducer, Icons.badge_outlined),
    ScreenLink("Profil — Agent d'antenne", Routes.profileAgent, Icons.badge_outlined),
    ScreenLink("Profil — Responsable d'antenne", Routes.profileManager, Icons.badge_outlined),
    ScreenLink('Profil — Agent technique de terrain', Routes.profileField, Icons.badge_outlined),
    ScreenLink('Profil — Direction Générale', Routes.profileDg, Icons.badge_outlined),
    ScreenLink('Profil — Tutelle / Auditeur', Routes.profileTutelle, Icons.badge_outlined),
    ScreenLink('Profil — Administrateur Système', Routes.profileAdmin, Icons.badge_outlined),
    ScreenLink('Profil — Visiteur Public', Routes.profileVisitor, Icons.badge_outlined),
  ]),
];

/// Total number of screens listed in the directory.
int get screenCount => screenGroups.fold(0, (total, group) => total + group.links.length);

/// Global screen browser so every imported Stitch screen is reachable from
/// anywhere in the app (opened from the institutional bar or the drawer).
Future<void> showScreenIndex(BuildContext context) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final currentRoute = ModalRoute.of(context)?.settings.name;
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final size = MediaQuery.sizeOf(dialogContext);
      return Dialog(
        insetPadding: EdgeInsets.symmetric(horizontal: size.width < 640 ? 12 : 32, vertical: 24),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 640, maxHeight: size.height * 0.86),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
                child: Row(
                  children: [
                    const Icon(Icons.grid_view_rounded, size: 20, color: CgmaColors.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Tous les écrans CGMA', style: AppText.titleLg),
                          Text(
                            'Projet Stitch « Portail Public CGMA » · $screenCount écrans',
                            style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w400),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Fermer',
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                  children: [
                    for (final group in screenGroups) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 14, 8, 6),
                        child: Text(
                          group.portal.toUpperCase(),
                          style: AppText.labelSm.copyWith(color: CgmaColors.primary, letterSpacing: 0.8, fontWeight: FontWeight.w700),
                        ),
                      ),
                      for (final link in group.links)
                        _DirectoryTile(
                          link: link,
                          selected: link.route == currentRoute,
                          onTap: () {
                            Navigator.of(dialogContext).pop();
                            if (link.route != currentRoute) {
                              navigator.pushNamed(link.route);
                            }
                          },
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _DirectoryTile extends StatelessWidget {
  const _DirectoryTile({required this.link, required this.selected, required this.onTap});

  final ScreenLink link;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: selected ? CgmaColors.surfaceContainerLow : Colors.transparent,
        borderRadius: BorderRadius.circular(CgmaRadius.base),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(CgmaRadius.base),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              children: [
                IconTile(link.icon, size: 36, background: selected ? CgmaColors.primary : CgmaColors.surfaceContainer, color: selected ? CgmaColors.onPrimary : CgmaColors.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(link.title, style: AppText.labelLg.copyWith(color: selected ? CgmaColors.primary : CgmaColors.onSurface)),
                      if (link.subtitle != null)
                        Text(link.subtitle!, style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w400)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(link.route, style: AppText.monoMd.copyWith(fontSize: 11, color: CgmaColors.outline)),
                const SizedBox(width: 4),
                Icon(selected ? Icons.radio_button_checked : Icons.chevron_right, size: 16, color: selected ? CgmaColors.primary : CgmaColors.outline),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
