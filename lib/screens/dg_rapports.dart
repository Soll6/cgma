import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

/// One institutional report of the DG reporting registry.
class _DgReport {
  const _DgReport({
    required this.title,
    required this.period,
    required this.format,
    required this.status,
    required this.date,
    required this.size,
    required this.fingerprint,
    required this.icon,
  });

  final String title;
  final String period;
  final String format;
  final String status;
  final String date;
  final String size;
  final String fingerprint;
  final IconData icon;

  bool get downloadable => status == 'Publié' || status == 'Archivé';

  CgmaBadgeTone get tone => switch (status) {
        'Publié' => CgmaBadgeTone.success,
        'En préparation' => CgmaBadgeTone.warning,
        _ => CgmaBadgeTone.neutral,
      };
}

const _reports = <_DgReport>[
  _DgReport(
    title: 'Synthèse ministérielle T4 2026',
    period: 'T4 2026',
    format: 'PDF',
    status: 'Publié',
    date: '15/12/2026',
    size: '2,4 Mo',
    fingerprint: '4f2a…9c1e',
    icon: Icons.description_outlined,
  ),
  _DgReport(
    title: 'Rapport de performance par antenne',
    period: 'T4 2026',
    format: 'PDF',
    status: 'En préparation',
    date: 'à publier 22/12/2026',
    size: 'En attente',
    fingerprint: 'non générée',
    icon: Icons.insights_outlined,
  ),
  _DgReport(
    title: 'Note de subventions & recouvrement',
    period: 'T4 2026',
    format: 'PDF',
    status: 'Publié',
    date: '12/12/2026',
    size: '1,1 Mo',
    fingerprint: '8b7c…41d0',
    icon: Icons.account_balance_outlined,
  ),
  _DgReport(
    title: 'Rapport d\'audit interne GMAO',
    period: 'Novembre 2026',
    format: 'PDF',
    status: 'Archivé',
    date: '30/11/2026',
    size: '3,8 Mo',
    fingerprint: 'c19e…7a22',
    icon: Icons.fact_check_outlined,
  ),
];

/// One entry of the controlled diffusion journal.
class _DiffusionEvent {
  const _DiffusionEvent({
    required this.timestamp,
    required this.title,
    required this.detail,
    required this.status,
    required this.tone,
    required this.color,
  });

  final String timestamp;
  final String title;
  final String detail;
  final String status;
  final CgmaBadgeTone tone;
  final Color color;
}

const _diffusionEvents = <_DiffusionEvent>[
  _DiffusionEvent(
    timestamp: '15/12/2026 · 12:26',
    title: 'Synthèse ministérielle T4 2026',
    detail: 'Ministère de l\'Agriculture · Portail sécurisé · SYN-DG-2026-T4-007',
    status: 'Diffusé',
    tone: CgmaBadgeTone.success,
    color: CgmaColors.success,
  ),
  _DiffusionEvent(
    timestamp: '12/12/2026 · 09:40',
    title: 'Note de subventions & recouvrement',
    detail: 'Tutelle & Auditeurs · E-mail certifié · 8b7c…41d0',
    status: 'Diffusé',
    tone: CgmaBadgeTone.success,
    color: CgmaColors.success,
  ),
  _DiffusionEvent(
    timestamp: '30/11/2026 · 17:05',
    title: 'Rapport d\'audit interne GMAO',
    detail: '9 antennes provinciales · Portail sécurisé · c19e…7a22',
    status: 'Archivé',
    tone: CgmaBadgeTone.neutral,
    color: CgmaColors.outline,
  ),
];

class DgRapportsScreen extends StatefulWidget {
  const DgRapportsScreen({super.key});

  @override
  State<DgRapportsScreen> createState() => _DgRapportsScreenState();
}

class _DgRapportsScreenState extends State<DgRapportsScreen> {
  static const _periods = ['T3 2026', 'T4 2026'];
  static const _channels = ['Portail sécurisé', 'E-mail certifié'];
  static const _recipientLabels = ['Ministère de l\'Agriculture', 'Tutelle & Auditeurs', '9 antennes provinciales'];

  String _period = 'T4 2026';
  String _channel = 'Portail sécurisé';
  bool _generated = false;
  final List<bool> _recipients = [true, true, true];

  String get _synthesisRef => _period == 'T4 2026' ? 'SYN-DG-2026-T4-007' : 'SYN-DG-2026-T3-006';

  void _generateSynthesis() {
    setState(() => _generated = true);
    showCgmaMessage(context, 'Synthèse ministérielle $_period générée · Réf. $_synthesisRef');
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
      activeLabel: 'Rapports',
      accountName: 'Dr. J.-B. Ndong',
      accountRole: 'Directeur Général · Siège',
      onAccountTap: () => Navigator.of(context).pushReplacementNamed(Routes.profileDg),
      footerLeft: 'Centre Gabonais de Machines Agricoles (CGMA) · Direction Générale',
      footerRight: 'Pilotage national · 9 antennes provinciales · +241 01 76 42 10',
      banner: PageBanner(
        leading: const BannerEyebrow(
          'Reporting institutionnel · Diffusion contrôlée',
          icon: Icons.description_outlined,
          tone: CgmaBadgeTone.neutral,
        ),
        title: 'Rapports & synthèse ministérielle',
        subtitle:
            'Synthèse trimestrielle pour le Ministère, rapports certifiés et journal de diffusion contrôlé par la Direction Générale.',
        trailing: Text(
          'T4 2026 · 4 documents',
          style: AppText.monoMd.copyWith(color: CgmaColors.onSurfaceVariant),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildKpis(),
          _buildReportsSection(),
          _buildDiffusionSection(),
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
        columns: 4,
        tabletColumns: 2,
        mobileColumns: 1,
        spacing: 16,
        runSpacing: 16,
        children: const [
          KpiCard(
            label: 'Rapports T4',
            footnote: 'Toutes synthèses confondues',
            value: '4',
            badge: 'Période en cours',
            badgeTone: CgmaBadgeTone.neutral,
            icon: Icons.description_outlined,
            compactValue: true,
          ),
          KpiCard(
            label: 'Publiés',
            footnote: 'Ministère + Tutelle',
            value: '2',
            badge: 'Diffusés',
            badgeTone: CgmaBadgeTone.success,
            icon: Icons.check_circle_outline,
            compactValue: true,
          ),
          KpiCard(
            label: 'En préparation',
            footnote: 'Rapport par antenne',
            value: '1',
            badge: '22/12/2026',
            badgeTone: CgmaBadgeTone.warning,
            icon: Icons.pending_actions_outlined,
            compactValue: true,
          ),
          KpiCard(
            label: 'Archivé',
            footnote: 'Audit interne GMAO',
            value: '1',
            badge: 'Novembre 2026',
            badgeTone: CgmaBadgeTone.neutral,
            icon: Icons.archive_outlined,
            compactValue: true,
          ),
        ],
      ),
    );
  }

  Widget _buildReportsSection() {
    return ContentSection(
      vertical: 48,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(
            title: 'Documents institutionnels',
            subtitle: 'Génération, certification et diffusion des rapports de la Direction Générale.',
            trailing: CgmaBadge('4 documents · T4 2026', tone: CgmaBadgeTone.neutral),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 180,
                child: CgmaDropdown(
                  value: _period,
                  options: _periods,
                  icon: Icons.calendar_month_outlined,
                  onChanged: (value) => setState(() {
                    _period = value;
                    _generated = false;
                  }),
                ),
              ),
              CgmaButton(
                label: 'Générer la synthèse ministérielle',
                icon: Icons.summarize_outlined,
                onPressed: _generateSynthesis,
              ),
            ],
          ),
          if (_generated) ...[
            const SizedBox(height: 16),
            CgmaCallout(
              tone: CgmaBadgeTone.success,
              icon: Icons.task_alt,
              title: 'Synthèse $_period générée · Réf. $_synthesisRef',
              child: const Text(
                'Document scellé par empreinte SHA-256, en attente de validation DG avant diffusion contrôlée.',
              ),
            ),
          ],
          const SizedBox(height: 24),
          for (var i = 0; i < _reports.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            _reportCard(_reports[i]),
          ],
          const SizedBox(height: 24),
          const CgmaCallout(
            tone: CgmaBadgeTone.info,
            icon: Icons.lock_outline,
            title: 'Rapports scellés & immuables',
            child: Text(
              'Chaque rapport est horodaté et hashé en SHA-256 (immuable). Seule la Direction Générale valide la publication et la diffusion.',
            ),
          ),
        ],
      ),
    );
  }

  Widget _reportCard(_DgReport report) {
    return CgmaCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconTile(report.icon, size: 38),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(report.title, style: AppText.titleMd),
                    const SizedBox(height: 2),
                    Text(
                      '${report.period} · ${report.date}',
                      style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w400),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              CgmaBadge(
                report.format,
                tone: report.format == 'PDF' ? CgmaBadgeTone.danger : CgmaBadgeTone.teal,
                icon: report.format == 'PDF' ? Icons.picture_as_pdf_outlined : Icons.table_chart_outlined,
              ),
              statusBadge(report.status, tone: report.tone),
              MetaPill(icon: Icons.inventory_2_outlined, label: report.size),
              MetaPill(icon: Icons.fingerprint, label: 'SHA-256 · ${report.fingerprint}'),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              CgmaButton(
                label: 'Télécharger',
                icon: Icons.download_outlined,
                compact: true,
                onPressed: report.downloadable
                    ? () => showCgmaMessage(context, 'Téléchargement de « ${report.title} » préparé (démonstration).')
                    : null,
              ),
              CgmaButton(
                label: 'Aperçu',
                icon: Icons.visibility_outlined,
                compact: true,
                variant: CgmaButtonVariant.secondary,
                onPressed: () => showCgmaMessage(
                  context,
                  report.downloadable
                      ? 'Aperçu de « ${report.title} » ouvert dans le volet documentaire (démonstration).'
                      : 'Aperçu indisponible : « ${report.title} » sera publié le 22/12/2026.',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDiffusionSection() {
    final diffusion = _buildDiffusionCard();
    final journal = _buildJournalCard();
    return ContentSection(
      background: CgmaColors.surfaceContainerLow,
      topBorder: true,
      vertical: 48,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 960) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [diffusion, const SizedBox(height: 24), journal],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 5, child: diffusion),
              const SizedBox(width: 24),
              Expanded(flex: 7, child: journal),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDiffusionCard() {
    final activeCount = _recipients.where((active) => active).length;
    return CgmaCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('Diffusion', style: AppText.titleLg)),
              const SizedBox(width: 8),
              CgmaBadge(
                '$activeCount / ${_recipients.length} actifs',
                tone: activeCount == _recipients.length ? CgmaBadgeTone.success : CgmaBadgeTone.warning,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Destinataires et canal de la synthèse ministérielle.',
            style: AppText.bodySm.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < _recipientLabels.length; i++)
            CgmaCheckRow(
              value: _recipients[i],
              label: _recipientLabels[i],
              onChanged: (value) => setState(() => _recipients[i] = value),
            ),
          const Divider(height: 24),
          Text('Canal de diffusion', style: AppText.labelLg),
          const SizedBox(height: 8),
          CgmaDropdown(
            value: _channel,
            options: _channels,
            icon: Icons.send_outlined,
            onChanged: (value) => setState(() => _channel = value),
          ),
          const SizedBox(height: 16),
          CgmaButton(
            label: 'Confirmer la diffusion',
            icon: Icons.check_circle_outline,
            expand: true,
            onPressed: activeCount == 0
                ? null
                : () => showCgmaMessage(context, 'Diffusion $_channel confirmée vers $activeCount destinataire(s).'),
          ),
        ],
      ),
    );
  }

  Widget _buildJournalCard() {
    return CgmaCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('Journal de diffusion', style: AppText.titleLg)),
              const SizedBox(width: 8),
              const CgmaBadge('3 événements', tone: CgmaBadgeTone.neutral),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Historique horodaté des envois contrôlés par la Direction Générale.',
            style: AppText.bodySm.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < _diffusionEvents.length; i++)
            _timelineEntry(_diffusionEvents[i], last: i == _diffusionEvents.length - 1),
        ],
      ),
    );
  }

  Widget _timelineEntry(_DiffusionEvent event, {required bool last}) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(top: 5),
                decoration: BoxDecoration(color: event.color, shape: BoxShape.circle),
              ),
              if (!last) Expanded(child: Container(width: 2, color: CgmaColors.outlineVariant)),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: Text(event.title, style: AppText.labelLg)),
                      const SizedBox(width: 8),
                      CgmaBadge(event.status, tone: event.tone),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    event.timestamp,
                    style: AppText.monoMd.copyWith(fontSize: 12, color: CgmaColors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 2),
                  Text(event.detail, style: AppText.bodySm.copyWith(color: CgmaColors.onSurfaceVariant)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
