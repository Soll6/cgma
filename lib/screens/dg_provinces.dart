import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

/// One provincial antenna line of the T4 subvention envelope.
class _ProvinceSubvention {
  const _ProvinceSubvention({
    required this.province,
    required this.antenna,
    required this.amountM,
    required this.availability,
    required this.recovery,
    required this.verdict,
  });

  final String province;
  final String antenna;
  final double amountM;
  final double availability;
  final double recovery;
  final String verdict;

  bool get underTension => verdict != 'Conforme';

  String get amountLabel => '${amountM.toStringAsFixed(1).replaceAll('.', ',')} M';

  String get availabilityLabel => '${availability.toStringAsFixed(1).replaceAll('.', ',')} %';

  String get recoveryLabel => '${recovery.toStringAsFixed(1).replaceAll('.', ',')} %';
}

const _allProvinces = 'Toutes les provinces';

const _provinces = <_ProvinceSubvention>[
  _ProvinceSubvention(province: 'Estuaire', antenna: 'Libreville / Ntoum', amountM: 31.4, availability: 88.1, recovery: 96.4, verdict: 'Conforme'),
  _ProvinceSubvention(province: 'Woleu-Ntem', antenna: 'Oyem', amountM: 24.8, availability: 85.0, recovery: 93.8, verdict: 'Conforme'),
  _ProvinceSubvention(province: 'Ngounié', antenna: 'Mouila', amountM: 18.2, availability: 79.2, recovery: 91.0, verdict: '1 OT hors SLA'),
  _ProvinceSubvention(province: 'Haut-Ogooué', antenna: 'Franceville', amountM: 14.6, availability: 89.5, recovery: 95.2, verdict: 'Conforme'),
  _ProvinceSubvention(province: 'Moyen-Ogooué', antenna: 'Lambaréné', amountM: 2.2, availability: 81.3, recovery: 88.6, verdict: 'Sous tension'),
  _ProvinceSubvention(province: 'Ogooué-Maritime', antenna: 'Port-Gentil', amountM: 2.8, availability: 81.3, recovery: 89.9, verdict: 'Sous tension'),
  _ProvinceSubvention(province: 'Nyanga', antenna: 'Tchibanga', amountM: 2.0, availability: 87.5, recovery: 92.4, verdict: 'Conforme'),
  _ProvinceSubvention(province: 'Ogooué-Ivindo', antenna: 'Makokou', amountM: 1.2, availability: 86.7, recovery: 90.1, verdict: 'Conforme'),
  _ProvinceSubvention(province: 'Ogooué-Lolo', antenna: 'Koulamoutou', amountM: 1.2, availability: 92.9, recovery: 97.0, verdict: 'Conforme'),
];

/// One DG decision item on an antenna under tension.
class _Arbitrage {
  const _Arbitrage({
    required this.title,
    required this.detail,
    required this.amount,
    required this.icon,
    required this.tone,
    required this.actionLabel,
    required this.confirmation,
  });

  final String title;
  final String detail;
  final String amount;
  final IconData icon;
  final CgmaBadgeTone tone;
  final String actionLabel;
  final String confirmation;
}

const _arbitrages = <_Arbitrage>[
  _Arbitrage(
    title: 'Réallocation 1,5 M FCFA vers la Ngounié',
    detail: 'Mouila : 1 OT hors SLA (84 h) et disponibilité 79,2 %. Renforcer l\'atelier de réparation.',
    amount: '1,5 M FCFA',
    icon: Icons.swap_horiz,
    tone: CgmaBadgeTone.danger,
    actionLabel: 'Instruire',
    confirmation: 'Dossier de réallocation Ngounié ouvert pour instruction DG.',
  ),
  _Arbitrage(
    title: 'Plan de maintenance Moyen-Ogooué',
    detail: 'Lambaréné : disponibilité 81,3 %. Révision préventive de 4 machines avant fin T4.',
    amount: '0,8 M FCFA',
    icon: Icons.build_outlined,
    tone: CgmaBadgeTone.warning,
    actionLabel: 'Programmer',
    confirmation: 'Plan de maintenance Lambaréné programmé pour validation du responsable d\'antenne.',
  ),
  _Arbitrage(
    title: 'Audit recouvrement Ogooué-Maritime',
    detail: 'Port-Gentil : recouvrement 89,9 % et 1,4 M FCFA de créances au-delà de 30 jours.',
    amount: '1,4 M FCFA',
    icon: Icons.fact_check_outlined,
    tone: CgmaBadgeTone.warning,
    actionLabel: 'Lancer l\'audit',
    confirmation: 'Audit de recouvrement Port-Gentil notifié à la direction financière.',
  ),
];

CgmaBadgeTone _verdictTone(String verdict) {
  switch (verdict) {
    case 'Conforme':
      return CgmaBadgeTone.success;
    case 'Sous tension':
      return CgmaBadgeTone.warning;
    default:
      return CgmaBadgeTone.danger;
  }
}

class DgProvincesScreen extends StatefulWidget {
  const DgProvincesScreen({super.key});

  @override
  State<DgProvincesScreen> createState() => _DgProvincesScreenState();
}

class _DgProvincesScreenState extends State<DgProvincesScreen> {
  int _filter = 0;
  String _provinceFilter = _allProvinces;

  List<String> get _provinceOptions => [_allProvinces, for (final province in _provinces) province.province];

  List<_ProvinceSubvention> get _visibleProvinces {
    var list = _provinces;
    if (_filter == 1) list = list.where((province) => province.underTension).toList();
    if (_filter == 2) list = list.where((province) => !province.underTension).toList();
    if (_provinceFilter != _allProvinces) list = list.where((province) => province.province == _provinceFilter).toList();
    return list;
  }

  Color _barColor(_ProvinceSubvention province) {
    if (province.verdict == '1 OT hors SLA') return CgmaColors.error;
    if (province.underTension) return CgmaColors.warning;
    return CgmaColors.primary;
  }

  Color _availabilityColor(_ProvinceSubvention province) {
    if (province.verdict == '1 OT hors SLA') return CgmaColors.error;
    if (province.availability < 85) return CgmaColors.warning;
    return CgmaColors.onSurface;
  }

  Color? _rowBackground(_ProvinceSubvention province) {
    if (province.verdict == '1 OT hors SLA') return CgmaColors.errorContainer.withValues(alpha: 0.35);
    if (province.underTension) return CgmaColors.warningContainer.withValues(alpha: 0.28);
    return null;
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
      navItems: [
        PortalNavItem(label: 'Accueil', route: Routes.dgHome, icon: Icons.dashboard_outlined),
        PortalNavItem(label: 'Alertes SLA', route: Routes.dgSla, icon: Icons.timer_outlined),
        PortalNavItem(label: 'Achats > 500k', route: Routes.dgAchats, icon: Icons.approval_outlined),
        PortalNavItem(label: 'Subventions & antennes', route: Routes.dgProvinces, icon: Icons.insights_outlined),
        PortalNavItem(label: 'Rapports', route: Routes.dgRapports, icon: Icons.description_outlined),
      ],
      activeLabel: 'Subventions & antennes',
      accountName: 'Dr. J.-B. Ndong',
      accountRole: 'Directeur Général · Siège',
      onAccountTap: () => Navigator.of(context).pushReplacementNamed(Routes.profileDg),
      footerLeft: 'Centre Gabonais de Machines Agricoles (CGMA) · Direction Générale',
      footerRight: 'Pilotage national · 9 antennes provinciales · +241 01 76 42 10',
      banner: PageBanner(
        leading: const BannerEyebrow(
          'Subventions publiques · T4 2026',
          icon: Icons.account_balance_outlined,
          tone: CgmaBadgeTone.success,
        ),
        title: 'Subventions & performance des 9 antennes',
        subtitle:
            'Suivi des dotations publiques, de la disponibilité du parc et du recouvrement par province, avec arbitrages de la Direction Générale.',
        trailing: Text(
          'Enveloppe : 125,0 M FCFA',
          style: AppText.monoMd.copyWith(color: CgmaColors.primary, fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildKpis(),
          _buildSubventionsTable(),
          _buildArbitrationSpace(),
        ],
      ),
    );
  }

  Widget _buildKpis() {
    return ContentSection(
      background: CgmaColors.surfaceContainerLow,
      bottomBorder: true,
      vertical: 40,
      child: ResponsiveGrid(
        columns: 5,
        tabletColumns: 2,
        mobileColumns: 1,
        spacing: 16,
        runSpacing: 16,
        children: const [
          KpiCard(
            label: 'Subventions engagées T4',
            footnote: 'Enveloppe : 125,0 M FCFA',
            value: '98,4 M FCFA',
            badge: '78,7 %',
            badgeTone: CgmaBadgeTone.secondary,
            icon: Icons.account_balance_outlined,
            compactValue: true,
          ),
          KpiCard(
            label: 'Disponibilité moyenne',
            footnote: '216 / 250 machines',
            value: '86,4 %',
            badge: '+1,8 pt',
            badgeTone: CgmaBadgeTone.success,
            icon: Icons.agriculture_outlined,
            compactValue: true,
          ),
          KpiCard(
            label: 'Recouvrement',
            footnote: 'Cible contractuelle 95 %',
            value: '94,7 %',
            badge: '+2,1 pt',
            badgeTone: CgmaBadgeTone.success,
            icon: Icons.payments_outlined,
            compactValue: true,
          ),
          KpiCard(
            label: 'Antennes suivies',
            footnote: 'Périmètre national · 250 machines',
            value: '9',
            badge: 'Toutes actives',
            badgeTone: CgmaBadgeTone.neutral,
            icon: Icons.hub_outlined,
            compactValue: true,
          ),
          KpiCard(
            label: 'Créances > 30 j',
            footnote: 'Dont 2 antennes en retard',
            value: '7,9 M FCFA',
            badge: 'À recouvrer',
            badgeTone: CgmaBadgeTone.warning,
            icon: Icons.warning_amber_rounded,
            valueColor: CgmaColors.warning,
            compactValue: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSubventionsTable() {
    final visible = _visibleProvinces;
    return ContentSection(
      vertical: 48,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Enveloppe & performance par antenne',
            subtitle: 'Subvention T4 attribuée, disponibilité du parc et taux de recouvrement consolidés par province.',
            trailing: CgmaBadge('T4 2026 · ${visible.length} / 9 antennes', tone: CgmaBadgeTone.success),
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 12,
            children: [
              FilterPills(
                labels: const ['Toutes (9)', 'Sous tension (3)', 'Conformes (6)'],
                onChanged: (index) => setState(() => _filter = index),
              ),
              SizedBox(
                width: 260,
                child: CgmaDropdown(
                  value: _provinceFilter,
                  options: _provinceOptions,
                  icon: Icons.location_city_outlined,
                  onChanged: (value) => setState(() => _provinceFilter = value),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (visible.isEmpty)
            const OutlineBox(child: Text('Aucune antenne ne correspond à ce filtre.'))
          else
            CgmaTable(
              headers: const ['Province (antenne)', 'Subvention T4', 'Disponibilité', 'Recouvrement', 'Verdict'],
              flex: const [4, 2, 2, 2, 2],
              minWidth: 860,
              rowBackgrounds: [for (final province in visible) _rowBackground(province)],
              rows: [
                for (final province in visible)
                  [
                    cellStack(province.province, secondary: province.antenna),
                    Text(
                      '${province.amountLabel} FCFA',
                      style: AppText.monoMd.copyWith(color: CgmaColors.primary, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      province.availabilityLabel,
                      style: AppText.monoMd.copyWith(
                        color: _availabilityColor(province),
                        fontWeight: province.availability < 85 ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                    Text(province.recoveryLabel, style: AppText.monoMd),
                    CgmaBadge(province.verdict, tone: _verdictTone(province.verdict)),
                  ],
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildAllocationCard() {
    return CgmaCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('Répartition de l\'enveloppe T4', style: AppText.titleLg)),
              const SizedBox(width: 8),
              const CgmaBadge('125,0 M FCFA', tone: CgmaBadgeTone.neutral),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Subvention engagée par province, rapportée à l\'enveloppe nationale T4.',
            style: AppText.bodySm.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          for (final province in _provinces) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${province.province} (${province.antenna})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w500),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${province.amountLabel} FCFA',
                  style: AppText.monoMd.copyWith(color: CgmaColors.primary, fontWeight: FontWeight.w600, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 4),
            CgmaProgressBar(value: province.amountM / 125, color: _barColor(province), height: 8),
            const SizedBox(height: 10),
          ],
          const Divider(height: 16),
          Row(
            children: [
              Expanded(child: Text('Total engagé', style: AppText.labelLg)),
              Text(
                '98,4 M / 125,0 M FCFA',
                style: AppText.monoMd.copyWith(color: CgmaColors.primary, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildArbitrationsCard() {
    return CgmaCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('Arbitrages à rendre', style: AppText.titleLg)),
              const SizedBox(width: 8),
              const CgmaBadge('3 en attente', tone: CgmaBadgeTone.warning),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Décisions de la Direction Générale sur les antennes sous tension.',
            style: AppText.bodySm.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < _arbitrages.length; i++) ...[
            if (i > 0) const Divider(height: 24),
            _arbitrageItem(_arbitrages[i]),
          ],
          const SizedBox(height: 20),
          CgmaButton(
            label: 'Générer la note de subventions',
            icon: Icons.request_quote_outlined,
            expand: true,
            onPressed: () => showCgmaMessage(
              context,
              'Note de subventions T4 2026 générée et transmise au secrétariat de la DG.',
            ),
          ),
        ],
      ),
    );
  }

  Widget _arbitrageItem(_Arbitrage item) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconTile(item.icon, size: 34),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, style: AppText.labelLg),
                  const SizedBox(height: 2),
                  Text(item.detail, style: AppText.bodySm.copyWith(color: CgmaColors.onSurfaceVariant)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            CgmaBadge(item.amount, tone: item.tone, icon: Icons.payments_outlined),
            CgmaButton(
              label: item.actionLabel,
              compact: true,
              variant: CgmaButtonVariant.secondary,
              onPressed: () => showCgmaMessage(context, item.confirmation),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildArbitrationSpace() {
    final allocation = _buildAllocationCard();
    final arbitrations = _buildArbitrationsCard();
    return ContentSection(
      background: CgmaColors.surfaceContainerLow,
      topBorder: true,
      vertical: 48,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(
            title: 'Répartition & arbitrages',
            subtitle: 'Suivi de l\'enveloppe consommée et décisions en attente de la Direction Générale.',
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 960) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [allocation, const SizedBox(height: 24), arbitrations],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 6, child: allocation),
                  const SizedBox(width: 24),
                  Expanded(flex: 6, child: arbitrations),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          const CgmaCallout(
            tone: CgmaBadgeTone.warning,
            icon: Icons.warning_amber_rounded,
            title: '3 antennes sous tension',
            child: Text(
              'Ngounié (Mouila), Moyen-Ogooué (Lambaréné) et Ogooué-Maritime (Port-Gentil) : disponibilité < 85 % ou OT hors SLA. Arbitrages requis avant le 22/12/2026.',
            ),
          ),
        ],
      ),
    );
  }
}
