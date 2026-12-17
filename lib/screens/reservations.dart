import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

class _Reservation {
  const _Reservation({
    required this.reference,
    required this.equipment,
    required this.note,
    required this.dates,
    required this.place,
    required this.amountLine,
    required this.amountNote,
    required this.status,
    required this.statusTone,
    required this.filterIndex,
    this.checklistText,
  });

  final String reference;
  final String equipment;
  final String note;
  final String dates;
  final String place;
  final String amountLine;
  final String amountNote;
  final String status;
  final CgmaBadgeTone statusTone;
  final int filterIndex;
  final String? checklistText;

  String get searchIndex => '$reference $equipment $note $place $dates $status'.toLowerCase();
}

const _reservations = <_Reservation>[
  _Reservation(
    reference: 'RES-2026-0148',
    equipment: 'Charrue à disques 3 socs',
    note: 'Sans agent · Certificat vérifié',
    dates: '26–28 déc. 2026',
    place: 'Ntoum Nord · 4,5 ha',
    amountLine: 'Brut : 81 000 FCFA',
    amountNote: 'Reste : 54 000 FCFA',
    status: 'Demandée',
    statusTone: CgmaBadgeTone.warning,
    filterIndex: 1,
  ),
  _Reservation(
    reference: 'RES-2026-0142',
    equipment: 'Massey Ferguson 4709 (90 CV)',
    note: 'Avec agent technique terrain',
    dates: '22–24 déc. 2026',
    place: 'Ntoum Nord · 4,5 ha',
    amountLine: 'Brut : 331 500 FCFA',
    amountNote: 'Reste : 255 000 FCFA',
    status: 'Devis émis',
    statusTone: CgmaBadgeTone.info,
    filterIndex: 2,
  ),
  _Reservation(
    reference: 'RES-2026-0136',
    equipment: 'Gyrobroyeur lourd 1,80 m',
    note: 'Agent assigné : P. Mba',
    dates: '19–21 déc. 2026',
    place: 'Kango Est · 6,0 ha',
    amountLine: 'Brut : 252 000 FCFA',
    amountNote: 'Reste : 192 000 FCFA',
    status: 'Confirmée',
    statusTone: CgmaBadgeTone.success,
    filterIndex: 3,
  ),
  _Reservation(
    reference: 'RES-2026-0129',
    equipment: 'Moissonneuse Yanmar YH850',
    note: 'Mission active · Agent terrain sur site',
    dates: '16–18 déc. 2026',
    place: 'Kango Est · 5,0 ha',
    amountLine: 'Brut : 390 000 FCFA',
    amountNote: 'Reste : 290 000 FCFA',
    status: 'En cours',
    statusTone: CgmaBadgeTone.warning,
    filterIndex: 4,
    checklistText: 'RES-2026-0129 — Départ validé (680 h, 100 % carburant, 4 photos GPS)',
  ),
  _Reservation(
    reference: 'RES-2026-0104',
    equipment: 'Semis mécanisé maïs',
    note: 'Payé · Caution restituée',
    dates: '02–03 déc. 2026',
    place: 'Ntoum Sud · 3,2 ha',
    amountLine: 'Brut : 108 800 FCFA',
    amountNote: 'Payé : 80 000 FCFA',
    status: 'Clôturée',
    statusTone: CgmaBadgeTone.neutral,
    filterIndex: 5,
    checklistText: 'RES-2026-0104 — Départ & Retour conformes (0 écart, caution 25 000 FCFA libérée)',
  ),
  _Reservation(
    reference: 'RES-2026-0091',
    equipment: 'Remorque basculante 6 T',
    note: 'Écart checklist retour · Ticket REC-044',
    dates: '18–19 nov. 2026',
    place: 'Ntoum Sud · 12 h',
    amountLine: 'Brut : 264 000 FCFA',
    amountNote: 'Caution retenue : 15 000 FCFA',
    status: 'Litige',
    statusTone: CgmaBadgeTone.danger,
    filterIndex: 6,
    checklistText: 'RES-2026-0091 — Écart signalé au retour : feu arrière endommagé (constat photo horodaté joint)',
  ),
];

const _statusFilters = <String>[
  'Toutes (6)',
  'Demandée (1)',
  'Devis émis (1)',
  'Confirmée (1)',
  'En cours (1)',
  'Clôturée (1)',
  'Litige (1)',
];

class ReservationsScreen extends StatefulWidget {
  const ReservationsScreen({super.key});

  @override
  State<ReservationsScreen> createState() => _ReservationsScreenState();
}

class _ReservationsScreenState extends State<ReservationsScreen> {
  final _searchController = TextEditingController();
  String _search = '';
  int _statusFilter = 0;
  int _pillsEpoch = 0;
  String? _checklistText;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_Reservation> get _filtered {
    final query = _search.trim().toLowerCase();
    final compactQuery = query.replaceAll(' ', '');
    return _reservations.where((r) {
      if (_statusFilter != 0 && r.filterIndex != _statusFilter) return false;
      if (query.isEmpty) return true;
      return r.searchIndex.contains(query) || r.searchIndex.replaceAll(' ', '').contains(compactQuery);
    }).toList();
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _search = '';
      _statusFilter = 0;
      _pillsEpoch++;
    });
  }

  void _openChecklist(_Reservation r) {
    setState(() => _checklistText = r.checklistText);
  }

  void _acceptAndPay(_Reservation r) {
    showCgmaMessage(
      context,
      'Devis ${r.reference} accepté. Règlement de 255 000 FCFA par Airtel Money, Moov Money ou au guichet.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final mobile = isMobileWidth(context);
    final rows = _filtered;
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
      activeLabel: 'Mes réservations',
      accountName: 'Coopérative Ntoum Vivriers',
      accountRole: 'Producteur · CLI-06',
      onAccountTap: () => Navigator.of(context).pushReplacementNamed(Routes.profileProducer),
      actions: [
        CgmaButton(
          label: 'Nouveau devis',
          icon: Icons.add,
          compact: true,
          onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.quoteRequest),
        ),
        CgmaButton(
          label: 'Quitter',
          icon: Icons.logout,
          variant: CgmaButtonVariant.secondary,
          compact: true,
          onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(Routes.accessPortal, (route) => false),
        ),
      ],
      banner: _buildBanner(mobile),
      body: ContentSection(
        vertical: 40,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildToolbar(context, rows.length),
            const SizedBox(height: 20),
            if (rows.isEmpty)
              _buildEmptyState()
            else
              CgmaTable(
                headers: const [
                  'Référence & équipement',
                  'Dates & surface',
                  'Montant & reste à charge',
                  'Statut',
                  'Contrat PDF & Checklists',
                ],
                flex: const [3, 2, 2, 2, 3],
                minWidth: 960,
                rows: [
                  for (final r in rows)
                    [
                      _referenceCell(r),
                      cellStack(r.dates, secondary: r.place),
                      cellStack(r.amountLine, secondary: r.amountNote),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: CgmaBadge(r.status, tone: r.statusTone),
                      ),
                      _actionCell(r),
                    ],
                ],
              ),
            if (_checklistText != null) ...[
              const SizedBox(height: 16),
              _buildChecklistPanel(),
            ],
          ],
        ),
      ),
      footerLeft: 'Centre Gabonais de Machines Agricoles (CGMA) · Réservations & Contrats',
      footerRight: 'Contrats PDF archivés (RES-06) · Checklists horodatées (RES-07) · Hotline +241 01 76 42 10',
    );
  }

  Widget _buildBanner(bool mobile) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: CgmaColors.surfaceContainerLow,
        border: Border(bottom: BorderSide(color: CgmaColors.outlineVariant)),
      ),
      child: PageWidth(
        vertical: mobile ? 24 : 32,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const BannerEyebrow(
              'Suivi M03 · Contrats PDF (RES-06) & Checklists (RES-07)',
              icon: Icons.assignment_outlined,
              tone: CgmaBadgeTone.success,
            ),
            const SizedBox(height: 12),
            Text(
              'Mes réservations et contrats',
              style: mobile ? AppText.headlineLgMobile : AppText.headlineLg,
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: Text(
                'Consultez l\'avancement de vos demandes en cours et passées, téléchargez vos contrats signés archivés et vérifiez les checklists départ/retour.',
                style: AppText.bodyLg.copyWith(color: CgmaColors.onSurfaceVariant),
              ),
            ),
            const SizedBox(height: 24),
            const ResponsiveGrid(
              columns: 4,
              tabletColumns: 2,
              mobileColumns: 1,
              spacing: 16,
              runSpacing: 16,
              children: [
                KpiCard(
                  label: 'Total campagne 2026',
                  value: '6',
                  icon: Icons.list_alt_outlined,
                  badge: 'réservations',
                  badgeTone: CgmaBadgeTone.neutral,
                ),
                KpiCard(
                  label: 'Missions actives',
                  value: '2',
                  icon: Icons.agriculture_outlined,
                  badge: 'Confirmée / En cours',
                  badgeTone: CgmaBadgeTone.success,
                ),
                KpiCard(
                  label: 'Contrats PDF archivés',
                  value: '4',
                  icon: Icons.picture_as_pdf_outlined,
                  badge: 'Signés & numérotés',
                  badgeTone: CgmaBadgeTone.neutral,
                ),
                KpiCard(
                  label: 'Litiges / écarts',
                  value: '1',
                  icon: Icons.report_problem_outlined,
                  badge: 'SLA ≤ 7 jours',
                  badgeTone: CgmaBadgeTone.danger,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolbar(BuildContext context, int count) {
    final search = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 6),
          child: FieldLabel('Rechercher une réservation'),
        ),
        CgmaInput(
          controller: _searchController,
          hint: 'Rechercher par réf. (RES-2026), machine ou parcelle…',
          prefixIcon: Icons.search,
          onChanged: (v) => setState(() => _search = v),
        ),
      ],
    );
    final countText = Text(
      '$count ${count > 1 ? 'dossiers affichés' : 'dossier affiché'} · Devise FCFA',
      style: AppText.labelLg.copyWith(color: CgmaColors.onSurfaceVariant),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 720) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [search, const SizedBox(height: 10), countText],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: search),
                const SizedBox(width: 16),
                Padding(padding: const EdgeInsets.only(bottom: 12), child: countText),
              ],
            );
          },
        ),
        const SizedBox(height: 14),
        FilterPills(
          key: ValueKey(_pillsEpoch),
          labels: _statusFilters,
          initialIndex: _statusFilter,
          onChanged: (i) => setState(() => _statusFilter = i),
        ),
      ],
    );
  }

  Widget _referenceCell(_Reservation r) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(r.reference, style: AppText.monoMd.copyWith(color: CgmaColors.onSurface)),
        const SizedBox(height: 3),
        Text(r.equipment, style: AppText.labelLg.copyWith(color: CgmaColors.onSurface)),
        const SizedBox(height: 3),
        Text(
          r.note,
          style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w400),
        ),
      ],
    );
  }

  Widget _actionCell(_Reservation r) {
    switch (r.reference) {
      case 'RES-2026-0148':
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.schedule_outlined, size: 16, color: CgmaColors.onSurfaceVariant),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                'Devis sous 48 h',
                style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant),
              ),
            ),
          ],
        );
      case 'RES-2026-0142':
        return Align(
          alignment: Alignment.centerLeft,
          child: CgmaButton(
            label: 'Accepter & payer',
            icon: Icons.payments_outlined,
            compact: true,
            onPressed: () => _acceptAndPay(r),
          ),
        );
      case 'RES-2026-0136':
        return Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _pdfButton(r),
            Text(
              'Départ J-2',
              style: AppText.labelSm.copyWith(color: CgmaColors.warning, fontWeight: FontWeight.w700),
            ),
          ],
        );
      case 'RES-2026-0129':
        return Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            _pdfButton(r),
            _checklistButton(r, 'Checklist départ', Icons.fact_check_outlined, danger: false),
          ],
        );
      case 'RES-2026-0104':
        return Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            _pdfButton(r),
            _checklistButton(r, 'Checklists (2)', Icons.fact_check_outlined, danger: false),
          ],
        );
      default:
        return Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            _pdfButton(r),
            _checklistButton(r, 'Constat retour', Icons.photo_camera_outlined, danger: true),
          ],
        );
    }
  }

  Widget _pdfButton(_Reservation r) {
    return CgmaButton(
      label: 'Contrat PDF',
      icon: Icons.picture_as_pdf_outlined,
      variant: CgmaButtonVariant.secondary,
      compact: true,
      onPressed: () => showCgmaMessage(context, 'Contrat PDF ${r.reference} téléchargé (archivé RES-06).'),
    );
  }

  Widget _checklistButton(_Reservation r, String label, IconData icon, {required bool danger}) {
    return CgmaButton(
      label: label,
      icon: icon,
      variant: danger ? CgmaButtonVariant.danger : CgmaButtonVariant.secondary,
      compact: true,
      onPressed: () => _openChecklist(r),
    );
  }

  Widget _buildChecklistPanel() {
    final content = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.fact_check_outlined, size: 24, color: CgmaColors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Détail de la checklist départ / retour (RES-07)', style: AppText.titleMd),
              const SizedBox(height: 4),
              Text(
                _checklistText ?? '',
                style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
    final close = CgmaButton(
      label: 'Fermer',
      icon: Icons.close,
      variant: CgmaButtonVariant.secondary,
      compact: true,
      onPressed: () => setState(() => _checklistText = null),
    );
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: CgmaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(CgmaRadius.md),
        border: Border.all(color: CgmaColors.primary),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 560) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [content, const SizedBox(height: 12), close],
            );
          }
          return Row(
            children: [
              Expanded(child: content),
              const SizedBox(width: 16),
              close,
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return CgmaCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: Column(
        children: [
          const IconTile(
            Icons.search_off,
            size: 52,
            background: CgmaColors.surfaceContainer,
            color: CgmaColors.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            'Aucune réservation ne correspond aux filtres',
            style: AppText.headlineMd,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Text(
              'Modifiez votre recherche ou réinitialisez les filtres de statut pour afficher les 6 dossiers de la campagne.',
              style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 20),
          CgmaButton(label: 'Réinitialiser les filtres', onPressed: _resetFilters),
        ],
      ),
    );
  }
}
