import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

/// One certified report that can be generated in one click.
class _GenerationTask {
  const _GenerationTask({
    required this.title,
    required this.description,
    required this.icon,
    required this.buttonLabel,
    required this.buttonIcon,
    required this.variant,
    required this.documentName,
    required this.hash,
  });

  final String title;
  final String description;
  final IconData icon;
  final String buttonLabel;
  final IconData buttonIcon;
  final CgmaButtonVariant variant;
  final String documentName;
  final String hash;
}

const _generationTasks = <_GenerationTask>[
  _GenerationTask(
    title: 'Rapport trimestriel T4 2026',
    description: 'Consolidation nationale : parc, heures facturables, revenus et recouvrement.',
    icon: Icons.summarize_outlined,
    buttonLabel: 'Générer le rapport T4',
    buttonIcon: Icons.description_outlined,
    variant: CgmaButtonVariant.primary,
    documentName: 'Rapport trimestriel T4 2026',
    hash: '9f4c...81e2',
  ),
  _GenerationTask(
    title: 'Conformité §4.4 — Séparation des tâches',
    description: 'Contrôle des habilitations magasin, formateur et validations achats > 500k.',
    icon: Icons.policy_outlined,
    buttonLabel: 'Générer le rapport §4.4',
    buttonIcon: Icons.fact_check_outlined,
    variant: CgmaButtonVariant.secondary,
    documentName: 'Rapport de conformité §4.4',
    hash: '4b7a...10d9',
  ),
  _GenerationTask(
    title: 'État des subventions publiques',
    description: 'Ventilation des 98,4 M FCFA décaissés sur les 9 provinces et justificatifs.',
    icon: Icons.account_balance_wallet_outlined,
    buttonLabel: 'Générer l\'état subventions',
    buttonIcon: Icons.receipt_long_outlined,
    variant: CgmaButtonVariant.secondary,
    documentName: 'État des subventions publiques',
    hash: '7c2e...55a1',
  ),
];

/// One sealed report of the certified archive table.
class _ArchiveReport {
  const _ArchiveReport({
    required this.period,
    required this.document,
    required this.type,
    required this.sealedOn,
    required this.hash,
    required this.size,
    required this.status,
  });

  final String period;
  final String document;
  final String type;
  final String sealedOn;
  final String hash;
  final String size;
  final String status;

  String get label => '$document · $period';
}

const _archiveReports = <_ArchiveReport>[
  _ArchiveReport(
    period: 'T4 2026',
    document: 'Rapport trimestriel',
    type: 'Consolidation',
    sealedOn: '17/12/2026',
    hash: '9f4c...81e2',
    size: '2,1 Mo',
    status: 'Publié',
  ),
  _ArchiveReport(
    period: 'T4 2026',
    document: 'Conformité §4.4',
    type: 'Conformité',
    sealedOn: '17/12/2026',
    hash: '4b7a...10d9',
    size: '1,4 Mo',
    status: 'Publié',
  ),
  _ArchiveReport(
    period: 'T4 2026',
    document: 'État des subventions',
    type: 'Subventions',
    sealedOn: '16/12/2026',
    hash: '7c2e...55a1',
    size: '1,8 Mo',
    status: 'Publié',
  ),
  _ArchiveReport(
    period: 'T3 2026',
    document: 'Rapport trimestriel',
    type: 'Consolidation',
    sealedOn: '14/09/2026',
    hash: '2d8f...c410',
    size: '2,0 Mo',
    status: 'Archivé',
  ),
  _ArchiveReport(
    period: 'T2 2026',
    document: 'Rapport trimestriel',
    type: 'Consolidation',
    sealedOn: '12/06/2026',
    hash: '6a3b...e8d2',
    size: '1,9 Mo',
    status: 'Archivé',
  ),
];

class TutelleRapportsScreen extends StatefulWidget {
  const TutelleRapportsScreen({super.key});

  @override
  State<TutelleRapportsScreen> createState() => _TutelleRapportsScreenState();
}

class _TutelleRapportsScreenState extends State<TutelleRapportsScreen> {
  static const _periods = ['T4 2026', 'T3 2026'];

  String _period = 'T4 2026';
  bool _mainGenerated = false;
  bool _chainVerified = false;
  final List<bool> _taskGenerated = [false, false, false];

  String get _mainReference => _period == 'T4 2026' ? 'RAP-TUT-2026-T4-003' : 'RAP-TUT-2026-T3-002';
  String get _mainHash => _period == 'T4 2026' ? '9f4c...81e2' : '2d8f...c410';

  void _generateMainReport() {
    setState(() => _mainGenerated = true);
    showCgmaMessage(context, 'Rapport $_period généré · Réf. $_mainReference · SHA-256 $_mainHash');
  }

  void _generateTask(int index) {
    final task = _generationTasks[index];
    setState(() => _taskGenerated[index] = true);
    showCgmaMessage(context, '${task.documentName} scellé · SHA-256 ${task.hash}');
  }

  void _download(String document) {
    showCgmaMessage(context, 'Téléchargement de « $document » préparé (démonstration).');
  }

  void _preview(String document) {
    showCgmaMessage(context, 'Aperçu de « $document » ouvert en lecture seule (démonstration).');
  }

  void _verifyChain() {
    setState(() => _chainVerified = true);
    showCgmaMessage(context, 'Chaîne SHA-256 vérifiée : 5 rapports scellés, aucune anomalie.');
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
        PortalNavItem(label: 'Journal d\'audit', route: Routes.tutelleAudit, icon: Icons.verified_user_outlined),
      ],
      activeLabel: 'Rapports trimestriels',
      accountName: 'Insp. A. Mba',
      accountRole: 'Cour des Comptes · Tutelle',
      onAccountTap: () => Navigator.of(context).pushReplacementNamed(Routes.profileTutelle),
      footerLeft: 'CGMA — Centre Gabonais de Machinisme Agricole · Portail Tutelle & Auditeurs (Lecture Seule)',
      footerRight: 'Ministère de l\'Agriculture · Cour des Comptes · Libreville, Gabon',
      banner: PageBanner(
        leading: const BannerEyebrow(
          'Rapports trimestriels certifiés · Lecture seule',
          icon: Icons.summarize_outlined,
          tone: CgmaBadgeTone.success,
        ),
        title: 'Rapports trimestriels & conformité',
        subtitle:
            'Édition instantanée de dossiers horodatés et scellés par empreinte SHA-256 : consolidation nationale, conformité §4.4 et exécution des subventions.',
        trailing: const Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            CgmaBadge('Périmètre : T4 2026 (Oct–Déc)', tone: CgmaBadgeTone.neutral),
            CgmaBadge('Lecture seule', tone: CgmaBadgeTone.success, icon: Icons.visibility_outlined),
          ],
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildActionBar(),
          _buildKpis(),
          _buildGenerationSection(),
          _buildArchiveSection(),
          _buildSealingSection(),
        ],
      ),
    );
  }

  Widget _buildActionBar() {
    return ContentSection(
      vertical: 28,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 200,
                child: CgmaDropdown(
                  value: _period,
                  options: _periods,
                  icon: Icons.calendar_month_outlined,
                  onChanged: (value) => setState(() {
                    _period = value;
                    _mainGenerated = false;
                  }),
                ),
              ),
              CgmaButton(
                label: 'Générer le rapport ${_period.split(' ').first}',
                icon: Icons.description_outlined,
                onPressed: _generateMainReport,
              ),
            ],
          ),
          if (_mainGenerated) ...[
            const SizedBox(height: 16),
            CgmaCallout(
              tone: CgmaBadgeTone.success,
              icon: Icons.task_alt,
              title: 'Rapport $_period généré · Réf. $_mainReference',
              child: Text(
                'Empreinte SHA-256 : $_mainHash · Dossier scellé et disponible dans l\'archive certifiée.',
                style: AppText.monoMd.copyWith(
                  color: CgmaColors.onSuccessContainer,
                  fontSize: 12,
                ),
              ),
            ),
          ],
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
            label: 'Rapports disponibles',
            footnote: 'Archive certifiée T2–T4 2026',
            value: '5',
            icon: Icons.description_outlined,
            compactValue: true,
          ),
          KpiCard(
            label: 'Scellé ce mois',
            footnote: 'Décembre 2026',
            value: '1',
            badge: 'Publié',
            badgeTone: CgmaBadgeTone.success,
            icon: Icons.verified_outlined,
            compactValue: true,
          ),
          KpiCard(
            label: 'Chaîne d\'intégrité',
            footnote: 'Tête : 9f4c...81e2',
            value: 'SHA-256',
            badge: 'Vérifiée',
            badgeTone: CgmaBadgeTone.success,
            icon: Icons.fingerprint,
            compactValue: true,
          ),
          KpiCard(
            label: 'Exercice courant',
            footnote: 'Octobre – Décembre',
            value: 'T4 2026',
            badge: 'En cours',
            badgeTone: CgmaBadgeTone.neutral,
            icon: Icons.calendar_month_outlined,
            compactValue: true,
          ),
        ],
      ),
    );
  }

  Widget _buildGenerationSection() {
    return ContentSection(
      vertical: 40,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(
            title: 'Édition de rapports certifiés',
            subtitle: 'Génération à la demande de dossiers horodatés et scellés par empreinte SHA-256.',
            trailing: CgmaBadge('3 documents · 1 clic', tone: CgmaBadgeTone.neutral),
          ),
          const SizedBox(height: 20),
          ResponsiveGrid(
            columns: 3,
            tabletColumns: 2,
            mobileColumns: 1,
            spacing: 16,
            runSpacing: 16,
            children: [
              for (var i = 0; i < _generationTasks.length; i++) _taskCard(i),
            ],
          ),
        ],
      ),
    );
  }

  Widget _taskCard(int index) {
    final task = _generationTasks[index];
    final generated = _taskGenerated[index];
    return CgmaCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconTile(task.icon, size: 38),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(task.title, style: AppText.titleMd),
                    const SizedBox(height: 4),
                    Text(
                      task.description,
                      style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (generated) ...[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const CgmaBadge('Scellé', tone: CgmaBadgeTone.success, icon: Icons.verified_outlined),
                MetaPill(icon: Icons.fingerprint, label: 'SHA-256 · ${task.hash}'),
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
                  onPressed: () => _download(task.documentName),
                ),
                CgmaButton(
                  label: 'Aperçu',
                  icon: Icons.visibility_outlined,
                  compact: true,
                  variant: CgmaButtonVariant.secondary,
                  onPressed: () => _preview(task.documentName),
                ),
              ],
            ),
          ] else
            CgmaButton(
              label: task.buttonLabel,
              icon: task.buttonIcon,
              variant: task.variant,
              expand: true,
              onPressed: () => _generateTask(index),
            ),
        ],
      ),
    );
  }

  Widget _buildArchiveSection() {
    return ContentSection(
      background: CgmaColors.surfaceContainerLow,
      topBorder: true,
      vertical: 40,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(
            title: 'Archive des rapports certifiés',
            subtitle: 'Documents scellés et horodatés · consultation en lecture seule.',
            trailing: CgmaBadge('5 documents · T2–T4 2026', tone: CgmaBadgeTone.neutral),
          ),
          const SizedBox(height: 16),
          CgmaTable(
            headers: const [
              'Période',
              'Document',
              'Type',
              'Scellé le',
              'Empreinte SHA-256',
              'Taille',
              'Statut',
              'Actions',
            ],
            flex: const [1, 3, 2, 2, 2, 1, 2, 3],
            minWidth: 1180,
            rows: [
              for (final report in _archiveReports)
                [
                  Text(report.period, style: AppText.monoMd),
                  Text(report.document, style: AppText.labelLg),
                  CgmaBadge(
                    report.type,
                    tone: switch (report.type) {
                      'Conformité' => CgmaBadgeTone.plum,
                      'Subventions' => CgmaBadgeTone.teal,
                      _ => CgmaBadgeTone.info,
                    },
                  ),
                  Text(report.sealedOn, style: AppText.monoMd),
                  Text(
                    report.hash,
                    style: AppText.monoMd.copyWith(color: CgmaColors.onSurfaceVariant),
                  ),
                  Text(report.size, style: AppText.monoMd),
                  statusBadge(
                    report.status,
                    tone: report.status == 'Publié' ? CgmaBadgeTone.success : CgmaBadgeTone.neutral,
                  ),
                  _archiveActions(report),
                ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _archiveActions(_ArchiveReport report) {
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        CgmaButton(
          label: 'Télécharger',
          variant: CgmaButtonVariant.text,
          compact: true,
          onPressed: () => _download(report.label),
        ),
        CgmaButton(
          label: 'Aperçu',
          variant: CgmaButtonVariant.text,
          compact: true,
          onPressed: () => _preview(report.label),
        ),
      ],
    );
  }

  Widget _buildSealingSection() {
    return ContentSection(
      vertical: 40,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 960) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [_sealingCard(), const SizedBox(height: 24), _diffusionCard()],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _sealingCard()),
                  const SizedBox(width: 24),
                  Expanded(child: _diffusionCard()),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          const CgmaCallout(
            tone: CgmaBadgeTone.neutral,
            icon: Icons.lock_outline,
            title: 'Rapports scellés & immuables',
            child: Text(
              'Une fois scellé, un rapport ne peut plus être modifié ni re-scellé. Le portail Tutelle & Auditeurs dispose d\'un accès en lecture seule : consultation, vérification d\'empreinte et téléchargement uniquement.',
            ),
          ),
        ],
      ),
    );
  }

  Widget _sealingCard() {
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
              Text('Scellement des rapports', style: AppText.titleLg),
              const CgmaBadge('Chaîne intègre', tone: CgmaBadgeTone.success, icon: Icons.verified_outlined),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Chaînage cryptographique des documents émis par la Tutelle.',
            style: AppText.bodySm.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
          const Divider(height: 24),
          const DetailRow(
            label: 'Tête de chaîne SHA-256',
            value: '9f4c...81e2',
            valueStyle: AppText.monoMd,
          ),
          const DetailRow(label: 'Dernière vérification', value: '17/12/2026 12:26 UTC+1'),
          const DetailRow(label: 'Rapports scellés', value: '5'),
          const SizedBox(height: 12),
          CgmaButton(
            label: 'Vérifier les empreintes',
            icon: Icons.fingerprint,
            variant: CgmaButtonVariant.secondary,
            expand: true,
            onPressed: _verifyChain,
          ),
          if (_chainVerified) ...[
            const SizedBox(height: 12),
            const CgmaCallout(
              tone: CgmaBadgeTone.success,
              icon: Icons.verified_outlined,
              child: Text('Chaîne SHA-256 intègre : 5 rapports scellés vérifiés, aucune anomalie détectée.'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _diffusionCard() {
    return CgmaCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Diffusion', style: AppText.titleLg),
          const SizedBox(height: 4),
          Text(
            'Destinataires institutionnels des rapports scellés.',
            style: AppText.bodySm.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
          const Divider(height: 24),
          _diffusionRow(Icons.account_balance_outlined, 'Ministère de l\'Agriculture', 'Certifié', CgmaBadgeTone.success),
          _diffusionRow(Icons.verified_user_outlined, 'Cour des Comptes', 'Lecture seule', CgmaBadgeTone.neutral),
          _diffusionRow(Icons.handshake_outlined, 'Tutelle technique', 'Copie', CgmaBadgeTone.info),
          const SizedBox(height: 12),
          CgmaButton(
            label: 'Demander une copie signée',
            icon: Icons.request_quote_outlined,
            variant: CgmaButtonVariant.secondary,
            expand: true,
            onPressed: () => showCgmaMessage(
              context,
              'Demande de copie signée transmise au secrétariat de la Tutelle (démonstration).',
            ),
          ),
        ],
      ),
    );
  }

  Widget _diffusionRow(IconData icon, String label, String badge, CgmaBadgeTone tone) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: CgmaColors.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: AppText.bodyMd)),
          const SizedBox(width: 8),
          CgmaBadge(badge, tone: tone),
        ],
      ),
    );
  }
}
