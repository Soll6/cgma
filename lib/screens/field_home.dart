import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

const _portalLabel = 'Portail Agent technique de terrain';
const _topBarText =
    "CGMA · Portail Agent technique de terrain · Antenne de l'Estuaire (Libreville / Ntoum)";
const _accountName = 'Kévin Mintsa';
const _accountRole = 'Technicien · Estuaire';

const _checklistItems = <String>[
  'Pression pneumatiques et essieux conformes',
  'Niveau huile moteur et hydraulique vérifié',
  'Attelage 3 points et prise de force sécurisés',
  'Signature producteur recueillie sur tablette',
];

class _QuickAccess {
  const _QuickAccess({required this.icon, required this.title, required this.subtitle});

  final IconData icon;
  final String title;
  final String subtitle;
}

const _quickAccess = <_QuickAccess>[
  _QuickAccess(icon: Icons.agriculture_outlined, title: 'Missions du jour', subtitle: '2 chantiers assignés'),
  _QuickAccess(icon: Icons.build_outlined, title: 'Ordres de travail', subtitle: '2 OT · 1 critique'),
  _QuickAccess(icon: Icons.fact_check_outlined, title: 'Checklist matériel', subtitle: 'Compteur 1 428 h'),
  _QuickAccess(icon: Icons.school_outlined, title: 'Session formation', subtitle: 'Sam. 19 déc. · Ntoum'),
];

class FieldHomeScreen extends StatefulWidget {
  const FieldHomeScreen({super.key});

  @override
  State<FieldHomeScreen> createState() => _FieldHomeScreenState();
}

class _FieldHomeScreenState extends State<FieldHomeScreen> {
  final _hourController = TextEditingController(text: '1 432,5');
  final _fuelController = TextEditingController(text: '75');
  final List<bool> _checks = [false, false, false, false];
  final Set<String> _startedOrders = <String>{};
  final Set<String> _closedOrders = <String>{};
  bool _paused = false;
  bool _checklistSaved = false;

  @override
  void dispose() {
    _hourController.dispose();
    _fuelController.dispose();
    super.dispose();
  }

  void _openQuick(int index) {
    switch (index) {
      case 0:
        Navigator.of(context).pushReplacementNamed(Routes.mission);
      case 1:
        Navigator.of(context).pushReplacementNamed(Routes.mobileWorkOrders);
      case 2:
        showCgmaMessage(context, 'Checklist matériel EST-014 : compteur 1 428 h, 4 points de contrôle à valider.');
      default:
        showCgmaMessage(context, 'Session formation du samedi 19 déc. à Ntoum : module Sécurité & Attelage.');
    }
  }

  void _togglePause() {
    setState(() => _paused = !_paused);
    showCgmaMessage(
      context,
      _paused
          ? 'Pause signalée sur la mission MIS-2026-0842 à 15:18.'
          : 'Mission MIS-2026-0842 reprise sur la parcelle B2.',
    );
  }

  void _handleOrder(String ot) {
    if (_closedOrders.contains(ot)) return;
    if (ot == 'OT-2026-118') {
      setState(() => _closedOrders.add(ot));
      showCgmaMessage(context, 'OT-2026-118 clôturé : remplacement du kit pompe injection validé.');
      return;
    }
    if (_startedOrders.contains(ot)) {
      setState(() {
        _startedOrders.remove(ot);
        _closedOrders.add(ot);
      });
      showCgmaMessage(context, 'OT-2026-121 clôturé : révision préventive 250 h validée.');
    } else {
      setState(() => _startedOrders.add(ot));
      showCgmaMessage(context, 'OT-2026-121 démarré : révision préventive 250 h en cours.');
    }
  }

  void _validateChecklist() {
    if (!_checks.every((checked) => checked)) {
      showCgmaMessage(context, 'Confirmez les 4 points de contrôle avant de valider la checklist.');
      return;
    }
    setState(() => _checklistSaved = true);
    showCgmaMessage(context, 'Checklist horodatée et enregistrée pour la mission MIS-2026-0842.');
  }

  Widget _scaffold({required Widget banner, required Widget body}) {
    return PortalScaffold(
      portalLabel: _portalLabel,
      topBarText: _topBarText,
      navItems: const [
        PortalNavItem(label: 'Accueil', route: Routes.fieldHome, icon: Icons.dashboard_outlined),
        PortalNavItem(label: 'Exécution de mission', route: Routes.mission, icon: Icons.fact_check_outlined),
        PortalNavItem(label: 'Ordres mobile', route: Routes.mobileWorkOrders, icon: Icons.assignment_outlined),
      ],
      activeLabel: 'Accueil',
      accountName: _accountName,
      accountRole: _accountRole,
      onAccountTap: () => Navigator.of(context).pushReplacementNamed(Routes.profileField),
      footerLeft: 'Centre Gabonais de Machines Agricoles (CGMA) · Portail Agent technique',
      footerRight: 'Interventions terrain & suivi GPS · +241 01 76 42 10',
      banner: banner,
      body: body,
    );
  }

  Widget _buildBanner(bool mobile) {
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CgmaBadge(
          'En service terrain · Synchronisation hors-ligne à jour',
          tone: CgmaBadgeTone.success,
          icon: Icons.cloud_done_outlined,
        ),
        const SizedBox(height: 14),
        Text(
          'Tableau de bord — Agent technique de terrain',
          style: mobile ? AppText.headlineLgMobile : AppText.headlineLg,
        ),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Text(
            'Consultez vos missions de mécanisation, exécutez vos ordres de travail de maintenance et validez les checklists départ/retour sur parcelle.',
            style: AppText.bodyLg.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
        ),
      ],
    );
    final date = Text(
      'Jeudi 17 déc. 2026',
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
            if (mobile) ...[header, const SizedBox(height: 10), date] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: header),
                  const SizedBox(width: 24),
                  date,
                ],
              ),
            const SizedBox(height: 24),
            ResponsiveGrid(
              columns: 4,
              tabletColumns: 2,
              mobileColumns: 1,
              children: [
                for (var i = 0; i < _quickAccess.length; i++) _quickCard(_quickAccess[i], i),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _quickCard(_QuickAccess item, int index) {
    return CgmaCard(
      padding: const EdgeInsets.all(16),
      onTap: () => _openQuick(index),
      child: Row(
        children: [
          IconTile(
            item.icon,
            size: 40,
            background: CgmaColors.primaryContainer,
            color: CgmaColors.onPrimaryContainer,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: AppText.titleMd),
                const SizedBox(height: 2),
                Text(
                  item.subtitle,
                  style: AppText.labelSm.copyWith(
                    color: CgmaColors.onSurfaceVariant,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _missionsPanel() {
    final missionOne = CgmaCard(
      padding: const EdgeInsets.all(20),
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
                    Text(
                      "MIS-2026-0842 · Aujourd'hui 07:30 – 15:30",
                      style: AppText.monoMd.copyWith(fontSize: 11.5, color: CgmaColors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Labour lourd — Coopérative Ntoum Agro (6 ha)',
                      style: AppText.titleLg,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tracteur 90 CV (CGMA-EST-014) + Charrue 4 socs · Parcelle B2 (Ntoum Est)',
                      style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              CgmaBadge(
                _paused ? 'En pause' : 'En cours (4,5 h)',
                tone: _paused ? CgmaBadgeTone.warning : CgmaBadgeTone.success,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.only(top: 12),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: CgmaColors.outlineVariant)),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 10,
              children: [
                Text(
                  'Contact : +241 07 45 12 88',
                  style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    CgmaButton(
                      label: _paused ? 'Reprendre la mission' : 'Signaler pause',
                      variant: CgmaButtonVariant.secondary,
                      compact: true,
                      onPressed: _togglePause,
                    ),
                    CgmaButton(
                      label: 'Clôturer la mission',
                      compact: true,
                      onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.mission),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final missionTwo = CgmaCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MIS-2026-0846 · Demain 08:00 – 14:00',
                  style: AppText.monoMd.copyWith(fontSize: 11.5, color: CgmaColors.onSurfaceVariant),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Pulvérisation & hersage — Ferme Essassa (4 ha)',
                  style: AppText.titleLg,
                ),
                const SizedBox(height: 6),
                Text(
                  'Tracteur 90 CV (CGMA-EST-014) · Parcelle Sud Essassa',
                  style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          const CgmaBadge('Planifiée', tone: CgmaBadgeTone.neutral),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Mes missions de mécanisation',
          trailing: CgmaBadge(
            _paused ? 'Mission en pause' : '1 chantier en cours',
            tone: _paused ? CgmaBadgeTone.warning : CgmaBadgeTone.success,
          ),
        ),
        const SizedBox(height: 16),
        missionOne,
        const SizedBox(height: 16),
        missionTwo,
      ],
    );
  }

  Widget _orderAction(String ot) {
    if (_closedOrders.contains(ot)) return statusBadge('Clôturé');
    final started = _startedOrders.contains(ot);
    final label = ot == 'OT-2026-118' ? 'Clôturer' : (started ? 'Clôturer' : 'Démarrer OT');
    return CgmaButton(
      label: label,
      variant: CgmaButtonVariant.secondary,
      compact: true,
      onPressed: () => _handleOrder(ot),
    );
  }

  Widget _ordersPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(
          title: 'Ordres de travail assignés',
          trailing: CgmaBadge('1 SLA critique', tone: CgmaBadgeTone.warning),
        ),
        const SizedBox(height: 16),
        CgmaTable(
          headers: const ['OT & Machine', 'Anomalie / Travaux', 'SLA', 'Action'],
          flex: const [3, 4, 2, 2],
          minWidth: 680,
          rows: [
            [
              cellStack('OT-2026-118', secondary: 'Tracteur EST-019', mono: true),
              const Text('Remplacement kit pompe injection', style: AppText.bodyMd),
              Text(
                '52 h / 72 h',
                style: AppText.monoMd.copyWith(fontWeight: FontWeight.w600, color: CgmaColors.error),
              ),
              _orderAction('OT-2026-118'),
            ],
            [
              cellStack('OT-2026-121', secondary: 'Moissonneuse EST-022', mono: true),
              const Text('Révision préventive 250 h', style: AppText.bodyMd),
              Text('18 h / 72 h', style: AppText.monoMd.copyWith(fontWeight: FontWeight.w600)),
              _orderAction('OT-2026-121'),
            ],
          ],
        ),
      ],
    );
  }

  Widget _checklistCard() {
    return CgmaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('Checklist terrain · EST-014', style: AppText.titleLg)),
              const SizedBox(width: 8),
              const CgmaBadge('1 428 h', tone: CgmaBadgeTone.outline),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final hourField = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const FieldLabel('Compteur horaire (h)'),
                  const SizedBox(height: 6),
                  CgmaInput(controller: _hourController, keyboardType: TextInputType.number),
                ],
              );
              final fuelField = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const FieldLabel('Carburant (%)'),
                  const SizedBox(height: 6),
                  CgmaInput(controller: _fuelController, keyboardType: TextInputType.number),
                ],
              );
              if (constraints.maxWidth < 320) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [hourField, const SizedBox(height: 12), fuelField],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: hourField),
                  const SizedBox(width: 12),
                  Expanded(child: fuelField),
                ],
              );
            },
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < _checklistItems.length; i++)
            CgmaCheckRow(
              value: _checks[i],
              label: _checklistItems[i],
              onChanged: (v) => setState(() => _checks[i] = v),
            ),
          const SizedBox(height: 10),
          CgmaButton(
            label: 'Valider la checklist terrain',
            icon: Icons.verified_outlined,
            expand: true,
            onPressed: _validateChecklist,
          ),
          if (_checklistSaved) ...[
            const SizedBox(height: 12),
            const CgmaCallout(
              tone: CgmaBadgeTone.success,
              icon: Icons.check_circle_outline,
              child: Text('Checklist horodatée et enregistrée pour la mission MIS-2026-0842.'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _parcelleCard() {
    return CgmaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('Parcelle active · Ntoum B2', style: AppText.titleLg)),
              const SizedBox(width: 8),
              const CgmaBadge('6,0 ha', tone: CgmaBadgeTone.outline),
            ],
          ),
          const SizedBox(height: 14),
          const StitchImage(
            'node_4727352011559460913__img1.jpg',
            height: 180,
            width: double.infinity,
            borderRadius: BorderRadius.all(Radius.circular(CgmaRadius.base)),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              Text(
                '0.382° N, 9.761° E',
                style: AppText.monoMd.copyWith(color: CgmaColors.onSurfaceVariant),
              ),
              CgmaButton(
                label: 'Itinéraire GPS',
                icon: Icons.directions_outlined,
                variant: CgmaButtonVariant.secondary,
                compact: true,
                onPressed: () => showCgmaMessage(
                  context,
                  'Itinéraire GPS lancé vers la parcelle B2 (Ntoum Est) : 0.382° N, 9.761° E.',
                ),
              ),
            ],
          ),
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
        _missionsPanel(),
        const SizedBox(height: 32),
        _ordersPanel(),
      ],
    );
    final right = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _checklistCard(),
        const SizedBox(height: 24),
        _parcelleCard(),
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
