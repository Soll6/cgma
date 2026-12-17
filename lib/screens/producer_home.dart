import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

class _HomeReservation {
  const _HomeReservation({
    required this.reference,
    required this.operation,
    required this.parcelle,
    required this.parcelleDetail,
    required this.montant,
    required this.montantDetail,
    required this.statut,
    required this.statutTone,
    required this.action,
    required this.filterIndex,
    this.primaryAction = false,
    this.actionIcon,
  });

  final String reference;
  final String operation;
  final String parcelle;
  final String parcelleDetail;
  final String montant;
  final String montantDetail;
  final String statut;
  final CgmaBadgeTone statutTone;
  final String action;
  final int filterIndex;
  final bool primaryAction;
  final IconData? actionIcon;
}

const _homeReservations = <_HomeReservation>[
  _HomeReservation(
    reference: 'RES-2026-0142',
    operation: 'Labour lourd — Tracteur 90 CV',
    parcelle: 'Ntoum Nord',
    parcelleDetail: '4,5 ha · Avec agent',
    montant: '151 200 FCFA',
    montantDetail: 'Subvention : -64 800 FCFA',
    statut: 'Devis émis',
    statutTone: CgmaBadgeTone.info,
    action: 'Accepter le devis',
    filterIndex: 1,
    primaryAction: true,
  ),
  _HomeReservation(
    reference: 'RES-2026-0129',
    operation: 'Gyrobroyage parcelle',
    parcelle: 'Kango Est',
    parcelleDetail: '6,0 ha · 21–23 déc.',
    montant: '134 400 FCFA',
    montantDetail: 'Caution réglée',
    statut: 'Planifiée',
    statutTone: CgmaBadgeTone.success,
    action: 'Contrat PDF',
    actionIcon: Icons.picture_as_pdf_outlined,
    filterIndex: 2,
  ),
  _HomeReservation(
    reference: 'RES-2026-0104',
    operation: 'Semis mécanisé maïs',
    parcelle: 'Ntoum Sud',
    parcelleDetail: '3,2 ha · Clôturée',
    montant: '56 000 FCFA',
    montantDetail: 'Payé · Airtel Money',
    statut: 'Facturée',
    statutTone: CgmaBadgeTone.neutral,
    action: 'Évaluer',
    filterIndex: 3,
  ),
];

const _reservationFilters = <String>[
  'Toutes (3)',
  'Devis émis (1)',
  'Planifiées (1)',
  'Facturées (1)',
];

class _HomeParcelle {
  const _HomeParcelle(this.name, this.detail, this.area);

  final String name;
  final String detail;
  final String area;
}

const _homeParcelles = <_HomeParcelle>[
  _HomeParcelle('Ntoum Nord', 'Bassin Estuaire · Maïs / Manioc', '4,5 ha'),
  _HomeParcelle('Kango Est', 'Bassin Estuaire · Banane plantain', '6,0 ha'),
  _HomeParcelle('Ntoum Sud', 'Bassin Estuaire · Maraîchage', '3,2 ha'),
];

class ProducerHomeScreen extends StatefulWidget {
  const ProducerHomeScreen({super.key});

  @override
  State<ProducerHomeScreen> createState() => _ProducerHomeScreenState();
}

class _ProducerHomeScreenState extends State<ProducerHomeScreen> {
  int _filter = 0;

  List<_HomeReservation> get _visibleReservations => _filter == 0
      ? _homeReservations
      : _homeReservations.where((r) => r.filterIndex == _filter).toList();

  void _onReservationAction(_HomeReservation r) {
    if (r.primaryAction) {
      showCgmaMessage(context, 'Devis ${r.reference} accepté. Poursuivez le paiement dans Mes réservations.');
      Navigator.of(context).pushReplacementNamed(Routes.reservations);
      return;
    }
    if (r.action == 'Contrat PDF') {
      showCgmaMessage(context, 'Contrat PDF ${r.reference} téléchargé (archivé RES-06).');
      return;
    }
    showCgmaMessage(context, 'Merci ! Votre évaluation de la mission ${r.reference} a été transmise à l\'antenne.');
  }

  @override
  Widget build(BuildContext context) {
    final mobile = isMobileWidth(context);
    return _scaffold(
      context,
      activeLabel: 'Accueil',
      banner: _buildBanner(context, mobile),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ContentSection(
            vertical: 32,
            child: const ResponsiveGrid(
              columns: 4,
              tabletColumns: 2,
              mobileColumns: 1,
              spacing: 16,
              runSpacing: 16,
              children: [
                KpiCard(
                  label: 'Devis à valider',
                  value: '1',
                  icon: Icons.request_quote_outlined,
                  badge: 'Action requise',
                  badgeTone: CgmaBadgeTone.warning,
                ),
                KpiCard(
                  label: 'Missions planifiées',
                  value: '1',
                  icon: Icons.event_available_outlined,
                  badge: '21–23 déc. 2026',
                  badgeTone: CgmaBadgeTone.neutral,
                ),
                KpiCard(
                  label: 'Caution bloquée',
                  value: '45 000 FCFA',
                  icon: Icons.lock_outline,
                  badge: '1 contrat actif',
                  badgeTone: CgmaBadgeTone.neutral,
                ),
                KpiCard(
                  label: 'Parcelles enregistrées',
                  value: '13,7 ha',
                  icon: Icons.landscape_outlined,
                  badge: '3 parcelles OSM',
                  badgeTone: CgmaBadgeTone.neutral,
                ),
              ],
            ),
          ),
          ContentSection(
            vertical: 40,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 1024;
                final left = _buildReservationsColumn(context);
                final right = _buildAsideColumn(context);
                if (!wide) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [left, const SizedBox(height: 24), right],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 8, child: left),
                    const SizedBox(width: 24),
                    Expanded(flex: 4, child: right),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      footerLeft: 'Centre Gabonais de Machines Agricoles (CGMA) · Antenne de l\'Estuaire',
      footerRight: 'Données protégées · Loi gabonienne n°001/2011 · Hotline +241 01 76 42 10',
    );
  }

  Widget _buildBanner(BuildContext context, bool mobile) {
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: const [
            CgmaBadge(
              'Tarif validé : Intermédiaire (Coopérative)',
              tone: CgmaBadgeTone.success,
              icon: Icons.verified_user_outlined,
            ),
            CgmaBadge('14 membres actifs · CLI-06', tone: CgmaBadgeTone.secondary),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Bonjour, Coopérative Ntoum Vivriers',
          style: mobile ? AppText.headlineLgMobile : AppText.headlineLg,
        ),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Text(
            'Suivez vos demandes de mécanisation, validez vos devis subventionnés et gérez les parcelles et certificats de votre coopérative.',
            style: AppText.bodyLg.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          children: [
            CgmaButton(
              label: 'Nouvelle demande de location',
              icon: Icons.add_circle_outline,
              onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.quoteRequest),
            ),
            CgmaButton(
              label: 'Déclarer une parcelle',
              icon: Icons.add_location_alt_outlined,
              variant: CgmaButtonVariant.secondary,
              onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.parcelles),
            ),
            CgmaButton(
              label: 'Catalogue des machines',
              icon: Icons.agriculture_outlined,
              variant: CgmaButtonVariant.secondary,
              onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.catalogue, arguments: Routes.producerHome),
            ),
          ],
        ),
      ],
    );
    final eligibility = CgmaCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text('Plafond subvention 2026', style: AppText.titleLg)),
                    const Icon(Icons.account_balance_wallet_outlined, size: 22, color: CgmaColors.secondary),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Campagne agricole · Superficie éligible 18,5 ha',
                  style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
                ),
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text('450 000 FCFA consommés', style: AppText.titleMd),
                    Text(
                      'sur 600 000 FCFA',
                      style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w400),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const CgmaProgressBar(value: 0.75, height: 10),
                const SizedBox(height: 10),
                Text(
                  'Solde disponible : 150 000 FCFA pour cette campagne.',
                  style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: CgmaColors.outlineVariant)),
            ),
            child: Row(
              children: [
                const Icon(Icons.verified_user_outlined, size: 18, color: CgmaColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Certificat sécurité #CGMA-FOR-2026-0418',
                    style: AppText.labelMd.copyWith(color: CgmaColors.onSurface),
                  ),
                ),
                const SizedBox(width: 8),
                const CgmaBadge('Valide', tone: CgmaBadgeTone.success),
              ],
            ),
          ),
        ],
      ),
    );
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: CgmaColors.surfaceContainerLow,
        border: Border(bottom: BorderSide(color: CgmaColors.outlineVariant)),
      ),
      child: PageWidth(
        vertical: mobile ? 24 : 32,
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 920) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [header, const SizedBox(height: 20), eligibility],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 7, child: header),
                const SizedBox(width: 32),
                Expanded(flex: 5, child: eligibility),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildReservationsColumn(BuildContext context) {
    final rows = _visibleReservations;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Mes réservations, devis & contrats',
          subtitle: 'Workflow suivi en temps réel · Réponse garantie sous 48 h ouvrées.',
          trailing: FilterPills(
            labels: _reservationFilters,
            initialIndex: _filter,
            onChanged: (i) => setState(() => _filter = i),
          ),
        ),
        const SizedBox(height: 16),
        if (rows.isEmpty)
          _emptyReservations()
        else
          CgmaTable(
            headers: const ['Référence & opération', 'Parcelle', 'Reste à charge', 'Statut', 'Action'],
            flex: const [3, 2, 2, 2, 2],
            minWidth: 840,
            rows: [
              for (final r in rows)
                [
                  cellStack(r.reference, secondary: r.operation, mono: true),
                  cellStack(r.parcelle, secondary: r.parcelleDetail),
                  cellStack(r.montant, secondary: r.montantDetail),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: CgmaBadge(r.statut, tone: r.statutTone),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: CgmaButton(
                      label: r.action,
                      icon: r.actionIcon,
                      compact: true,
                      variant: r.primaryAction ? CgmaButtonVariant.primary : CgmaButtonVariant.secondary,
                      onPressed: () => _onReservationAction(r),
                    ),
                  ),
                ],
            ],
          ),
      ],
    );
  }

  Widget _emptyReservations() {
    return CgmaCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: Column(
        children: [
          const IconTile(Icons.inbox_outlined, size: 48, color: CgmaColors.onSurfaceVariant),
          const SizedBox(height: 12),
          Text('Aucune réservation pour ce statut', style: AppText.titleMd, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(
            'Consultez toutes les réservations ou créez une nouvelle demande de location.',
            style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),
          CgmaButton(
            label: 'Voir toutes les réservations',
            variant: CgmaButtonVariant.secondary,
            compact: true,
            onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.reservations),
          ),
        ],
      ),
    );
  }

  Widget _buildAsideColumn(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _parcellesCard(context),
        const SizedBox(height: 16),
        _paiementsCard(context),
      ],
    );
  }

  Widget _parcellesCard(BuildContext context) {
    return CgmaCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Parcelles de la coopérative', style: AppText.titleLg),
                const SizedBox(height: 2),
                Text(
                  'Règle §11 : rattachement obligatoire (OSM)',
                  style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          for (var i = 0; i < _homeParcelles.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  const IconTile(
                    Icons.landscape_outlined,
                    size: 36,
                    background: CgmaColors.surfaceContainerLow,
                    color: CgmaColors.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_homeParcelles[i].name, style: AppText.titleMd),
                        const SizedBox(height: 2),
                        Text(
                          _homeParcelles[i].detail,
                          style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w400),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _homeParcelles[i].area,
                    style: AppText.labelLg.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 10, 10),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text('Total : 13,7 ha vérifiés', style: AppText.titleMd),
                CgmaButton(
                  label: 'Gérer les membres',
                  variant: CgmaButtonVariant.text,
                  trailingIcon: Icons.arrow_forward,
                  compact: true,
                  onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.parcelles),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _paiementsCard(BuildContext context) {
    return CgmaCard(
      color: CgmaColors.surfaceContainerLow,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Paiements & assistance', style: AppText.titleLg),
                const SizedBox(height: 2),
                Text(
                  'Airtel Money, Moov Money ou guichet',
                  style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                Text(
                  'Aucune réclamation ouverte. En cas d\'écart sur une checklist retour ou de retard d\'intervention, ouvrez un ticket (traitement ≤ 7 jours).',
                  style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: CgmaColors.outlineVariant)),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                CgmaButton(
                  label: 'Signaler un litige',
                  icon: Icons.report_problem_outlined,
                  variant: CgmaButtonVariant.secondary,
                  compact: true,
                  onPressed: () => showCgmaMessage(
                    context,
                    'Ticket REC-045 ouvert auprès de l\'antenne. Traitement sous 7 jours ouvrés.',
                  ),
                ),
                Text(
                  'SLA ≤ 7 j',
                  style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _scaffold(
    BuildContext context, {
    required String activeLabel,
    required Widget banner,
    required Widget body,
    required String footerLeft,
    required String footerRight,
  }) {
    return PortalScaffold(
      portalLabel: 'Portail Producteur',
      topBarText: 'CGMA · Espace Producteur & Coopérative · Antenne de l\'Estuaire (Libreville / Ntoum)',
      navItems: const [
        PortalNavItem(label: 'Accueil', route: Routes.producerHome, icon: Icons.home_outlined),
        PortalNavItem(label: 'Demande de devis', route: Routes.quoteRequest, icon: Icons.request_quote_outlined),
        PortalNavItem(label: 'Mes réservations', route: Routes.reservations, icon: Icons.assignment_outlined),
        PortalNavItem(label: 'Parcelles & membres', route: Routes.parcelles, icon: Icons.landscape_outlined),
        PortalNavItem(label: 'Formations', route: Routes.formations, icon: Icons.school_outlined),
        PortalNavItem(label: 'Notifications', route: Routes.notifications, icon: Icons.notifications_outlined),
      ],
      activeLabel: activeLabel,
      accountName: 'Coopérative Ntoum Vivriers',
      accountRole: 'Producteur · CLI-06',
      onAccountTap: () => Navigator.of(context).pushReplacementNamed(Routes.profileProducer),
      actions: [
        CgmaButton(
          label: 'Quitter',
          icon: Icons.logout,
          variant: CgmaButtonVariant.secondary,
          compact: true,
          onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(Routes.accessPortal, (route) => false),
        ),
      ],
      banner: banner,
      body: body,
      footerLeft: footerLeft,
      footerRight: footerRight,
    );
  }
}
