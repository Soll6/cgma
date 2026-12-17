import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

class _SlaCase {
  const _SlaCase({
    required this.code,
    required this.antenna,
    required this.province,
    required this.machine,
    required this.motive,
    required this.duration,
    required this.hours,
    required this.status,
  });

  final String code;
  final String antenna;
  final String province;
  final String machine;
  final String motive;
  final String duration;
  final double hours;
  final String status;

  bool get overSla => status == 'Hors SLA';
  bool get closed => status == 'Clôturé';
  double get loadRatio => (hours / 72).clamp(0.0, 1.0).toDouble();
}

const _slaCases = <_SlaCase>[
  _SlaCase(
    code: 'OT-NGO-019',
    antenna: 'Ngounié (Mouila)',
    province: 'Ngounié',
    machine: 'Tracteur 75 CV',
    motive: 'Embrayage hors service',
    duration: '84 h (+12 h)',
    hours: 84,
    status: 'Hors SLA',
  ),
  _SlaCase(
    code: 'OT-EST-118',
    antenna: 'Estuaire (Ntoum)',
    province: 'Estuaire',
    machine: 'Tracteur 90 CV',
    motive: 'Fuite pompe injection',
    duration: '76 h (+4 h)',
    hours: 76,
    status: 'Hors SLA',
  ),
  _SlaCase(
    code: 'OT-WOL-044',
    antenna: 'Woleu-Ntem (Oyem)',
    province: 'Woleu-Ntem',
    machine: 'Moissonneuse',
    motive: 'Boîte de transfert',
    duration: '68 h / 72 h',
    hours: 68,
    status: 'Sous alerte',
  ),
  _SlaCase(
    code: 'OT-HOG-021',
    antenna: 'Haut-Ogooué (Franceville)',
    province: 'Haut-Ogooué',
    machine: 'Charrue 4 socs',
    motive: 'Soc fissuré',
    duration: '54 h / 72 h',
    hours: 54,
    status: 'Sous alerte',
  ),
  _SlaCase(
    code: 'OT-MOY-007',
    antenna: 'Moyen-Ogooué (Lambaréné)',
    province: 'Moyen-Ogooué',
    machine: 'Remorque 6T',
    motive: 'Freins révisés',
    duration: '61 h',
    hours: 61,
    status: 'Clôturé',
  ),
];

const _statusFilters = <String>['Tous', 'Hors SLA', 'Sous alerte', 'Clôturés'];

const _antennaOptions = <String>[
  'Toutes les antennes',
  'Ngounié',
  'Estuaire',
  'Woleu-Ntem',
  'Haut-Ogooué',
  'Moyen-Ogooué',
];

Color _statusColor(String status) => switch (status) {
  'Hors SLA' => CgmaColors.error,
  'Sous alerte' => CgmaColors.warning,
  'Clôturé' => CgmaColors.success,
  _ => CgmaColors.onSurfaceVariant,
};

CgmaBadgeTone _statusTone(String status) => switch (status) {
  'Hors SLA' => CgmaBadgeTone.danger,
  'Sous alerte' => CgmaBadgeTone.warning,
  'Clôturé' => CgmaBadgeTone.success,
  _ => CgmaBadgeTone.neutral,
};

Color _toneContainer(CgmaBadgeTone tone) => switch (tone) {
  CgmaBadgeTone.warning => CgmaColors.warningContainer,
  CgmaBadgeTone.danger => CgmaColors.errorContainer,
  CgmaBadgeTone.success => CgmaColors.successContainer,
  _ => CgmaColors.surfaceContainer,
};

Color _toneForeground(CgmaBadgeTone tone) => switch (tone) {
  CgmaBadgeTone.warning => CgmaColors.onWarningContainer,
  CgmaBadgeTone.danger => CgmaColors.onErrorContainer,
  CgmaBadgeTone.success => CgmaColors.onSuccessContainer,
  _ => CgmaColors.onSurfaceVariant,
};

class _EscalationStep {
  const _EscalationStep(
    this.threshold,
    this.title,
    this.detail,
    this.tone,
    this.icon,
  );

  final String threshold;
  final String title;
  final String detail;
  final CgmaBadgeTone tone;
  final IconData icon;
}

const _escalationSteps = <_EscalationStep>[
  _EscalationStep(
    '60 h',
    'Alerte automatique',
    'Le moniteur SLA notifie le responsable d\'antenne et l\'atelier de maintenance.',
    CgmaBadgeTone.warning,
    Icons.notifications_active_outlined,
  ),
  _EscalationStep(
    '72 h',
    'Plafond contractuel',
    'Dépassement du plafond : notification du Responsable d\'antenne et revue par la DG.',
    CgmaBadgeTone.danger,
    Icons.timer_off_outlined,
  ),
  _EscalationStep(
    '84 h',
    'Arbitrage DG',
    'Arbitrage du Directeur Général, réaffectation de l\'OT et engagement des moyens.',
    CgmaBadgeTone.danger,
    Icons.gavel_outlined,
  ),
];

class _AntennaLoad {
  const _AntennaLoad(this.antenna, this.detail, this.hours);

  final String antenna;
  final String detail;
  final int hours;
}

const _antennaLoads = <_AntennaLoad>[
  _AntennaLoad('Ngounié', '2 OT · max 84 h', 84),
  _AntennaLoad('Estuaire', '3 OT · max 76 h', 76),
  _AntennaLoad('Woleu-Ntem', '1 OT · 68 h', 68),
  _AntennaLoad('Haut-Ogooué', '1 OT · 54 h', 54),
];

class _JournalEntry {
  const _JournalEntry(
    this.stamp,
    this.code,
    this.event,
    this.actor,
    this.status,
    this.tone,
  );

  final String stamp;
  final String code;
  final String event;
  final String actor;
  final String status;
  final CgmaBadgeTone tone;
}

const _journalEntries = <_JournalEntry>[
  _JournalEntry(
    '12/12/2026 · 14:20',
    'OT-NGO-019',
    'Dépassement 84 h · arbitrage DG demandé',
    'Direction Générale',
    'Arbitrage DG',
    CgmaBadgeTone.danger,
  ),
  _JournalEntry(
    '10/12/2026 · 09:05',
    'OT-EST-118',
    'Notification 72 h au Responsable d\'antenne',
    'Moniteur SLA',
    'Notifié',
    CgmaBadgeTone.warning,
  ),
  _JournalEntry(
    '06/12/2026 · 16:40',
    'OT-WOL-044',
    'Réaffectation atelier Oyem · délai révisé',
    'Resp. Woleu-Ntem',
    'Réaffecté',
    CgmaBadgeTone.success,
  ),
];

class DgSlaScreen extends StatefulWidget {
  const DgSlaScreen({super.key});

  @override
  State<DgSlaScreen> createState() => _DgSlaScreenState();
}

class _DgSlaScreenState extends State<DgSlaScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _search = '';
  String _antenna = _antennaOptions.first;
  int _statusFilter = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matchesStatus(_SlaCase slaCase) => switch (_statusFilter) {
    1 => slaCase.overSla,
    2 => slaCase.status == 'Sous alerte',
    3 => slaCase.closed,
    _ => true,
  };

  bool _matches(_SlaCase slaCase) {
    if (_antenna != _antennaOptions.first && slaCase.province != _antenna) {
      return false;
    }
    if (!_matchesStatus(slaCase)) return false;
    final query = _search.trim().toLowerCase();
    if (query.isEmpty) return true;
    return slaCase.code.toLowerCase().contains(query) ||
        slaCase.antenna.toLowerCase().contains(query) ||
        slaCase.machine.toLowerCase().contains(query) ||
        slaCase.motive.toLowerCase().contains(query);
  }

  List<_SlaCase> get _filtered => _slaCases.where(_matches).toList();

  void _escalate(_SlaCase slaCase) {
    showCgmaMessage(
      context,
      'OT ${slaCase.code} escaladé au comité SLA de la Direction Générale (${slaCase.province}).',
    );
  }

  void _showDetail(_SlaCase slaCase) {
    showCgmaMessage(
      context,
      'Détail ${slaCase.code} : ${slaCase.machine} · ${slaCase.duration} · ${slaCase.status}.',
    );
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
      activeLabel: 'Alertes SLA',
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
          'Moniteur SLA · plafond contractuel 72 h',
          icon: Icons.timer_outlined,
          tone: CgmaBadgeTone.danger,
        ),
        title: 'Alertes SLA & retards de maintenance',
        subtitle: 'Suivi en temps réel des ordres de travail des 9 antennes provinciales : dépassements du plafond contractuel de 72 h, alertes à 60 h et arbitrages de la Direction Générale.',
        trailing: Text(
          'Consolidation : Décembre 2026',
          style: AppText.monoMd.copyWith(color: CgmaColors.onSurfaceVariant),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildKpis(),
          ContentSection(vertical: 40, child: _buildIncidentQueue()),
          ContentSection(
            background: CgmaColors.surfaceContainerLow,
            topBorder: true,
            vertical: 40,
            child: _buildEscalationAndLoad(),
          ),
          ContentSection(vertical: 40, child: _buildJournal()),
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
            label: 'Dépassements du plafond',
            footnote: 'Plafond contractuel : 72 h',
            value: '2 dépassements actifs',
            badge: 'Hors SLA',
            badgeTone: CgmaBadgeTone.danger,
            icon: Icons.timer_off_outlined,
            valueColor: CgmaColors.error,
            compactValue: true,
          ),
          KpiCard(
            label: 'Alertes en cours',
            footnote: 'Notification automatique dès 60 h',
            value: '2 OT sous alerte',
            badge: '≥ 60 h',
            badgeTone: CgmaBadgeTone.warning,
            icon: Icons.notifications_active_outlined,
            valueColor: CgmaColors.warning,
            compactValue: true,
          ),
          KpiCard(
            label: 'Pire délai constaté',
            footnote: 'OT-NGO-019 · Mouila',
            value: '84 h',
            badge: 'Ngounié',
            badgeTone: CgmaBadgeTone.danger,
            icon: Icons.hourglass_bottom_outlined,
            valueColor: CgmaColors.error,
            compactValue: true,
          ),
          KpiCard(
            label: 'OT clos dans les délais',
            footnote: 'T4 2026 · 9 antennes',
            value: '96,4 %',
            badge: '+1,2 pt',
            badgeTone: CgmaBadgeTone.success,
            icon: Icons.task_alt_outlined,
            iconColor: CgmaColors.success,
            valueColor: CgmaColors.success,
            compactValue: true,
          ),
        ],
      ),
    );
  }

  Widget _buildIncidentQueue() {
    final filtered = _filtered;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'File des ordres de travail',
          subtitle: 'Priorisation par dépassement du plafond de 72 h, puis par ancienneté d\'immobilisation.',
          trailing: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              const CgmaBadge('2 hors SLA', tone: CgmaBadgeTone.danger),
              CgmaBadge(
                '${filtered.length} OT affichés',
                tone: CgmaBadgeTone.neutral,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _buildFilters(),
        const SizedBox(height: 16),
        if (filtered.isEmpty)
          const OutlineBox(
            child: Text('Aucun ordre de travail ne correspond à ces filtres.'),
          )
        else
          CgmaTable(
            headers: const [
              'OT & Antenne',
              'Machine & motif',
              'Durée',
              'Criticité',
              'Action',
            ],
            flex: const [3, 4, 2, 2, 3],
            minWidth: 900,
            rows: [
              for (final slaCase in filtered)
                [
                  cellStack(
                    slaCase.code,
                    secondary: slaCase.antenna,
                    mono: true,
                  ),
                  cellStack(slaCase.machine, secondary: slaCase.motive),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        slaCase.duration,
                        style: AppText.monoMd.copyWith(
                          color: _statusColor(slaCase.status),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 5),
                      CgmaProgressBar(
                        value: slaCase.loadRatio,
                        color: _statusColor(slaCase.status),
                        height: 4,
                      ),
                    ],
                  ),
                  CgmaBadge(slaCase.status, tone: _statusTone(slaCase.status)),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      if (!slaCase.closed)
                        CgmaButton(
                          label: 'Escalader',
                          compact: true,
                          onPressed: () => _escalate(slaCase),
                        ),
                      CgmaButton(
                        label: 'Détail',
                        variant: CgmaButtonVariant.secondary,
                        compact: true,
                        onPressed: () => _showDetail(slaCase),
                      ),
                    ],
                  ),
                ],
            ],
          ),
      ],
    );
  }

  Widget _buildFilters() {
    final pills = FilterPills(
      labels: _statusFilters,
      initialIndex: _statusFilter,
      onChanged: (index) => setState(() => _statusFilter = index),
    );
    final antenna = CgmaDropdown(
      value: _antenna,
      options: _antennaOptions,
      icon: Icons.location_on_outlined,
      onChanged: (value) => setState(() => _antenna = value),
    );
    final search = CgmaInput(
      controller: _searchController,
      hint: 'Rechercher OT, antenne, machine…',
      prefixIcon: Icons.search,
      onChanged: (value) => setState(() => _search = value),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 760) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              pills,
              const SizedBox(height: 12),
              antenna,
              const SizedBox(height: 12),
              search,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: pills),
            const SizedBox(width: 12),
            SizedBox(width: 220, child: antenna),
            const SizedBox(width: 12),
            SizedBox(width: 260, child: search),
          ],
        );
      },
    );
  }

  Widget _buildEscalationAndLoad() {
    final policy = _buildPolicyCard();
    final load = _buildLoadCard();
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 860) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [policy, const SizedBox(height: 20), load],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: policy),
            const SizedBox(width: 20),
            Expanded(child: load),
          ],
        );
      },
    );
  }

  Widget _buildPolicyCard() {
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
              Text('Politique d\'escalade', style: AppText.titleLg),
              const CgmaBadge('72 h contractuel', tone: CgmaBadgeTone.danger),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Trois paliers déclenchent automatiquement la procédure nationale.',
            style: AppText.bodySm.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
          for (var i = 0; i < _escalationSteps.length; i++) ...[
            if (i > 0) const Divider(height: 20),
            _stepRow(_escalationSteps[i]),
          ],
          const SizedBox(height: 16),
          const CgmaCallout(
            icon: Icons.gavel_outlined,
            tone: CgmaBadgeTone.warning,
            child: Text(
              'Au-delà de 84 h, l\'OT est réaffecté d\'office et le coût d\'immobilisation est imputé à l\'antenne.',
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepRow(_EscalationStep step) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconTile(
          step.icon,
          size: 38,
          background: _toneContainer(step.tone),
          color: _toneForeground(step.tone),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    step.threshold,
                    style: AppText.monoMd.copyWith(fontWeight: FontWeight.w700),
                  ),
                  CgmaBadge(step.title, tone: step.tone),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                step.detail,
                style: AppText.bodySm.copyWith(
                  color: CgmaColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLoadCard() {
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
              Text('Charge maintenance par antenne', style: AppText.titleLg),
              const CgmaBadge('Max 84 h', tone: CgmaBadgeTone.danger),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Délai maximal d\'immobilisation par antenne, sur l\'échelle du pire cas national (84 h).',
            style: AppText.bodySm.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
          for (var i = 0; i < _antennaLoads.length; i++) ...[
            if (i > 0) const Divider(height: 20),
            _loadRow(_antennaLoads[i]),
          ],
        ],
      ),
    );
  }

  Widget _loadRow(_AntennaLoad load) {
    final Color color;
    if (load.hours > 72) {
      color = CgmaColors.error;
    } else if (load.hours >= 60) {
      color = CgmaColors.warning;
    } else {
      color = CgmaColors.success;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(load.antenna, style: AppText.labelLg)),
            const SizedBox(width: 8),
            Text(
              load.detail,
              style: AppText.monoMd.copyWith(
                fontSize: 12,
                color: CgmaColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        CgmaProgressBar(value: load.hours / 84, color: color, height: 8),
      ],
    );
  }

  Widget _buildJournal() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Journal d\'escalade',
          subtitle: 'Historique horodaté des notifications, réaffectations et arbitrages de la Direction Générale.',
          trailing: const CgmaBadge(
            'Traçabilité DG',
            tone: CgmaBadgeTone.primary,
            icon: Icons.verified_outlined,
          ),
        ),
        const SizedBox(height: 16),
        CgmaTable(
          headers: const [
            'Horodatage (UTC+1)',
            'OT',
            'Événement',
            'Acteur',
            'Statut',
          ],
          flex: const [3, 2, 5, 3, 2],
          minWidth: 780,
          dense: true,
          rows: [
            for (final entry in _journalEntries)
              [
                Text(entry.stamp, style: AppText.monoMd.copyWith(fontSize: 12)),
                Text(entry.code, style: AppText.monoMd),
                Text(entry.event, style: AppText.bodyMd),
                Text(
                  entry.actor,
                  style: AppText.bodyMd.copyWith(
                    color: CgmaColors.onSurfaceVariant,
                  ),
                ),
                CgmaBadge(entry.status, tone: entry.tone),
              ],
          ],
        ),
      ],
    );
  }
}
