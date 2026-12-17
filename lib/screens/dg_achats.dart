import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

class _PurchaseRequest {
  const _PurchaseRequest({
    required this.code,
    required this.antenna,
    required this.item,
    required this.supplier,
    required this.amount,
    required this.date,
    this.initialDecision = 0,
  });

  final String code;
  final String antenna;
  final String item;
  final String supplier;
  final String amount;
  final String date;

  /// 0 = en attente, 1 = approuvée, 2 = rejetée.
  final int initialDecision;
}

const _purchaseRequests = <_PurchaseRequest>[
  _PurchaseRequest(
    code: 'DA-EST-089',
    antenna: 'Estuaire',
    item: 'Boîte de transfert Moissonneuse-batteuse',
    supplier: 'Gabon Agro Parts',
    amount: '1 250 000 FCFA',
    date: '16/12/2026',
  ),
  _PurchaseRequest(
    code: 'DA-WOL-031',
    antenna: 'Woleu-Ntem',
    item: 'Lot de 12 pneumatiques agraires 16.9-34',
    supplier: 'Olam Équipements',
    amount: '3 840 000 FCFA',
    date: '15/12/2026',
  ),
  _PurchaseRequest(
    code: 'DA-HOG-014',
    antenna: 'Haut-Ogooué',
    item: 'Remorque agricole 6T (renouvellement)',
    supplier: 'CIM Gabon',
    amount: '6 500 000 FCFA',
    date: '12/12/2026',
  ),
  _PurchaseRequest(
    code: 'DA-NGO-007',
    antenna: 'Ngounié',
    item: 'Kit réparation embrayage',
    supplier: 'Méca Services Mouila',
    amount: '890 000 FCFA',
    date: '09/12/2026',
    initialDecision: 1,
  ),
  _PurchaseRequest(
    code: 'DA-OGL-022',
    antenna: 'Ogooué-Lolo',
    item: 'Filtres & huiles (lot T4)',
    supplier: 'Agri Pièces Lolo',
    amount: '640 000 FCFA',
    date: '05/12/2026',
    initialDecision: 2,
  ),
];

class DgAchatsScreen extends StatefulWidget {
  const DgAchatsScreen({super.key});

  @override
  State<DgAchatsScreen> createState() => _DgAchatsScreenState();
}

class _DgAchatsScreenState extends State<DgAchatsScreen> {
  /// Visa decisions keyed by request code: 1 = approved, 2 = rejected, 3 = complement.
  final Map<String, int> _decisions = {};
  int _filter = 0;

  int _decisionFor(_PurchaseRequest request) =>
      _decisions[request.code] ?? request.initialDecision;

  bool _isPending(int decision) => decision == 0 || decision == 3;

  bool _matchesFilter(_PurchaseRequest request) {
    final decision = _decisionFor(request);
    return switch (_filter) {
      1 => decision == 1,
      2 => decision == 2,
      3 => true,
      _ => _isPending(decision),
    };
  }

  void _decide(_PurchaseRequest request, int decision) {
    setState(() => _decisions[request.code] = decision);
    final message = switch (decision) {
      1 => 'Demande ${request.code} approuvée par la Direction Générale.',
      2 =>
        'Demande ${request.code} rejetée. Motif consigné au registre des visas.',
      _ => 'Complément demandé au Responsable d\'antenne pour ${request.code}.',
    };
    showCgmaMessage(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final compactBrand = MediaQuery.sizeOf(context).width < 680;
    return PortalScaffold(
      portalLabel: compactBrand ? 'DG' : 'Portail Direction Générale',
      topBarText: 'CGMA · Direction Générale · Pilotage National (9 Antennes Provinciales)',
      topBarHotline: '250 machines · Réseau national',
      topBarLocation: 'Libreville (UTC+1)',
      brandRoute: Routes.dgHome,
      navItems: const [
        PortalNavItem(
          label: 'Accueil',
          route: Routes.dgHome,
          icon: Icons.dashboard_outlined,
        ),
        PortalNavItem(
          label: 'Alertes SLA',
          route: Routes.dgSla,
          icon: Icons.timer_outlined,
        ),
        PortalNavItem(
          label: 'Achats > 500k',
          route: Routes.dgAchats,
          icon: Icons.approval_outlined,
        ),
        PortalNavItem(
          label: 'Subventions & antennes',
          route: Routes.dgProvinces,
          icon: Icons.insights_outlined,
        ),
        PortalNavItem(
          label: 'Rapports',
          route: Routes.dgRapports,
          icon: Icons.description_outlined,
        ),
      ],
      activeLabel: 'Achats > 500k',
      accountName: 'Dr. J.-B. Ndong',
      accountRole: 'Directeur Général · Siège',
      onAccountTap: () =>
          Navigator.of(context).pushReplacementNamed(Routes.profileDg),
      footerLeft:
          'Centre Gabonais de Machines Agricoles (CGMA) · Direction Générale',
      footerRight:
          'Pilotage national · 9 antennes provinciales · +241 01 76 42 10',
      banner: PageBanner(
        leading: const BannerEyebrow(
          'Seuil réglementaire · 500 000 FCFA',
          icon: Icons.approval_outlined,
          tone: CgmaBadgeTone.warning,
        ),
        title: 'Visa DG des achats hors seuil',
        subtitle: 'Commandes stratégiques supérieures à 500 000 FCFA remontées par les responsables d\'antenne : contrôle, visa ou rejet par la Direction Générale, avec traçabilité complète des décisions.',
        trailing: Text(
          'T4 2026 · 5 demandes',
          style: AppText.monoMd.copyWith(color: CgmaColors.onSurfaceVariant),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildKpis(),
          ContentSection(vertical: 40, child: _buildWorkspace()),
        ],
      ),
    );
  }

  Widget _buildKpis() {
    return const ContentSection(
      background: CgmaColors.surfaceContainerLow,
      bottomBorder: true,
      vertical: 40,
      child: ResponsiveGrid(
        columns: 4,
        tabletColumns: 2,
        mobileColumns: 1,
        spacing: 16,
        runSpacing: 16,
        children: [
          KpiCard(
            label: 'Demandes à viser',
            footnote: 'File d\'attente DG',
            value: '3 en attente',
            badge: 'Urgent',
            badgeTone: CgmaBadgeTone.warning,
            icon: Icons.pending_actions_outlined,
            valueColor: CgmaColors.warning,
            compactValue: true,
          ),
          KpiCard(
            label: 'Montant en attente',
            footnote: 'Cumul TTC des 3 demandes',
            value: '11,59 M FCFA',
            icon: Icons.payments_outlined,
            compactValue: true,
          ),
          KpiCard(
            label: 'Visas accordés',
            footnote: 'Décembre 2026',
            value: '2 visés ce mois',
            badge: 'T4',
            badgeTone: CgmaBadgeTone.success,
            icon: Icons.verified_outlined,
            iconColor: CgmaColors.success,
            valueColor: CgmaColors.success,
            compactValue: true,
          ),
          KpiCard(
            label: 'Délai moyen de visa',
            footnote: 'Cible : 48 h',
            value: '1,4 j',
            badge: '< 48 h',
            badgeTone: CgmaBadgeTone.success,
            icon: Icons.av_timer_outlined,
            compactValue: true,
          ),
        ],
      ),
    );
  }

  Widget _buildWorkspace() {
    final requests = _buildRequestsPanel();
    final side = _buildSidePanel();
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 960) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [requests, const SizedBox(height: 32), side],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 7, child: requests),
            const SizedBox(width: 28),
            Expanded(flex: 5, child: side),
          ],
        );
      },
    );
  }

  Widget _buildRequestsPanel() {
    final pending = _purchaseRequests
        .where((request) => _isPending(_decisionFor(request)))
        .length;
    final approved = _purchaseRequests
        .where((request) => _decisionFor(request) == 1)
        .length;
    final rejected = _purchaseRequests
        .where((request) => _decisionFor(request) == 2)
        .length;
    final labels = [
      'En attente ($pending)',
      'Approuvées ($approved)',
      'Rejetées ($rejected)',
      'Toutes (${_purchaseRequests.length})',
    ];
    final filtered = _purchaseRequests.where(_matchesFilter).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Demandes de visa hors seuil',
          subtitle: 'Commandes stratégiques > 500 000 FCFA remontées par les responsables d\'antenne.',
          trailing: CgmaBadge(
            '$pending en attente',
            tone: CgmaBadgeTone.warning,
          ),
        ),
        const SizedBox(height: 16),
        FilterPills(
          labels: labels,
          initialIndex: _filter,
          onChanged: (index) => setState(() => _filter = index),
        ),
        const SizedBox(height: 16),
        if (filtered.isEmpty)
          const OutlineBox(
            child: Text('Aucune demande ne correspond à ce filtre.'),
          )
        else
          CgmaTable(
            headers: const [
              'Demande & Antenne',
              'Objet',
              'Fournisseur',
              'Montant TTC',
              'Date',
              'Statut & décision',
            ],
            flex: const [3, 4, 3, 2, 2, 3],
            minWidth: 1120,
            rows: [
              for (final request in filtered)
                [
                  cellStack(
                    request.code,
                    secondary: request.antenna,
                    mono: true,
                  ),
                  Text(request.item, style: AppText.bodyMd),
                  Text(
                    request.supplier,
                    style: AppText.bodyMd.copyWith(
                      color: CgmaColors.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    request.amount,
                    style: AppText.monoMd.copyWith(
                      color: CgmaColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    request.date,
                    style: AppText.monoMd.copyWith(
                      color: CgmaColors.onSurfaceVariant,
                    ),
                  ),
                  _decisionCell(request),
                ],
            ],
          ),
      ],
    );
  }

  Widget _decisionCell(_PurchaseRequest request) {
    final decision = _decisionFor(request);
    if (!_isPending(decision)) return _statusBadge(request);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _statusBadge(request),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            CgmaButton(
              label: 'Approuver',
              compact: true,
              onPressed: () => _decide(request, 1),
            ),
            CgmaButton(
              label: 'Rejeter',
              variant: CgmaButtonVariant.secondary,
              compact: true,
              onPressed: () => _decide(request, 2),
            ),
            CgmaButton(
              label: 'Complément',
              variant: CgmaButtonVariant.tonal,
              compact: true,
              onPressed: () => _decide(request, 3),
            ),
          ],
        ),
      ],
    );
  }

  Widget _statusBadge(_PurchaseRequest request) {
    final decision = _decisionFor(request);
    return switch (decision) {
      1 => CgmaBadge(
        request.initialDecision == 1
            ? 'Approuvée le ${request.date}'
            : 'Approuvée DG',
        tone: CgmaBadgeTone.success,
        icon: Icons.check_circle_outline,
      ),
      2 => CgmaBadge(
        request.initialDecision == 2
            ? 'Rejetée (justificatif manquant)'
            : 'Rejetée DG',
        tone: CgmaBadgeTone.danger,
        icon: Icons.cancel_outlined,
      ),
      3 => const CgmaBadge(
        'Complément demandé',
        tone: CgmaBadgeTone.warning,
        icon: Icons.pending_outlined,
      ),
      _ => const CgmaBadge(
        'En attente DG',
        tone: CgmaBadgeTone.warning,
        icon: Icons.hourglass_top_outlined,
      ),
    };
  }

  Widget _buildSidePanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildVisaRulesCard(),
        const SizedBox(height: 20),
        _buildEnvelopeCard(),
        const SizedBox(height: 20),
        _buildHistoryCard(),
      ],
    );
  }

  Widget _buildVisaRulesCard() {
    return CgmaCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Text('Règles de visa', style: AppText.titleLg),
              const CgmaBadge('DG', tone: CgmaBadgeTone.primary),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Seuils, délégations et quorum applicables aux achats des antennes.',
            style: AppText.bodySm.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
          const SizedBox(height: 10),
          _ruleRow(Icons.gavel_outlined, 'Visa DG', '> 500 000 FCFA'),
          _ruleRow(
            Icons.badge_outlined,
            'Délégation Responsable',
            '≤ 500 000 FCFA',
          ),
          _ruleRow(Icons.groups_outlined, 'Quorum 2 signatures', '> 5 M FCFA'),
          _ruleRow(Icons.schedule_outlined, 'Délai cible', '48 h'),
        ],
      ),
    );
  }

  Widget _ruleRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Icon(icon, size: 18, color: CgmaColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: AppText.bodyMd.copyWith(
                color: CgmaColors.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: AppText.monoMd.copyWith(
              fontWeight: FontWeight.w600,
              color: CgmaColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnvelopeCard() {
    return CgmaCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Text('Enveloppe achats T4', style: AppText.titleLg),
              const CgmaBadge('63,6 %', tone: CgmaBadgeTone.secondary),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Consommation de l\'enveloppe d\'achats autorisée pour le trimestre.',
            style: AppText.bodySm.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          Text(
            '28,6 M / 45,0 M FCFA',
            style: AppText.monoMd.copyWith(
              color: CgmaColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          const CgmaProgressBar(value: 0.636, color: CgmaColors.secondary),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(
                'Reste à engager',
                style: AppText.labelSm.copyWith(
                  color: CgmaColors.onSurfaceVariant,
                  fontWeight: FontWeight.w400,
                ),
              ),
              Text('16,4 M FCFA', style: AppText.monoMd.copyWith(fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard() {
    return CgmaCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Text('Historique des visas', style: AppText.titleLg),
              const CgmaBadge('2 décisions', tone: CgmaBadgeTone.neutral),
            ],
          ),
          const SizedBox(height: 8),
          _historyRow(
            title: 'DA-NGO-007 · Kit réparation embrayage',
            meta: '09/12/2026 · 890 000 FCFA',
            badge: const CgmaBadge('Visé DG', tone: CgmaBadgeTone.success),
          ),
          const Divider(height: 1),
          _historyRow(
            title: 'DA-OGL-022 · Filtres & huiles (lot T4)',
            meta: '05/12/2026 · 640 000 FCFA',
            badge: const CgmaBadge('Rejeté', tone: CgmaBadgeTone.danger),
          ),
        ],
      ),
    );
  }

  Widget _historyRow({
    required String title,
    required String meta,
    required CgmaBadge badge,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.labelLg),
                const SizedBox(height: 2),
                Text(
                  meta,
                  style: AppText.monoMd.copyWith(
                    fontSize: 12,
                    color: CgmaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          badge,
        ],
      ),
    );
  }
}
