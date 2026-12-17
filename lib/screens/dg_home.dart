import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

class _SlaIncident {
  const _SlaIncident(this.code, this.antenna, this.machine, this.duration, {required this.overSla});

  final String code;
  final String antenna;
  final String machine;
  final String duration;
  final bool overSla;

  String get status => overSla ? 'Hors SLA' : 'Sous alerte';
}

const _slaIncidents = <_SlaIncident>[
  _SlaIncident('OT-NGO-019', 'Ngounié (Mouila)', 'Tracteur 75 CV · Embrayage hors service', '84 h (+12 h)', overSla: true),
  _SlaIncident('OT-EST-118', 'Estuaire (Ntoum)', 'Tracteur 90 CV · Fuite pompe injection', '76 h (+4 h)', overSla: true),
  _SlaIncident('OT-WOL-044', 'Woleu-Ntem (Oyem)', 'Moissonneuse · Boîte de transfert', '68 h / 72 h', overSla: false),
];

class _PurchaseApproval {
  const _PurchaseApproval(this.code, this.antenna, this.item, this.amount);

  final String code;
  final String antenna;
  final String item;
  final String amount;
}

const _purchaseApprovals = <_PurchaseApproval>[
  _PurchaseApproval('DA-EST-089', 'Estuaire', 'Boîte de transfert Moissonneuse-batteuse', '1 250 000 FCFA'),
  _PurchaseApproval('DA-WOL-031', 'Woleu-Ntem', 'Lot de 12 pneumatiques agraires 16.9-34', '3 840 000 FCFA'),
  _PurchaseApproval('DA-HOG-014', 'Haut-Ogooué', 'Remorque agricole 6T (renouvellement)', '6 500 000 FCFA'),
];

class _ProvincePerformance {
  const _ProvincePerformance(this.name, this.amount, this.metrics, {required this.verdict, this.alert = false});

  final String name;
  final String amount;
  final String metrics;
  final String verdict;
  final bool alert;
}

const _provincePerformances = <_ProvincePerformance>[
  _ProvincePerformance('Estuaire (Libreville / Ntoum)', '31,4 M FCFA', 'Dispo : 88,1 % · Recouvrement : 96,4 %', verdict: 'Conforme'),
  _ProvincePerformance('Woleu-Ntem (Oyem)', '24,8 M FCFA', 'Dispo : 85,0 % · Recouvrement : 93,8 %', verdict: 'Conforme'),
  _ProvincePerformance('Ngounié (Mouila)', '18,2 M FCFA', 'Dispo : 79,2 % · Recouvrement : 91,0 %', verdict: '1 OT hors SLA', alert: true),
  _ProvincePerformance('Haut-Ogooué (Franceville)', '14,6 M FCFA', 'Dispo : 89,5 % · Recouvrement : 95,2 %', verdict: 'Conforme'),
];

class DgHomeScreen extends StatefulWidget {
  const DgHomeScreen({super.key});

  @override
  State<DgHomeScreen> createState() => _DgHomeScreenState();
}

class _DgHomeScreenState extends State<DgHomeScreen> {
  /// Visa decisions keyed by purchase request code: 0 = pending, 1 = approved, 2 = rejected.
  final Map<String, int> _decisions = {};
  bool _synthesisReady = false;

  void _decide(_PurchaseApproval approval, int decision) {
    setState(() => _decisions[approval.code] = decision);
    showCgmaMessage(
      context,
      decision == 1
          ? 'Demande ${approval.code} approuvée par la Direction Générale.'
          : 'Demande ${approval.code} rejetée par la Direction Générale.',
    );
  }

  void _generateSynthesis() {
    setState(() => _synthesisReady = true);
    showCgmaMessage(
      context,
      'Synthèse ministérielle T4 2026 compilée et archivée dans l\'espace Direction Générale.',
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
      navItems: [
        PortalNavItem(label: 'Accueil', route: Routes.dgHome, icon: Icons.dashboard_outlined),
        PortalNavItem(label: 'Alertes SLA', route: Routes.dgSla, icon: Icons.timer_outlined),
        PortalNavItem(label: 'Achats > 500k', route: Routes.dgAchats, icon: Icons.approval_outlined),
        PortalNavItem(label: 'Subventions & antennes', route: Routes.dgProvinces, icon: Icons.insights_outlined),
        PortalNavItem(label: 'Rapports', route: Routes.dgRapports, icon: Icons.description_outlined),
      ],
      activeLabel: 'Accueil',
      accountName: 'Dr. J.-B. Ndong',
      accountRole: 'Directeur Général · Siège',
      onAccountTap: () => Navigator.of(context).pushReplacementNamed(Routes.profileDg),
      footerLeft: 'Centre Gabonais de Machines Agricoles (CGMA) · Direction Générale',
      footerRight: 'Pilotage national · 9 antennes provinciales · +241 01 76 42 10',
      banner: PageBanner(
        leading: const BannerEyebrow(
          '2 dépassements SLA critiques · 3 achats > 500k à viser',
          icon: Icons.timeline_outlined,
          tone: CgmaBadgeTone.warning,
        ),
        title: 'Tableau de bord exécutif — Direction Générale',
        subtitle:
            'Supervision stratégique des 9 antennes provinciales : disponibilité du parc, heures facturées, recouvrement, subventions publiques et arbitrages critiques.',
        trailing: Text(
          'Consolidation : Décembre 2026',
          style: AppText.monoMd.copyWith(color: CgmaColors.onSurfaceVariant),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildKpis(),
          ContentSection(vertical: 48, child: _buildDecisionSpace()),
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
            label: 'Disponibilité parc',
            footnote: '216 / 250 machines',
            value: '86,4 %',
            badge: '+1,8 pt',
            badgeTone: CgmaBadgeTone.success,
            icon: Icons.agriculture_outlined,
            compactValue: true,
          ),
          KpiCard(
            label: 'Heures facturables',
            footnote: 'Obj. 15 500 h',
            value: '14 820 h',
            badge: '95,6 %',
            badgeTone: CgmaBadgeTone.neutral,
            icon: Icons.schedule_outlined,
            compactValue: true,
          ),
          _SparkKpiCard(
            label: 'Revenus encaissés',
            value: '142,8 M FCFA',
            valueColor: CgmaColors.primary,
            trend: '+11,4 %',
            trendTone: CgmaBadgeTone.success,
            sparkColor: CgmaColors.success,
            points: [
              Offset(2, 22),
              Offset(24, 18),
              Offset(48, 19),
              Offset(72, 12),
              Offset(96, 9),
              Offset(118, 3),
            ],
            footnote: 'Tendance 6 mois · vs M-1',
            highlighted: true,
          ),
          _SparkKpiCard(
            label: 'Recouvrement',
            value: '94,7 %',
            trend: '+2,1 pt',
            trendTone: CgmaBadgeTone.success,
            sparkColor: CgmaColors.secondary,
            points: [
              Offset(2, 20),
              Offset(24, 19),
              Offset(48, 15),
              Offset(72, 14),
              Offset(96, 10),
              Offset(118, 6),
            ],
            footnote: '7,9 M FCFA créances > 30 j',
            footnoteColor: CgmaColors.onWarningContainer,
          ),
          KpiCard(
            label: 'Subventions T4',
            footnote: 'FCFA engagés',
            value: '98,4 M',
            badge: '78,7 %',
            badgeTone: CgmaBadgeTone.secondary,
            icon: Icons.account_balance_outlined,
            iconColor: CgmaColors.secondary,
            compactValue: true,
          ),
        ],
      ),
    );
  }

  Widget _sectionHeading({required String title, required String subtitle, Widget? trailing}) {
    final text = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppText.headlineMd),
          const SizedBox(height: 4),
          Text(subtitle, style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant)),
        ],
      ),
    );
    if (trailing == null) return text;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: 16,
      runSpacing: 10,
      children: [text, trailing],
    );
  }

  Widget _buildDecisionSpace() {
    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSlaMonitor(),
        const SizedBox(height: 36),
        _buildApprovals(),
      ],
    );
    final right = _buildProvincePanel();
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 960) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [left, const SizedBox(height: 36), right],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 7, child: left),
            const SizedBox(width: 32),
            Expanded(flex: 5, child: right),
          ],
        );
      },
    );
  }

  Widget _buildSlaMonitor() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionHeading(
          title: 'Moniteur SLA & retards maintenance critiques',
          subtitle: 'Suivi en temps réel des ordres de travail dépassant le plafond contractuel de 72 heures.',
          trailing: const CgmaBadge('2 dépassements actifs', tone: CgmaBadgeTone.danger),
        ),
        const SizedBox(height: 16),
        CgmaTable(
          headers: const ['OT & Antenne', 'Machine & Motif', 'Durée', 'Criticité'],
          flex: const [3, 4, 2, 2],
          minWidth: 640,
          rows: [
            for (final incident in _slaIncidents)
              [
                cellStack(incident.code, secondary: incident.antenna, mono: true),
                Text(incident.machine, style: AppText.bodyMd),
                Text(
                  incident.duration,
                  style: AppText.monoMd.copyWith(
                    color: incident.overSla ? CgmaColors.error : CgmaColors.warning,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                CgmaBadge(
                  incident.status,
                  tone: incident.overSla ? CgmaBadgeTone.danger : CgmaBadgeTone.warning,
                ),
              ],
          ],
        ),
      ],
    );
  }

  Widget _buildApprovals() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionHeading(
          title: 'Approbations d\'achats hors seuil (> 500 000 FCFA)',
          subtitle:
              'Commandes stratégiques remontées par les responsables d\'antenne pour visa de la Direction Générale.',
        ),
        const SizedBox(height: 16),
        CgmaTable(
          headers: const ['Demande & Antenne', 'Objet de la commande', 'Montant TTC', 'Visa DG'],
          flex: const [3, 4, 2, 3],
          minWidth: 760,
          rows: [
            for (final approval in _purchaseApprovals)
              [
                cellStack(approval.code, secondary: approval.antenna, mono: true),
                Text(approval.item, style: AppText.bodyMd),
                Text(
                  approval.amount,
                  style: AppText.monoMd.copyWith(color: CgmaColors.primary, fontWeight: FontWeight.w600),
                ),
                switch (_decisions[approval.code] ?? 0) {
                  1 => const CgmaBadge('Approuvée DG', tone: CgmaBadgeTone.success, icon: Icons.check_circle_outline),
                  2 => const CgmaBadge('Rejetée', tone: CgmaBadgeTone.danger, icon: Icons.cancel_outlined),
                  _ => Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        CgmaButton(
                          label: 'Approuver',
                          compact: true,
                          onPressed: () => _decide(approval, 1),
                        ),
                        CgmaButton(
                          label: 'Rejeter',
                          variant: CgmaButtonVariant.secondary,
                          compact: true,
                          onPressed: () => _decide(approval, 2),
                        ),
                      ],
                    ),
                },
              ],
          ],
        ),
      ],
    );
  }

  Widget _buildProvincePanel() {
    return CgmaCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('Subventions & performance provinciale', style: AppText.titleLg)),
              const SizedBox(width: 10),
              const CgmaBadge('T4 2026', tone: CgmaBadgeTone.success),
            ],
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < _provincePerformances.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            _provinceRow(_provincePerformances[i]),
          ],
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: CgmaColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(CgmaRadius.base),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 4,
              children: [
                Text('Enveloppe subvention T4', style: AppText.labelLg),
                Text(
                  '98,4 M / 125,0 M FCFA',
                  style: AppText.monoMd.copyWith(color: CgmaColors.primary, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          CgmaButton(
            label: 'Générer la synthèse ministérielle',
            icon: Icons.summarize_outlined,
            expand: true,
            onPressed: _generateSynthesis,
          ),
          if (_synthesisReady) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: CgmaColors.successContainer,
                borderRadius: BorderRadius.circular(CgmaRadius.base),
              ),
              child: Text(
                'Synthèse ministérielle T4 2026 compilée et archivée dans l\'espace Direction Générale.',
                style: AppText.labelSm.copyWith(color: CgmaColors.onSuccessContainer),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _provinceRow(_ProvincePerformance province) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(province.name, style: AppText.labelLg)),
              const SizedBox(width: 12),
              Text(
                province.amount,
                style: AppText.monoMd.copyWith(color: CgmaColors.primary, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  province.metrics,
                  style: AppText.labelSm.copyWith(
                    color: CgmaColors.onSurfaceVariant,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                province.verdict,
                style: AppText.labelSm.copyWith(
                  color: province.alert ? CgmaColors.error : CgmaColors.onSuccessContainer,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SparkKpiCard extends StatelessWidget {
  const _SparkKpiCard({
    required this.label,
    required this.value,
    required this.trend,
    required this.trendTone,
    required this.sparkColor,
    required this.points,
    required this.footnote,
    this.valueColor,
    this.footnoteColor,
    this.highlighted = false,
  });

  final String label;
  final String value;
  final String trend;
  final CgmaBadgeTone trendTone;
  final Color sparkColor;
  final List<Offset> points;
  final String footnote;
  final Color? valueColor;
  final Color? footnoteColor;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return CgmaCard(
      padding: const EdgeInsets.all(20),
      borderColor: highlighted ? CgmaColors.primary : CgmaColors.outlineVariant,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AppText.titleMd.copyWith(
                    color: highlighted ? CgmaColors.primary : CgmaColors.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              CgmaBadge(trend, tone: trendTone, icon: Icons.trending_up),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: AppText.headlineMd.copyWith(
              color: valueColor ?? CgmaColors.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 24,
            width: double.infinity,
            child: CustomPaint(
              painter: _SparklinePainter(points: points, color: sparkColor),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            footnote,
            style: AppText.labelSm.copyWith(
              color: footnoteColor ?? CgmaColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({required this.points, required this.color});

  final List<Offset> points;
  final Color color;

  Offset _scaled(Offset p, Size size) => Offset(p.dx / 120 * size.width, p.dy / 26 * size.height);

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final line = Paint()
      ..color = color
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()..moveTo(_scaled(points.first, size).dx, _scaled(points.first, size).dy);
    for (final p in points.skip(1)) {
      final o = _scaled(p, size);
      path.lineTo(o.dx, o.dy);
    }
    canvas.drawPath(path, line);
    final last = _scaled(points.last, size);
    canvas.drawCircle(last, 2.8, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.points != points;
}
