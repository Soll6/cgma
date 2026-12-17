import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

class _SubventionLine {
  const _SubventionLine(this.province, this.eligibles, this.dotation, this.decaisse, this.taux, {this.review = false});

  final String province;
  final int eligibles;
  final String dotation;
  final String decaisse;
  final String taux;
  final bool review;

  String get status => review ? 'Revue pièces' : 'Conforme';
}

const _subventionLines = <_SubventionLine>[
  _SubventionLine('Estuaire — Ntoum', 142, '32 000 000 FCFA', '27 520 000 FCFA', '86,0 %'),
  _SubventionLine('Woleu-Ntem — Oyem', 118, '24 500 000 FCFA', '20 090 000 FCFA', '82,0 %'),
  _SubventionLine('Haut-Ogooué — Franceville', 96, '22 000 000 FCFA', '15 840 000 FCFA', '72,0 %', review: true),
  _SubventionLine('Ngounié — Mouila', 89, '18 500 000 FCFA', '14 430 000 FCFA', '78,0 %'),
  _SubventionLine('Moyen-Ogooué — Lambaréné', 74, '14 000 000 FCFA', '10 920 000 FCFA', '78,0 %'),
];

class _ReportTask {
  const _ReportTask({
    required this.title,
    required this.description,
    required this.cardIcon,
    required this.buttonLabel,
    required this.buttonIcon,
    required this.variant,
    required this.reportName,
    required this.hash,
  });

  final String title;
  final String description;
  final IconData cardIcon;
  final String buttonLabel;
  final IconData buttonIcon;
  final CgmaButtonVariant variant;
  final String reportName;
  final String hash;
}

const _reportTasks = <_ReportTask>[
  _ReportTask(
    title: 'Rapport trimestriel T4 2026',
    description: 'Consolidation nationale : parc, heures facturables, revenus et recouvrement.',
    cardIcon: Icons.summarize_outlined,
    buttonLabel: 'Générer le rapport T4',
    buttonIcon: Icons.description_outlined,
    variant: CgmaButtonVariant.primary,
    reportName: 'Rapport trimestriel T4 2026',
    hash: '9f4c...81e2',
  ),
  _ReportTask(
    title: 'Conformité §4.4 — Séparation des tâches',
    description: 'Contrôle des habilitations magasin, formateur et validations achats > 500k.',
    cardIcon: Icons.policy_outlined,
    buttonLabel: 'Générer le rapport §4.4',
    buttonIcon: Icons.fact_check_outlined,
    variant: CgmaButtonVariant.secondary,
    reportName: 'Conformité §4.4 - Séparation des tâches',
    hash: '4b7a...10d9',
  ),
  _ReportTask(
    title: 'État des subventions publiques',
    description: 'Ventilation des 98,4 M FCFA décaissés sur les 9 provinces et justificatifs.',
    cardIcon: Icons.account_balance_wallet_outlined,
    buttonLabel: 'Générer l\'état subventions',
    buttonIcon: Icons.receipt_long_outlined,
    variant: CgmaButtonVariant.secondary,
    reportName: 'État d\'exécution des subventions T4',
    hash: '7c2e...55a1',
  ),
];

class _AuditEntry {
  const _AuditEntry(this.timestamp, this.category, this.actor, this.event, this.hash);

  final String timestamp;
  final String category;
  final String actor;
  final String event;
  final String hash;
}

const _auditFilters = <String>['Tous (6)', 'Finances & Caisse', 'Habilitations §4.4', 'Achats > 500k'];

const _auditEntries = <_AuditEntry>[
  _AuditEntry(
    '17/12/2026 11:42:08',
    'Achats > 500k',
    'Dr. J.-B. Ndong · Siège DG',
    'Visa DG accordé — DA-2026-089 (Kit hydraulique · 1 480 000 FCFA)',
    'e8a1...49f0',
  ),
  _AuditEntry(
    '17/12/2026 10:15:33',
    'Habilitations §4.4',
    'M. Obiang · Antenne Estuaire',
    'Attribution rôle Magasinier à P. Nkoghe (contrôle incompatibilité §4.4 OK)',
    '3c9b...72d4',
  ),
  _AuditEntry(
    '17/12/2026 09:04:19',
    'Finances & Caisse',
    'C. Mboumba · Antenne Oyem',
    'Clôture bordereau caisse journalier · 1 840 000 FCFA (Subvention Social 50 %)',
    'a40f...91c3',
  ),
  _AuditEntry(
    '16/12/2026 17:51:02',
    'Habilitations §4.4',
    'R. Ondo · Antenne Franceville',
    'Suspension habilitation Formateur — E. Bongo (expiration certificat sécurité)',
    '7d12...33a8',
  ),
  _AuditEntry(
    '16/12/2026 15:22:47',
    'Finances & Caisse',
    'S. Koumba · Antenne Mouila',
    'Libération caution contrat #CTR-4418 après checklist retour validée',
    '5b8e...04b1',
  ),
  _AuditEntry(
    '16/12/2026 11:09:14',
    'Achats > 500k',
    'Dr. J.-B. Ndong · Siège DG',
    'Demande de pièces complémentaires — DA-2026-084 (Pneumatiques · 920 000 FCFA)',
    'c19d...66e7',
  ),
];

class TutelleHomeScreen extends StatefulWidget {
  const TutelleHomeScreen({super.key});

  @override
  State<TutelleHomeScreen> createState() => _TutelleHomeScreenState();
}

class _TutelleHomeScreenState extends State<TutelleHomeScreen> {
  int _auditFilter = 0;
  _ReportTask? _generatedReport;

  void _generateReport(_ReportTask task) {
    setState(() => _generatedReport = task);
    showCgmaMessage(context, '${task.reportName} scellé et prêt pour consultation.');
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
      navItems: [
        PortalNavItem(label: 'Synthèse nationale', route: Routes.tutelleHome, icon: Icons.fact_check_outlined),
        PortalNavItem(label: 'Subventions', route: Routes.tutelleSubventions, icon: Icons.account_balance_wallet_outlined),
        PortalNavItem(label: 'Rapports trimestriels', route: Routes.tutelleRapports, icon: Icons.summarize_outlined),
        PortalNavItem(label: 'Journal d\'audit', route: Routes.tutelleAudit, icon: Icons.verified_user_outlined),
      ],
      activeLabel: 'Synthèse nationale',
      accountName: 'Insp. A. Mba',
      accountRole: 'Cour des Comptes · Tutelle',
      onAccountTap: () => Navigator.of(context).pushReplacementNamed(Routes.profileTutelle),
      footerLeft: 'CGMA — Centre Gabonais de Machinisme Agricole · Portail Tutelle & Auditeurs (Lecture Seule)',
      footerRight: 'Ministère de l\'Agriculture · Cour des Comptes · Libreville, Gabon',
      banner: PageBanner(
        leading: const BannerEyebrow(
          'Interface d\'audit en lecture seule · Aucune modification autorisée',
          icon: Icons.lock_outline,
          tone: CgmaBadgeTone.success,
        ),
        title: 'Contrôle national & Audit réglementaire',
        subtitle:
            'Supervision indépendante des 9 antennes provinciales : indicateurs nationaux consolidés, exécution des subventions publiques, journal d\'audit immuable et édition de rapports certifiés.',
        trailing: const Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            CgmaBadge('Périmètre : T4 2026 (Oct–Déc)', tone: CgmaBadgeTone.neutral),
            CgmaBadge('Ministère de l\'Agriculture · Cour des Comptes', tone: CgmaBadgeTone.outline),
          ],
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildKpis(),
          ContentSection(vertical: 48, child: _buildSubventionsAndReports()),
          _buildAuditLog(),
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
            compactValue: true,
          ),
          KpiCard(
            label: 'Heures facturables',
            footnote: 'Obj. 15 500 h',
            value: '14 820 h',
            badge: '95,6 %',
            badgeTone: CgmaBadgeTone.neutral,
            compactValue: true,
          ),
          KpiCard(
            label: 'Revenus encaissés',
            footnote: 'Exercice T4',
            value: '142,8 M FCFA',
            badge: '+11,4 %',
            badgeTone: CgmaBadgeTone.success,
            compactValue: true,
          ),
          KpiCard(
            label: 'Taux de recouvrement',
            footnote: 'Seuil : 92,0 %',
            value: '94,7 %',
            badge: 'Conforme',
            badgeTone: CgmaBadgeTone.success,
            compactValue: true,
          ),
          KpiCard(
            label: 'Subventions T4',
            footnote: 'Sur 125,0 M FCFA',
            value: '98,4 M FCFA',
            badge: '78,7 %',
            badgeTone: CgmaBadgeTone.success,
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

  Widget _buildSubventionsAndReports() {
    final subventions = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionHeading(
          title: 'Suivi des subventions publiques par province',
          subtitle:
              'Exécution budgétaire des paliers subventionnés (Social 50 % et Intermédiaire 25 %) et conformité §4.4.',
          trailing: const CgmaBadge('5 antennes prioritaires · T4 2026', tone: CgmaBadgeTone.neutral),
        ),
        const SizedBox(height: 16),
        CgmaTable(
          headers: const ['Province / Antenne', 'Dotation T4', 'Décaissé', 'Taux', 'Conformité §4.4'],
          flex: const [3, 2, 2, 1, 2],
          minWidth: 800,
          rows: [
            for (final line in _subventionLines)
              [
                cellStack(line.province, secondary: '${line.eligibles} producteurs éligibles'),
                Text(line.dotation, style: AppText.monoMd),
                Text(
                  line.decaisse,
                  style: AppText.monoMd.copyWith(color: CgmaColors.primary, fontWeight: FontWeight.w600),
                ),
                Text(line.taux, style: AppText.monoMd),
                CgmaBadge(
                  line.status,
                  tone: line.review ? CgmaBadgeTone.info : CgmaBadgeTone.success,
                  icon: line.review ? Icons.info_outline : Icons.check_circle_outline,
                ),
              ],
          ],
        ),
      ],
    );
    final reports = _buildReportsPanel();
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 960) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [subventions, const SizedBox(height: 36), reports],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 8, child: subventions),
            const SizedBox(width: 32),
            Expanded(flex: 4, child: reports),
          ],
        );
      },
    );
  }

  Widget _buildReportsPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Rapports certifiés (1 clic)', style: AppText.headlineMd),
        const SizedBox(height: 4),
        Text(
          'Édition instantanée de dossiers horodatés et scellés par empreinte SHA-256.',
          style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        if (_generatedReport != null) ...[
          CgmaCallout(
            tone: CgmaBadgeTone.success,
            icon: Icons.task_alt,
            title: '${_generatedReport!.reportName} - Prêt pour consultation',
            child: Text(
              'Scellé le 17/12/2026 à 12:26 UTC+1 · SHA-256: ${_generatedReport!.hash}',
              style: AppText.monoMd.copyWith(
                color: CgmaColors.onSuccessContainer,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        for (var i = 0; i < _reportTasks.length; i++) ...[
          if (i > 0) const SizedBox(height: 16),
          _reportCard(_reportTasks[i]),
        ],
      ],
    );
  }

  Widget _reportCard(_ReportTask task) {
    return CgmaCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
              const SizedBox(width: 10),
              Icon(task.cardIcon, size: 24, color: CgmaColors.primary),
            ],
          ),
          const SizedBox(height: 14),
          CgmaButton(
            label: task.buttonLabel,
            icon: task.buttonIcon,
            variant: task.variant,
            expand: true,
            onPressed: () => _generateReport(task),
          ),
        ],
      ),
    );
  }

  Widget _buildAuditLog() {
    final entries = _auditFilter == 0
        ? _auditEntries
        : _auditEntries.where((e) => e.category == _auditFilters[_auditFilter]).toList();
    final intro = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Journal d\'audit immuable', style: AppText.headlineMd),
        const SizedBox(height: 4),
        Text(
          'Registre horodaté en écriture seule avec chaînage cryptographique SHA-256 des opérations critiques.',
          style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
        ),
      ],
    );
    final filters = FilterPills(
      labels: _auditFilters,
      initialIndex: _auditFilter,
      onChanged: (index) => setState(() => _auditFilter = index),
    );
    return ContentSection(
      background: CgmaColors.surfaceContainerLow,
      topBorder: true,
      vertical: 48,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 900) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [intro, const SizedBox(height: 14), filters],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: intro),
                  const SizedBox(width: 24),
                  filters,
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          if (entries.isEmpty)
            const OutlineBox(child: Text('Aucune entrée ne correspond à ce filtre.'))
          else
            CgmaTable(
              headers: const [
                'Horodatage (UTC+1)',
                'Catégorie',
                'Acteur & Antenne',
                'Événement tracé',
                'Empreinte SHA-256',
                'Intégrité',
              ],
              flex: const [3, 2, 2, 5, 2, 2],
              minWidth: 1220,
              rows: [
                for (final entry in entries)
                  [
                    Text(entry.timestamp, style: AppText.monoMd),
                    Text(entry.category, style: AppText.bodyMd),
                    Text(entry.actor, style: AppText.bodyMd),
                    Text(entry.event, style: AppText.bodyMd),
                    Text(
                      entry.hash,
                      style: AppText.monoMd.copyWith(color: CgmaColors.onSurfaceVariant),
                    ),
                    const CgmaBadge('Intègre', tone: CgmaBadgeTone.success, icon: Icons.verified_outlined),
                  ],
              ],
            ),
        ],
      ),
    );
  }
}
