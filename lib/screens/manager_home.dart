import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

const _portalLabel = "Portail Responsable d'antenne";
const _topBarText = "CGMA · Portail Responsable d'antenne · Antenne de l'Estuaire (Libreville / Ntoum)";
const _accountName = 'Sylvain Ondo';
const _accountRole = 'Responsable · Estuaire';

class _PurchaseRequest {
  const _PurchaseRequest({
    required this.ref,
    required this.requester,
    required this.object,
    required this.amount,
  });

  final String ref;
  final String requester;
  final String object;
  final String amount;
}

const _purchaseRequests = <_PurchaseRequest>[
  _PurchaseRequest(
    ref: 'DA-EST-091',
    requester: 'Magasin Ntoum',
    object: 'Filtres & huile hydraulique (Tracteur 90 CV)',
    amount: '245 000 FCFA',
  ),
  _PurchaseRequest(
    ref: 'DA-EST-090',
    requester: 'Atelier Estuaire',
    object: '4 socs de charrue renforcés + boulonnerie',
    amount: '380 000 FCFA',
  ),
  _PurchaseRequest(
    ref: 'DA-EST-088',
    requester: 'OT-2026-118',
    object: "Kit d'étanchéité pompe injection",
    amount: '165 000 FCFA',
  ),
];

class _Assignment {
  const _Assignment({
    required this.machine,
    required this.client,
    required this.agent,
    required this.transport,
    required this.status,
    required this.category,
  });

  final String machine;
  final String client;
  final String agent;
  final String transport;
  final String status;
  final String category;
}

const _assignments = <_Assignment>[
  _Assignment(
    machine: 'Tracteur 90 CV (EST-014)',
    client: 'Coop. Ntoum Agro · 6 ha',
    agent: 'Kévin Mintsa',
    transport: 'OMT-310 (Livré)',
    status: 'En mission',
    category: 'mission',
  ),
  _Assignment(
    machine: 'Moissonneuse (EST-022)',
    client: 'Ferme Essassa · 12 ha',
    agent: 'Brice Nzoghe',
    transport: 'Porte-char #TR-02',
    status: 'Acheminement',
    category: 'transport',
  ),
  _Assignment(
    machine: 'Tracteur 75 CV (EST-008)',
    client: 'GIE Kango · 4 ha',
    agent: 'Sans agent (autonome)',
    transport: 'OMT-312 (Prévu)',
    status: 'Conflit créneau',
    category: 'arbitrage',
  ),
];

class _TeamMember {
  const _TeamMember({
    required this.name,
    required this.role,
    required this.right,
    required this.active,
  });

  final String name;
  final String role;
  final String right;
  final bool active;
}

const _teamSeed = <_TeamMember>[
  _TeamMember(name: 'Patrick Obiang', role: "Agent d'antenne · Caisse", right: 'Magasin', active: true),
  _TeamMember(name: 'Kévin Mintsa', role: 'Agent technique terrain', right: 'Formateur', active: true),
  _TeamMember(name: 'Brice Nzoghe', role: 'Technicien maintenance', right: 'Magasin', active: true),
  _TeamMember(name: 'Mireille Ndong', role: 'Agent senior · Co-valideur', right: 'Formateur', active: false),
];

class ManagerHomeScreen extends StatefulWidget {
  const ManagerHomeScreen({super.key});

  @override
  State<ManagerHomeScreen> createState() => _ManagerHomeScreenState();
}

class _ManagerHomeScreenState extends State<ManagerHomeScreen> {
  final Map<String, String> _decisions = {
    'DA-EST-091': 'pending',
    'DA-EST-090': 'pending',
    'DA-EST-088': 'validated',
  };
  int _assignmentFilter = 0;
  final List<_TeamMember> _team = List.of(_teamSeed);

  int get _pendingCount => _decisions.values.where((d) => d == 'pending').length;

  void _decide(_PurchaseRequest request, String decision) {
    setState(() => _decisions[request.ref] = decision);
    showCgmaMessage(
      context,
      decision == 'validated'
          ? 'Demande ${request.ref} validée (${request.amount}) et transmise au magasin.'
          : 'Demande ${request.ref} refusée. Le demandeur a été notifié.',
    );
  }

  void _toggleMember(int index) {
    final member = _team[index];
    setState(() {
      _team[index] = _TeamMember(
        name: member.name,
        role: member.role,
        right: member.right,
        active: !member.active,
      );
    });
    showCgmaMessage(
      context,
      member.active
          ? 'Habilitation ${member.right} suspendue pour ${member.name}.'
          : 'Habilitation ${member.right} réactivée pour ${member.name}.',
    );
  }

  Widget _scaffold({required Widget banner, required Widget body}) {
    return PortalScaffold(
      portalLabel: _portalLabel,
      topBarText: _topBarText,
      navItems: const [
        PortalNavItem(label: 'Accueil', route: Routes.managerHome, icon: Icons.dashboard_outlined),
        PortalNavItem(label: 'Habilitations', route: Routes.habilitations, icon: Icons.verified_user_outlined),
        PortalNavItem(label: 'Achats & stocks', route: Routes.achatsStocks, icon: Icons.inventory_2_outlined),
      ],
      activeLabel: 'Accueil',
      accountName: _accountName,
      accountRole: _accountRole,
      onAccountTap: () => Navigator.of(context).pushReplacementNamed(Routes.profileManager),
      footerLeft: "Centre Gabonais de Machines Agricoles (CGMA) · Portail Responsable d'antenne",
      footerRight: 'Gouvernance antenne & séparation des tâches · +241 01 76 42 10',
      banner: banner,
      body: body,
    );
  }

  Widget _buildBanner(bool mobile) {
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CgmaBadge(
          "Antenne de l'Estuaire · 37 / 42 machines opérationnelles",
          tone: CgmaBadgeTone.success,
          icon: Icons.check_circle_outline,
        ),
        const SizedBox(height: 14),
        Text(
          "Tableau de pilotage — Responsable d'antenne",
          style: mobile ? AppText.headlineLgMobile : AppText.headlineLg,
        ),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Text(
            "Pilotez la disponibilité du parc, validez les achats sous seuil, supervisez les affectations terrain et gérez les habilitations de l'équipe.",
            style: AppText.bodyLg.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
        ),
      ],
    );
    final period = Text(
      'Période : Décembre 2026',
      style: AppText.labelLg.copyWith(color: CgmaColors.onSurfaceVariant),
    );
    return Container(
      decoration: const BoxDecoration(
        color: CgmaColors.surfaceContainerLow,
        border: Border(bottom: BorderSide(color: CgmaColors.outlineVariant)),
      ),
      child: PageWidth(
        vertical: mobile ? 24 : 32,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (mobile) ...[header, const SizedBox(height: 10), period] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: header),
                  const SizedBox(width: 24),
                  period,
                ],
              ),
            const SizedBox(height: 24),
            const ResponsiveGrid(
              columns: 4,
              tabletColumns: 2,
              mobileColumns: 1,
              children: [
                KpiCard(
                  label: 'Disponibilité du parc',
                  value: '88,1 %',
                  footnote: '37 actives · 3 maintenance · 2 pannes',
                  icon: Icons.agriculture_outlined,
                ),
                KpiCard(
                  label: 'Plan de maintenance',
                  value: '94,5 %',
                  footnote: "17 / 18 visites préventives à l'heure",
                  icon: Icons.build_circle_outlined,
                ),
                KpiCard(
                  label: 'SLA réparation (24–72h)',
                  value: '91,2 %',
                  footnote: 'Moy. 31 h · 1 OT critique > 48h',
                  icon: Icons.timer_outlined,
                ),
                KpiCard(
                  label: 'Taux de recouvrement',
                  value: '96,4 %',
                  footnote: '14,82 M / 15,37 M FCFA encaissés',
                  icon: Icons.payments_outlined,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _decisionCell(_PurchaseRequest request) {
    final state = _decisions[request.ref] ?? 'pending';
    if (state == 'validated') return statusBadge('Validée');
    if (state == 'refused') return statusBadge('Refusée');
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        CgmaButton(
          label: 'Valider',
          compact: true,
          onPressed: () => _decide(request, 'validated'),
        ),
        CgmaButton(
          label: 'Refuser',
          variant: CgmaButtonVariant.secondary,
          compact: true,
          onPressed: () => _decide(request, 'refused'),
        ),
      ],
    );
  }

  Widget _purchasePanel() {
    final pending = _pendingCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: "Demandes d'achat sous seuil (≤ 500 000 FCFA)",
          subtitle: "Validez directement les besoins urgents de l'atelier et du magasin sans escalade au siège.",
          trailing: CgmaBadge(
            pending == 0 ? 'Aucune demande à arbitrer' : '$pending demandes à arbitrer',
            tone: pending == 0 ? CgmaBadgeTone.success : CgmaBadgeTone.warning,
          ),
        ),
        const SizedBox(height: 16),
        CgmaTable(
          headers: const ['Réf. & Demandeur', 'Objet de la dépense', 'Montant', 'Décision'],
          flex: const [3, 4, 2, 3],
          minWidth: 820,
          rows: [
            for (final request in _purchaseRequests)
              [
                cellStack(request.ref, secondary: request.requester, mono: true),
                Text(request.object, style: AppText.bodyMd),
                Text(request.amount, style: AppText.monoMd.copyWith(fontWeight: FontWeight.w600)),
                _decisionCell(request),
              ],
          ],
        ),
      ],
    );
  }

  Widget _assignmentBadge(String status) => statusBadge(
        status,
        tone: status == 'En mission' ? CgmaBadgeTone.success : null,
      );

  Widget _assignmentsPanel() {
    final list = switch (_assignmentFilter) {
      1 => _assignments.where((a) => a.category == 'transport').toList(),
      2 => _assignments.where((a) => a.category == 'arbitrage').toList(),
      _ => _assignments,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Supervision des affectations terrain',
          subtitle: 'Vue consolidée des machines déployées, des agents techniques assignés et des ordres de transport.',
          trailing: FilterPills(
            labels: const ['Toutes (3)', 'Transport', 'Arbitrage'],
            initialIndex: _assignmentFilter,
            onChanged: (i) => setState(() => _assignmentFilter = i),
          ),
        ),
        const SizedBox(height: 16),
        CgmaTable(
          headers: const ['Machine & Client', 'Agent technique', 'Transport', 'Statut'],
          flex: const [4, 3, 3, 2],
          minWidth: 760,
          rows: [
            for (final a in list)
              [
                cellStack(a.machine, secondary: a.client),
                Text(a.agent, style: AppText.bodyMd),
                Text(a.transport, style: AppText.labelLg.copyWith(fontWeight: FontWeight.w500)),
                _assignmentBadge(a.status),
              ],
          ],
        ),
      ],
    );
  }

  Widget _parkCard() {
    const rows = [
      ('Disponibles & en mission', '37 (88%)', 37 / 42, CgmaColors.success),
      ('Maintenance préventive', '3 (7%)', 3 / 42, CgmaColors.warning),
      ('Immobilisées (hors SLA)', '2 (5%)', 2 / 42, CgmaColors.error),
    ];
    return CgmaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('État du parc provincial', style: AppText.titleLg)),
              const SizedBox(width: 8),
              const CgmaBadge('42 unités', tone: CgmaBadgeTone.outline),
            ],
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    rows[i].$1,
                    style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
                  ),
                ),
                const SizedBox(width: 8),
                Text(rows[i].$2, style: AppText.monoMd.copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 6),
            CgmaProgressBar(value: rows[i].$3, color: rows[i].$4, height: 8),
          ],
          const SizedBox(height: 18),
          const CgmaCallout(
            tone: CgmaBadgeTone.warning,
            icon: Icons.warning_amber_rounded,
            title: 'Alerte SLA · OT-2026-118 (52 h)',
            child: Text('Tracteur EST-019 immobilisé à Ntoum en attente de validation du kit pompe injection.'),
          ),
        ],
      ),
    );
  }

  Widget _teamCard() {
    return CgmaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Gestion des habilitations équipe', style: AppText.titleLg),
          const SizedBox(height: 6),
          Text(
            'Attribuez ou suspendez les droits Magasin et Formateur dans le respect de la séparation des tâches.',
            style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < _team.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_team[i].name, style: AppText.labelLg),
                        const SizedBox(height: 2),
                        Text(
                          _team[i].role,
                          style: AppText.labelSm.copyWith(
                            color: CgmaColors.onSurfaceVariant,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _RightToggleBadge(
                    label: '${_team[i].right} : ${_team[i].active ? 'Actif' : 'Inactif'}',
                    active: _team[i].active,
                    onTap: () => _toggleMember(i),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mobile = isMobileWidth(context);
    final desktop = isDesktopWidth(context);
    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _purchasePanel(),
        const SizedBox(height: 32),
        _assignmentsPanel(),
      ],
    );
    final right = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _parkCard(),
        const SizedBox(height: 24),
        _teamCard(),
      ],
    );
    return _scaffold(
      banner: _buildBanner(mobile),
      body: ContentSection(
        vertical: 40,
        child: desktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 7, child: left),
                  const SizedBox(width: 24),
                  Expanded(flex: 5, child: right),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [left, const SizedBox(height: 32), right],
              ),
      ),
    );
  }
}

class _RightToggleBadge extends StatelessWidget {
  const _RightToggleBadge({required this.label, required this.active, required this.onTap});

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(CgmaRadius.full),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: CgmaBadge(label, tone: active ? CgmaBadgeTone.success : CgmaBadgeTone.neutral),
      ),
    );
  }
}
