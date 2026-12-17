import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

class _SubventionLine {
  const _SubventionLine({
    required this.province,
    required this.antenna,
    required this.eligibles,
    required this.dotation,
    required this.decaisse,
    required this.taux,
    required this.tauxValue,
    this.review = false,
  });

  final String province;
  final String antenna;
  final int eligibles;
  final String dotation;
  final String decaisse;
  final String taux;
  final double tauxValue;
  final bool review;

  String get label => '$province — $antenna';
  String get status => review ? 'Revue pièces' : 'Conforme';
}

const _subventionLines = <_SubventionLine>[
  _SubventionLine(
    province: 'Estuaire',
    antenna: 'Ntoum',
    eligibles: 142,
    dotation: '32 000 000 FCFA',
    decaisse: '27 520 000 FCFA',
    taux: '86,0 %',
    tauxValue: 0.86,
  ),
  _SubventionLine(
    province: 'Woleu-Ntem',
    antenna: 'Oyem',
    eligibles: 118,
    dotation: '24 500 000 FCFA',
    decaisse: '20 090 000 FCFA',
    taux: '82,0 %',
    tauxValue: 0.82,
  ),
  _SubventionLine(
    province: 'Haut-Ogooué',
    antenna: 'Franceville',
    eligibles: 96,
    dotation: '22 000 000 FCFA',
    decaisse: '15 840 000 FCFA',
    taux: '72,0 %',
    tauxValue: 0.72,
    review: true,
  ),
  _SubventionLine(
    province: 'Ngounié',
    antenna: 'Mouila',
    eligibles: 89,
    dotation: '18 500 000 FCFA',
    decaisse: '14 430 000 FCFA',
    taux: '78,0 %',
    tauxValue: 0.78,
  ),
  _SubventionLine(
    province: 'Moyen-Ogooué',
    antenna: 'Lambaréné',
    eligibles: 74,
    dotation: '14 000 000 FCFA',
    decaisse: '10 920 000 FCFA',
    taux: '78,0 %',
    tauxValue: 0.78,
  ),
];

const _allAntennas = 'Toutes les antennes';

const _antennaOptions = <String>[
  _allAntennas,
  'Estuaire',
  'Woleu-Ntem',
  'Haut-Ogooué',
  'Ngounié',
  'Moyen-Ogooué',
];

class _Justificatif {
  const _Justificatif(this.name, this.detail, this.status, this.tone);

  final String name;
  final String detail;
  final String status;
  final CgmaBadgeTone tone;
}

class TutelleSubventionsScreen extends StatefulWidget {
  const TutelleSubventionsScreen({super.key});

  @override
  State<TutelleSubventionsScreen> createState() => _TutelleSubventionsScreenState();
}

class _TutelleSubventionsScreenState extends State<TutelleSubventionsScreen> {
  int _filter = 0;
  String _antenna = _allAntennas;
  String _selectedProvince = 'Estuaire';

  _SubventionLine get _selectedLine => _subventionLines.firstWhere(
        (line) => line.province == _selectedProvince,
        orElse: () => _subventionLines.first,
      );

  bool _matchesFilter(_SubventionLine line) => switch (_filter) {
        1 => !line.review,
        2 => line.review,
        _ => true,
      };

  List<_SubventionLine> get _visibleLines => [
        for (final line in _subventionLines)
          if (_matchesFilter(line) && (_antenna == _allAntennas || line.province == _antenna)) line,
      ];

  void _showDetails(_SubventionLine line) {
    setState(() => _selectedProvince = line.province);
    showCgmaMessage(context, 'Justificatifs de ${line.label} affichés en lecture seule.');
  }

  void _export() {
    showCgmaMessage(context, 'État des subventions T4 exporté · 5 antennes · empreinte SHA-256 jointe.');
  }

  void _consultDocuments() {
    showCgmaMessage(context, 'Pièces justificatives de ${_selectedLine.label} ouvertes en lecture seule.');
  }

  @override
  Widget build(BuildContext context) {
    final compactBrand = MediaQuery.sizeOf(context).width < 680;
    return PortalScaffold(
      portalLabel: compactBrand ? 'Tutelle' : 'Portail Tutelle & Auditeurs',
      topBarText: 'CGMA · Tutelle & Cour des Comptes · Contrôle Externe (Accès Lecture Seule)',
      topBarHotline: 'Chaîne SHA-256 intègre',
      topBarLocation: 'Libreville (UTC+1)',
      brandRoute: Routes.tutelleHome,
      navItems: const [
        PortalNavItem(label: 'Synthèse nationale', route: Routes.tutelleHome, icon: Icons.fact_check_outlined),
        PortalNavItem(label: 'Subventions', route: Routes.tutelleSubventions, icon: Icons.account_balance_wallet_outlined),
        PortalNavItem(label: 'Rapports trimestriels', route: Routes.tutelleRapports, icon: Icons.summarize_outlined),
        PortalNavItem(label: "Journal d'audit", route: Routes.tutelleAudit, icon: Icons.verified_user_outlined),
      ],
      activeLabel: 'Subventions',
      accountName: 'Insp. A. Mba',
      accountRole: 'Cour des Comptes · Tutelle',
      onAccountTap: () => Navigator.of(context).pushReplacementNamed(Routes.profileTutelle),
      footerLeft: 'CGMA — Centre Gabonais de Machinisme Agricole · Portail Tutelle & Auditeurs (Lecture Seule)',
      footerRight: 'Ministère de l\'Agriculture · Cour des Comptes · Libreville, Gabon',
      banner: PageBanner(
        leading: const BannerEyebrow(
          'Exécution des subventions publiques · T4 2026',
          icon: Icons.account_balance_wallet_outlined,
          tone: CgmaBadgeTone.success,
        ),
        title: 'Subventions publiques par province',
        subtitle: 'Exécution budgétaire des paliers subventionnés (Social 50 % et Intermédiaire 25 %) et conformité §4.4.',
        trailing: const Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            CgmaBadge('Périmètre : T4 2026 (Oct–Déc)', tone: CgmaBadgeTone.neutral),
            CgmaBadge('5 antennes prioritaires', tone: CgmaBadgeTone.outline),
          ],
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildKpis(),
          _buildWorkspace(),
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
        columns: 5,
        tabletColumns: 2,
        mobileColumns: 1,
        spacing: 16,
        runSpacing: 16,
        children: [
          KpiCard(
            label: 'Subventions décaissées',
            footnote: 'Sur 125,0 M FCFA dotés',
            value: '98,4 M FCFA',
            badge: '78,7 %',
            badgeTone: CgmaBadgeTone.success,
            icon: Icons.account_balance_wallet_outlined,
            compactValue: true,
          ),
          KpiCard(
            label: 'Meilleur taux d\'exécution',
            footnote: 'Estuaire — Ntoum',
            value: '86,0 %',
            badge: 'Conforme',
            badgeTone: CgmaBadgeTone.success,
            icon: Icons.trending_up,
            valueColor: CgmaColors.success,
            compactValue: true,
          ),
          KpiCard(
            label: 'Taux le plus bas',
            footnote: 'Haut-Ogooué — Franceville',
            value: '72,0 %',
            badge: 'Revue pièces',
            badgeTone: CgmaBadgeTone.info,
            icon: Icons.trending_down,
            valueColor: CgmaColors.info,
            compactValue: true,
          ),
          KpiCard(
            label: 'Antennes en revue de pièces',
            footnote: 'Échéance : 22/12/2026',
            value: '1',
            badge: 'À compléter',
            badgeTone: CgmaBadgeTone.warning,
            icon: Icons.pending_actions_outlined,
            valueColor: CgmaColors.warning,
            compactValue: true,
          ),
          KpiCard(
            label: 'Antennes prioritaires',
            footnote: 'Périmètre T4 2026',
            value: '5',
            badge: 'T4',
            badgeTone: CgmaBadgeTone.neutral,
            icon: Icons.location_city_outlined,
            compactValue: true,
          ),
        ],
      ),
    );
  }

  Widget _buildWorkspace() {
    return ContentSection(
      vertical: 40,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Exécution des subventions par antenne',
            subtitle:
                'Décaissements T4 rapportés aux dotations allouées aux 5 antennes prioritaires, avec contrôle de conformité §4.4.',
            trailing: CgmaButton(
              label: 'Exporter l\'état des subventions T4',
              icon: Icons.download_outlined,
              variant: CgmaButtonVariant.secondary,
              compact: true,
              onPressed: _export,
            ),
          ),
          const SizedBox(height: 16),
          _buildFilters(),
          const SizedBox(height: 16),
          _buildTable(),
          const SizedBox(height: 16),
          CgmaCallout(
            tone: CgmaBadgeTone.info,
            icon: Icons.info_outline,
            title: 'Haut-Ogooué · Franceville',
            child: Text(
              'Revue de pièces en cours : justificatifs de décaissement à compléter avant le 22/12/2026.',
            ),
          ),
          const SizedBox(height: 32),
          _buildControlsAndDocuments(),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final dropdownWidth = constraints.maxWidth < 280 ? constraints.maxWidth : 280.0;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilterPills(
              labels: const ['Toutes (5)', 'Conformes (4)', 'Revue pièces (1)'],
              initialIndex: _filter,
              onChanged: (index) => setState(() => _filter = index),
            ),
            SizedBox(
              width: dropdownWidth,
              child: CgmaDropdown(
                value: _antenna,
                options: _antennaOptions,
                icon: Icons.location_on_outlined,
                onChanged: (value) => setState(() => _antenna = value),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTable() {
    final lines = _visibleLines;
    if (lines.isEmpty) {
      return const OutlineBox(child: Text('Aucune antenne ne correspond à ce filtre.'));
    }
    return CgmaTable(
      headers: const ['Province / Antenne', 'Dotation T4', 'Décaissé', 'Taux', 'Conformité §4.4', 'Action'],
      flex: const [3, 2, 2, 2, 2, 1],
      minWidth: 980,
      rows: [
        for (final line in lines)
          [
            cellStack(line.label, secondary: '${line.eligibles} producteurs éligibles'),
            Text(line.dotation, style: AppText.monoMd),
            Text(
              line.decaisse,
              style: AppText.monoMd.copyWith(color: CgmaColors.primary, fontWeight: FontWeight.w600),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.taux, style: AppText.monoMd),
                const SizedBox(height: 4),
                CgmaProgressBar(
                  value: line.tauxValue,
                  height: 6,
                  color: line.review ? CgmaColors.warning : CgmaColors.primary,
                ),
              ],
            ),
            CgmaBadge(
              line.status,
              tone: line.review ? CgmaBadgeTone.info : CgmaBadgeTone.success,
              icon: line.review ? Icons.info_outline : Icons.check_circle_outline,
            ),
            CgmaButton(
              label: 'Détail',
              variant: CgmaButtonVariant.secondary,
              compact: true,
              onPressed: () => _showDetails(line),
            ),
          ],
      ],
    );
  }

  Widget _buildControlsAndDocuments() {
    final controls = _buildControlsCard();
    final documents = _buildDocumentsCard();
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 960) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [controls, const SizedBox(height: 24), documents],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 5, child: controls),
            const SizedBox(width: 28),
            Expanded(flex: 7, child: documents),
          ],
        );
      },
    );
  }

  Widget _buildControlsCard() {
    return CgmaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Contrôles §4.4', style: AppText.titleLg),
          const SizedBox(height: 4),
          Text(
            'Séparation des tâches vérifiée sur les antennes prioritaires.',
            style: AppText.bodySm.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          _controlRow(Icons.swap_horiz, 'Séparation magasin/validation', 'Aucun cumul détecté', 'Conforme'),
          const Divider(height: 1),
          _controlRow(Icons.badge_outlined, 'Formateur ≠ valideur', 'Incompatibilité contrôlée', 'Conforme'),
          const Divider(height: 1),
          _controlRow(Icons.gavel_outlined, 'Achats > 500k visés DG', 'Visa Direction Générale', 'OK'),
        ],
      ),
    );
  }

  Widget _controlRow(IconData icon, String label, String detail, String status) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: CgmaColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppText.labelLg),
                const SizedBox(height: 2),
                Text(
                  detail,
                  style: AppText.labelSm.copyWith(
                    color: CgmaColors.onSurfaceVariant,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          CgmaBadge(status, tone: CgmaBadgeTone.success, icon: Icons.check_circle_outline),
        ],
      ),
    );
  }

  Widget _buildDocumentsCard() {
    final line = _selectedLine;
    final review = line.review;
    final documents = <_Justificatif>[
      _Justificatif(
        'Bordereau de décaissement',
        'Émis par la caisse de l\'antenne',
        review ? 'En revue' : 'Validé',
        review ? CgmaBadgeTone.warning : CgmaBadgeTone.success,
      ),
      _Justificatif(
        'Facture fournisseur',
        'Référencée au marché T4 2026',
        review ? 'En revue' : 'Validée',
        review ? CgmaBadgeTone.warning : CgmaBadgeTone.success,
      ),
      _Justificatif(
        'Checklist retour parcelle',
        'Contrôle terrain signé',
        review ? 'À compléter' : 'Validée',
        review ? CgmaBadgeTone.warning : CgmaBadgeTone.success,
      ),
    ];
    return CgmaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Text('Justificatifs de l\'antenne sélectionnée', style: AppText.titleLg),
              CgmaBadge(line.province, tone: CgmaBadgeTone.primary),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${line.label} · ${line.eligibles} producteurs éligibles · ${line.decaisse} décaissés',
            style: AppText.bodySm.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < documents.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const IconTile(Icons.description_outlined, size: 34),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(documents[i].name, style: AppText.labelLg),
                        const SizedBox(height: 2),
                        Text(
                          documents[i].detail,
                          style: AppText.labelSm.copyWith(
                            color: CgmaColors.onSurfaceVariant,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  CgmaBadge(documents[i].status, tone: documents[i].tone),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
          CgmaButton(
            label: 'Consulter les pièces',
            icon: Icons.folder_open_outlined,
            expand: true,
            onPressed: _consultDocuments,
          ),
        ],
      ),
    );
  }
}
