import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

const _agentNavItems = <PortalNavItem>[
  PortalNavItem(label: 'Accueil', route: Routes.agentHome, icon: Icons.home_outlined),
  PortalNavItem(label: 'Demandes & interventions', route: Routes.agentDemandes, icon: Icons.assignment_outlined),
  PortalNavItem(label: 'Planning & affectations', route: Routes.agentPlanning, icon: Icons.calendar_month_outlined),
  PortalNavItem(label: 'Caisse & paiements', route: Routes.agentCaisse, icon: Icons.payments_outlined),
];

const _agentOptions = <String>[
  'Patrick Mba (Agent terrain · Estuaire)',
  'Jean Ondo (Agent terrain · Estuaire)',
  'Marc Koumba (Équipe itinérante)',
];

enum _TicketKind { ot, rec }

class _Ticket {
  const _Ticket({
    required this.kind,
    required this.ref,
    required this.badge,
    required this.badgeTone,
    required this.remaining,
    required this.title,
    required this.footer,
    required this.actionLabel,
    required this.description,
    required this.sla,
    required this.slaPct,
    required this.agentName,
    this.closed = false,
  });

  final _TicketKind kind;
  final String ref;
  final String badge;
  final CgmaBadgeTone badgeTone;
  final String remaining;
  final String title;
  final String footer;
  final String actionLabel;
  final String description;
  final String sla;
  final int slaPct;
  final String agentName;
  final bool closed;
}

const _tickets = <_Ticket>[
  _Ticket(
    kind: _TicketKind.ot,
    ref: 'OT-2026-089',
    badge: 'Critique · SLA 24h',
    badgeTone: CgmaBadgeTone.danger,
    remaining: 'Reste 04h 20m',
    title: 'Panne hydraulique — MF 4709 (CGMA-EST-014)',
    footer: 'Agent : Non assigné · Parcelle Ntoum Nord',
    actionLabel: 'Inspecter',
    description: 'Fuite sur flexible haute pression relevée en mode offline sur la parcelle Ntoum Nord.',
    sla: '19h 40m / 24h (zone Estuaire)',
    slaPct: 82,
    agentName: 'Non assigné',
  ),
  _Ticket(
    kind: _TicketKind.ot,
    ref: 'OT-2026-087',
    badge: 'En diagnostic · SLA 48h',
    badgeTone: CgmaBadgeTone.warning,
    remaining: 'Reste 33h 45m',
    title: 'Filtre gasoil — John Deere 5075E (CGMA-HOG-005)',
    footer: 'Agent assigné : Patrick Mba',
    actionLabel: 'Inspecter',
    description: 'Perte de puissance moteur signalée. Pièce sortie du magasin antenne (CUMP tracé).',
    sla: '14h 15m / 48h (zone intermédiaire)',
    slaPct: 30,
    agentName: 'Patrick Mba',
  ),
  _Ticket(
    kind: _TicketKind.rec,
    ref: 'REC-2026-044',
    badge: 'Réclamation · Dommage',
    badgeTone: CgmaBadgeTone.warning,
    remaining: 'J+2 / 7j',
    title: 'Litige feu arrière — Remorque 6 T (RES-2026-0091)',
    footer: 'AR SMS envoyé · Constat photo joint',
    actionLabel: 'Inspecter',
    description: 'Écart constaté sur checklist retour. Retenue partielle de caution (15 000 FCFA) avec constat photo.',
    sla: '2 jours / 7 jours (REC-02)',
    slaPct: 28,
    agentName: 'Jean Ondo',
  ),
  _Ticket(
    kind: _TicketKind.rec,
    ref: 'REC-2026-041',
    badge: 'Réclamation · Facturation',
    badgeTone: CgmaBadgeTone.neutral,
    remaining: 'J+4 / 7j',
    title: 'Vérification surface facturée — Ferme Kango',
    footer: 'AR SMS envoyé · En cours d\'analyse',
    actionLabel: 'Inspecter',
    description: 'Demande de vérification GPS entre surface déclarée (3,5 ha) et relevé terrain (3,0 ha).',
    sla: '4 jours / 7 jours (REC-02)',
    slaPct: 57,
    agentName: 'Marc Koumba',
  ),
  _Ticket(
    kind: _TicketKind.ot,
    ref: 'OT-2026-082',
    badge: 'Clôturé',
    badgeTone: CgmaBadgeTone.success,
    remaining: 'SLA respecté (18h)',
    title: 'Réparation démarreur — Yanmar YH850 (CGMA-NGO-008)',
    footer: 'Agent : Jean Ondo · Constat photo archivé',
    actionLabel: 'Voir clôture',
    description: 'Démarreur remplacé, essai validé sur site. Coût imputé au dossier financier de la machine.',
    sla: 'Clôturé en 18h / 24h',
    slaPct: 100,
    agentName: 'Jean Ondo',
    closed: true,
  ),
];

class AgentDemandesScreen extends StatefulWidget {
  const AgentDemandesScreen({super.key});

  @override
  State<AgentDemandesScreen> createState() => _AgentDemandesScreenState();
}

class _AgentDemandesScreenState extends State<AgentDemandesScreen> {
  int _kindFilter = 0;
  String _selectedRef = 'OT-2026-089';
  String _agent = _agentOptions.first;
  String? _assignFeedback;
  bool _showCloseFeedback = false;

  List<_Ticket> get _visibleTickets {
    switch (_kindFilter) {
      case 1:
        return _tickets.where((t) => t.kind == _TicketKind.ot).toList();
      case 2:
        return _tickets.where((t) => t.kind == _TicketKind.rec).toList();
      default:
        return _tickets;
    }
  }

  _Ticket get _selected => _tickets.firstWhere(
        (t) => t.ref == _selectedRef,
        orElse: () => _tickets.first,
      );

  String _agentOptionFor(String agentName) {
    if (agentName.contains('Jean Ondo')) return _agentOptions[1];
    if (agentName.contains('Marc Koumba')) return _agentOptions[2];
    return _agentOptions[0];
  }

  void _select(_Ticket ticket) {
    setState(() {
      _selectedRef = ticket.ref;
      _agent = _agentOptionFor(ticket.agentName);
      _assignFeedback = null;
      _showCloseFeedback = false;
    });
  }

  void _changeFilter(int index) {
    setState(() {
      _kindFilter = index;
      final visible = _visibleTickets;
      if (visible.isNotEmpty && !visible.any((t) => t.ref == _selectedRef)) {
        _selectedRef = visible.first.ref;
        _agent = _agentOptionFor(visible.first.agentName);
      }
      _assignFeedback = null;
      _showCloseFeedback = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ticket = _selected;
    final visible = _visibleTickets;
    return PortalScaffold(
      portalLabel: "Portail Agent d'antenne",
      navItems: _agentNavItems,
      activeLabel: 'Demandes & interventions',
      accountName: 'Patrick Obiang',
      accountRole: 'Agent · Estuaire',
      onAccountTap: () => Navigator.of(context).pushReplacementNamed(Routes.profileAgent),
      banner: PageBanner(
        title: 'Gestion des demandes et interventions',
        subtitle: 'Centralisez les signalements de panne, tickets de réclamation et ordres de travail curatifs, assignez les agents techniques terrain et clôturez avec constat photo.',
        leading: const BannerEyebrow(
          'GMAO (MNT-04) & Réclamations (REC-01) · Chronos SLA 24–72 h',
          icon: Icons.build_circle_outlined,
          tone: CgmaBadgeTone.success,
        ),
        trailing: CgmaButton(
          label: 'Nouveau ticket',
          icon: Icons.add_alert_outlined,
          onPressed: () => showCgmaMessage(
            context,
            'Nouveau ticket GMAO / réclamation initialisé : référence attribuée à la validation.',
          ),
        ),
      ),
      footerLeft: 'Centre Gabonais de Machines Agricoles (CGMA) · GMAO & Réclamations',
      footerRight: 'Chronos SLA 24–72 h (MNT-04) · Réclamations ≤ 7 j (REC-02) · Hotline +241 01 76 42 10',
      body: ContentSection(
        vertical: 32,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ResponsiveGrid(
              columns: 4,
              tabletColumns: 2,
              mobileColumns: 1,
              spacing: 16,
              children: [
                KpiCard(
                  label: 'OT curatifs ouverts',
                  footnote: 'Pannes MNT-04',
                  value: '3',
                  icon: Icons.build_outlined,
                  iconColor: CgmaColors.primary,
                ),
                KpiCard(
                  label: 'SLA critique (< 6 h)',
                  value: '1',
                  badge: 'Escalade active',
                  badgeTone: CgmaBadgeTone.danger,
                  icon: Icons.warning_amber_rounded,
                  iconColor: CgmaColors.error,
                ),
                KpiCard(
                  label: 'Réclamations (REC-01)',
                  footnote: 'SLA ≤ 7 jours',
                  value: '2',
                  icon: Icons.report_problem_outlined,
                  iconColor: CgmaColors.secondary,
                ),
                KpiCard(
                  label: 'Clôturées ce mois',
                  value: '14',
                  badge: '96 % dans SLA',
                  badgeTone: CgmaBadgeTone.success,
                  icon: Icons.task_alt,
                  iconColor: CgmaColors.success,
                ),
              ],
            ),
            const SizedBox(height: 28),
            LayoutBuilder(
              builder: (context, constraints) {
                final list = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilterPills(
                      labels: const ['Tous (5)', 'OT Pannes (3)', 'Réclamations (2)'],
                      onChanged: _changeFilter,
                    ),
                    const SizedBox(height: 12),
                    for (var i = 0; i < visible.length; i++) ...[
                      _ticketCard(context, visible[i], visible[i].ref == ticket.ref),
                      if (i < visible.length - 1) const SizedBox(height: 10),
                    ],
                  ],
                );
                final detail = _detailCard(context, ticket);
                if (constraints.maxWidth >= 960) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 7, child: list),
                      const SizedBox(width: 24),
                      Expanded(flex: 5, child: detail),
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    list,
                    const SizedBox(height: 20),
                    detail,
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _ticketCard(BuildContext context, _Ticket t, bool selected) {
    return CgmaCard(
      padding: const EdgeInsets.all(18),
      onTap: () => _select(t),
      borderColor: selected ? CgmaColors.primary : CgmaColors.outlineVariant,
      color: t.closed ? CgmaColors.surfaceContainerLow : CgmaColors.surfaceContainerLowest,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    t.ref,
                    style: AppText.monoMd.copyWith(color: selected ? CgmaColors.primary : CgmaColors.onSurface),
                  ),
                  CgmaBadge(t.badge, tone: t.badgeTone),
                ],
              ),
              Text(
                t.remaining,
                style: AppText.monoMd.copyWith(fontSize: 12, color: CgmaColors.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(t.title, style: AppText.titleMd.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  t.footer,
                  style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w400),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                selected ? 'Sélectionné' : t.actionLabel,
                style: AppText.labelSm.copyWith(
                  color: selected ? CgmaColors.primary : CgmaColors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _detailCard(BuildContext context, _Ticket t) {
    return CgmaCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.ref, style: AppText.monoMd.copyWith(color: CgmaColors.primary)),
                const SizedBox(height: 4),
                Text(t.title, style: AppText.titleLg),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  t.description,
                  style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
                ),
                const SizedBox(height: 16),
                _slaBox(t),
                const SizedBox(height: 18),
                const FieldLabel('Assigner un agent technique terrain'),
                const SizedBox(height: 6),
                CgmaDropdown(
                  value: _agent,
                  options: _agentOptions,
                  onChanged: (v) => setState(() => _agent = v),
                ),
                const SizedBox(height: 10),
                CgmaButton(
                  label: 'Assigner',
                  variant: CgmaButtonVariant.secondary,
                  icon: Icons.person_add_alt_outlined,
                  expand: true,
                  onPressed: () {
                    final feedback = 'Assigné à $_agent (ordre de mission synchronisé).';
                    setState(() => _assignFeedback = feedback);
                    showCgmaMessage(context, feedback);
                  },
                ),
                if (_assignFeedback != null) ...[
                  const SizedBox(height: 10),
                  _SuccessBox(_assignFeedback!),
                ],
                const SizedBox(height: 18),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text('Constat photo horodaté', style: AppText.labelLg),
                    Text(
                      '17/12/2026 · 09:14',
                      style: AppText.monoMd.copyWith(fontSize: 12, color: CgmaColors.onSurfaceVariant),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                StitchImage(
                  'node_14535377727321164200__img1.jpg',
                  height: 210,
                  width: double.infinity,
                  borderRadius: BorderRadius.circular(CgmaRadius.base),
                ),
                const SizedBox(height: 18),
                CgmaButton(
                  label: "Valider la clôture de l'intervention",
                  icon: Icons.task_alt,
                  expand: true,
                  onPressed: () {
                    setState(() => _showCloseFeedback = true);
                    showCgmaMessage(
                      context,
                      'Intervention clôturée : coûts imputés sur la fiche financière machine (MNT-05).',
                    );
                  },
                ),
                if (_showCloseFeedback) ...[
                  const SizedBox(height: 12),
                  const _SuccessBox(
                    'Intervention clôturée : coûts imputés sur la fiche financière machine (MNT-05) et notification envoyée.',
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _slaBox(_Ticket t) {
    final Color barColor;
    if (t.slaPct >= 80) {
      barColor = CgmaColors.error;
    } else if (t.slaPct >= 50) {
      barColor = CgmaColors.warning;
    } else {
      barColor = CgmaColors.primary;
    }
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: CgmaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(CgmaRadius.base),
        border: Border.all(color: CgmaColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                'Chrono SLA (MNT-04)',
                style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w600),
              ),
              Text(t.sla, style: AppText.monoMd.copyWith(fontSize: 12)),
            ],
          ),
          const SizedBox(height: 10),
          CgmaProgressBar(
            value: t.slaPct / 100,
            height: 8,
            color: barColor,
            background: CgmaColors.surfaceContainer,
          ),
        ],
      ),
    );
  }
}

class _SuccessBox extends StatelessWidget {
  const _SuccessBox(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: CgmaColors.successContainer,
        borderRadius: BorderRadius.circular(CgmaRadius.base),
      ),
      child: Text(
        message,
        style: AppText.labelSm.copyWith(color: CgmaColors.onSuccessContainer),
      ),
    );
  }
}
