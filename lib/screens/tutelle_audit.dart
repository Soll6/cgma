import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

class _AuditEntry {
  const _AuditEntry({
    required this.timestamp,
    required this.category,
    required this.actor,
    required this.antenna,
    required this.event,
    required this.hash,
  });

  final String timestamp;
  final String category;
  final String actor;
  final String antenna;
  final String event;
  final String hash;
}

const _auditFilters = <String>['Tous (6)', 'Finances & Caisse', 'Habilitations §4.4', 'Achats > 500k'];

const _auditEntries = <_AuditEntry>[
  _AuditEntry(
    timestamp: '17/12/2026 11:42:08',
    category: 'Achats > 500k',
    actor: 'Dr. J.-B. Ndong',
    antenna: 'Siège DG',
    event: 'Visa DG accordé — DA-2026-089 (Kit hydraulique · 1 480 000 FCFA)',
    hash: 'e8a1...49f0',
  ),
  _AuditEntry(
    timestamp: '17/12/2026 10:15:33',
    category: 'Habilitations §4.4',
    actor: 'M. Obiang',
    antenna: 'Antenne Estuaire',
    event: 'Attribution rôle Magasinier à P. Nkoghe (contrôle incompatibilité §4.4 OK)',
    hash: '3c9b...72d4',
  ),
  _AuditEntry(
    timestamp: '17/12/2026 09:04:19',
    category: 'Finances & Caisse',
    actor: 'C. Mboumba',
    antenna: 'Antenne Oyem',
    event: 'Clôture bordereau caisse journalier · 1 840 000 FCFA (Subvention Social 50 %)',
    hash: 'a40f...91c3',
  ),
  _AuditEntry(
    timestamp: '16/12/2026 17:51:02',
    category: 'Habilitations §4.4',
    actor: 'R. Ondo',
    antenna: 'Antenne Franceville',
    event: 'Suspension habilitation Formateur — E. Bongo (expiration certificat sécurité)',
    hash: '7d12...33a8',
  ),
  _AuditEntry(
    timestamp: '16/12/2026 15:22:47',
    category: 'Finances & Caisse',
    actor: 'S. Koumba',
    antenna: 'Antenne Mouila',
    event: 'Libération caution contrat #CTR-4418 après checklist retour validée',
    hash: '5b8e...04b1',
  ),
  _AuditEntry(
    timestamp: '16/12/2026 11:09:14',
    category: 'Achats > 500k',
    actor: 'Dr. J.-B. Ndong',
    antenna: 'Siège DG',
    event: 'Demande de pièces complémentaires — DA-2026-084 (Pneumatiques · 920 000 FCFA)',
    hash: 'c19d...66e7',
  ),
];

class TutelleAuditScreen extends StatefulWidget {
  const TutelleAuditScreen({super.key});

  @override
  State<TutelleAuditScreen> createState() => _TutelleAuditScreenState();
}

class _TutelleAuditScreenState extends State<TutelleAuditScreen> {
  int _filter = 0;
  String _query = '';
  _AuditEntry? _selected;
  bool _chainVerified = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_AuditEntry> get _visibleEntries {
    final query = _query.trim().toLowerCase();
    return [
      for (final entry in _auditEntries)
        if ((_filter == 0 || entry.category == _auditFilters[_filter]) &&
            (query.isEmpty ||
                entry.timestamp.toLowerCase().contains(query) ||
                entry.category.toLowerCase().contains(query) ||
                entry.actor.toLowerCase().contains(query) ||
                entry.antenna.toLowerCase().contains(query) ||
                entry.event.toLowerCase().contains(query) ||
                entry.hash.toLowerCase().contains(query)))
          entry,
    ];
  }

  void _selectEntry(_AuditEntry entry) {
    setState(() => _selected = _selected == entry ? null : entry);
  }

  void _verifyChain() {
    setState(() => _chainVerified = true);
    showCgmaMessage(context, 'Chaîne SHA-256 vérifiée : 6 blocs intègres.');
  }

  void _exportJournal() {
    showCgmaMessage(context, 'Journal d\'audit T4 exporté (CSV) · 6 opérations · empreintes SHA-256 incluses.');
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
      activeLabel: "Journal d'audit",
      accountName: 'Insp. A. Mba',
      accountRole: 'Cour des Comptes · Tutelle',
      onAccountTap: () => Navigator.of(context).pushReplacementNamed(Routes.profileTutelle),
      footerLeft: 'CGMA — Centre Gabonais de Machinisme Agricole · Portail Tutelle & Auditeurs (Lecture Seule)',
      footerRight: 'Ministère de l\'Agriculture · Cour des Comptes · Libreville, Gabon',
      banner: PageBanner(
        leading: const BannerEyebrow(
          'Registre en écriture seule · Chaînage SHA-256',
          icon: Icons.lock_outline,
          tone: CgmaBadgeTone.success,
        ),
        title: 'Journal d\'audit immuable',
        subtitle:
            'Registre horodaté en écriture seule avec chaînage cryptographique SHA-256 des opérations critiques.',
        trailing: Text(
          '6 opérations · T4 2026',
          style: AppText.monoMd.copyWith(color: CgmaColors.onSurfaceVariant),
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
        columns: 4,
        tabletColumns: 2,
        mobileColumns: 1,
        spacing: 16,
        runSpacing: 16,
        children: [
          KpiCard(
            label: 'Entrées du registre',
            footnote: 'Périmètre T4 2026',
            value: '6',
            badge: 'T4',
            badgeTone: CgmaBadgeTone.neutral,
            icon: Icons.receipt_long_outlined,
            compactValue: true,
          ),
          KpiCard(
            label: 'Blocs intègres',
            footnote: 'Chaîne SHA-256 vérifiée',
            value: '100 %',
            badge: 'Intègre',
            badgeTone: CgmaBadgeTone.success,
            icon: Icons.verified_outlined,
            valueColor: CgmaColors.success,
            compactValue: true,
          ),
          KpiCard(
            label: 'Dernière opération',
            footnote: 'Empreinte e8a1...49f0',
            value: '17/12/2026 11:42',
            icon: Icons.schedule_outlined,
            compactValue: true,
          ),
          KpiCard(
            label: 'Algorithme de chaînage',
            footnote: 'Empreinte par opération',
            value: 'SHA-256',
            badge: 'Lecture seule',
            badgeTone: CgmaBadgeTone.neutral,
            icon: Icons.link,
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
          _buildIntegrityCard(),
          const SizedBox(height: 32),
          SectionHeader(
            title: 'Registre des opérations T4',
            subtitle:
                'Opérations critiques horodatées et chaînées ; sélectionnez une ligne pour afficher le détail du bloc.',
            trailing: CgmaButton(
              label: 'Exporter le journal (CSV)',
              icon: Icons.download_outlined,
              variant: CgmaButtonVariant.secondary,
              compact: true,
              onPressed: _exportJournal,
            ),
          ),
          const SizedBox(height: 16),
          _buildFilters(),
          const SizedBox(height: 16),
          _buildTable(),
          const SizedBox(height: 16),
          if (_selected == null)
            const OutlineBox(
              child: Text('Sélectionnez une opération du registre pour afficher son détail.'),
            )
          else
            _buildDetail(_selected!),
          const SizedBox(height: 16),
          CgmaCallout(
            tone: CgmaBadgeTone.neutral,
            icon: Icons.lock_outline,
            child: Text(
              'Lecture seule : aucune modification, suppression ou réécriture n\'est autorisée sur ce registre.',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIntegrityCard() {
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('Intégrité de la chaîne', style: AppText.titleLg),
            const CgmaBadge('SHA-256', tone: CgmaBadgeTone.outline),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Chaque opération scelle la précédente : toute réécriture invalide l\'empreinte du bloc.',
          style: AppText.bodySm.copyWith(color: CgmaColors.onSurfaceVariant),
        ),
        const SizedBox(height: 14),
        _hashRow('Tête de chaîne', 'e8a1...49f0'),
        const SizedBox(height: 8),
        _hashRow('Bloc précédent', 'c19d...66e7'),
      ],
    );
    final actions = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CgmaButton(
          label: 'Vérifier la chaîne',
          icon: Icons.verified_outlined,
          expand: true,
          onPressed: _verifyChain,
        ),
        const SizedBox(height: 10),
        Text(
          'Dernière vérification : 17/12/2026 12:26 UTC+1',
          style: AppText.labelSm.copyWith(
            color: CgmaColors.onSurfaceVariant,
            fontWeight: FontWeight.w400,
          ),
        ),
        if (_chainVerified) ...[
          const SizedBox(height: 12),
          CgmaCallout(
            tone: CgmaBadgeTone.success,
            icon: Icons.task_alt,
            child: Text('Chaîne SHA-256 intègre (6 blocs vérifiés).'),
          ),
        ],
      ],
    );
    return CgmaCard(
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 720) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [info, const SizedBox(height: 20), actions],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 7, child: info),
              const SizedBox(width: 32),
              Expanded(flex: 4, child: actions),
            ],
          );
        },
      ),
    );
  }

  Widget _hashRow(String label, String hash) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: CgmaColors.surfaceContainer,
              borderRadius: BorderRadius.circular(CgmaRadius.sm),
            ),
            child: Text(
              hash,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.monoMd.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilters() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final searchWidth = constraints.maxWidth < 340 ? constraints.maxWidth : 340.0;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilterPills(
              labels: _auditFilters,
              initialIndex: _filter,
              onChanged: (index) => setState(() => _filter = index),
            ),
            SizedBox(
              width: searchWidth,
              child: CgmaInput(
                controller: _searchController,
                hint: 'Rechercher acteur, événement, empreinte…',
                prefixIcon: Icons.search,
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTable() {
    final entries = _visibleEntries;
    if (entries.isEmpty) {
      return const OutlineBox(child: Text('Aucune opération ne correspond à cette recherche.'));
    }
    return CgmaTable(
      headers: const [
        'Horodatage',
        'Catégorie',
        'Acteur & Antenne',
        'Événement tracé',
        'Empreinte',
        'Intégrité',
      ],
      flex: const [3, 2, 2, 5, 2, 2],
      minWidth: 1220,
      rowBackgrounds: [
        for (final entry in entries) _selected == entry ? CgmaColors.surfaceContainerLow : null,
      ],
      rows: [
        for (final entry in entries)
          [
            _selectable(entry, Text(entry.timestamp, style: AppText.monoMd)),
            _selectable(entry, Text(entry.category, style: AppText.bodyMd)),
            _selectable(entry, cellStack(entry.actor, secondary: entry.antenna)),
            _selectable(entry, Text(entry.event, style: AppText.bodyMd)),
            _selectable(
              entry,
              Text(
                entry.hash,
                style: AppText.monoMd.copyWith(color: CgmaColors.onSurfaceVariant),
              ),
            ),
            _selectable(
              entry,
              const CgmaBadge('Intègre', tone: CgmaBadgeTone.success, icon: Icons.verified_outlined),
            ),
          ],
      ],
    );
  }

  Widget _selectable(_AuditEntry entry, Widget child) {
    return InkWell(
      onTap: () => _selectEntry(entry),
      borderRadius: BorderRadius.circular(CgmaRadius.sm),
      child: child,
    );
  }

  Widget _buildDetail(_AuditEntry entry) {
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
              Text('Détail de l\'opération', style: AppText.titleLg),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  const CgmaBadge('Intègre', tone: CgmaBadgeTone.success, icon: Icons.verified_outlined),
                  CgmaBadge(entry.category, tone: CgmaBadgeTone.outline),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          DetailRow(label: 'Horodatage', value: entry.timestamp, valueStyle: AppText.monoMd),
          DetailRow(label: 'Acteur', value: entry.actor),
          DetailRow(label: 'Antenne', value: entry.antenna),
          DetailRow(label: 'Catégorie', value: entry.category),
          DetailRow(label: 'Événement tracé', value: entry.event),
          DetailRow(
            label: 'Empreinte SHA-256',
            value: entry.hash,
            valueStyle: AppText.monoMd.copyWith(
              color: CgmaColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: CgmaButton(
              label: 'Fermer le détail',
              icon: Icons.close,
              variant: CgmaButtonVariant.text,
              compact: true,
              onPressed: () => setState(() => _selected = null),
            ),
          ),
        ],
      ),
    );
  }
}
