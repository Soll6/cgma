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

enum _SlotTone { mission, libre, preventif, conflit, confirme, retour }

class _Slot {
  const _Slot(this.label, this.tone, this.detail);

  final String label;
  final _SlotTone tone;
  final String detail;
}

class _MachineRow {
  const _MachineRow({required this.name, required this.code, required this.slots});

  final String name;
  final String code;
  final List<_Slot> slots;

  bool get hasConflict => slots.any((s) => s.tone == _SlotTone.conflit);
}

const _machineRows = <_MachineRow>[
  _MachineRow(
    name: 'MF 4709 (90 CV)',
    code: 'CGMA-EST-014',
    slots: [
      _Slot('Mission', _SlotTone.mission, 'CGMA-EST-014 · Jeu 17 déc. · Ntoum Nord (RES-0142) · Agent P. Mba'),
      _Slot('Libre', _SlotTone.libre, "CGMA-EST-014 · Ven 18 déc. · Créneau libre à l'antenne"),
      _Slot('Préventif', _SlotTone.preventif, 'CGMA-EST-014 · Lun 21 déc. · Préventif graissage (1h)'),
      _Slot('Conflit (2)', _SlotTone.conflit, 'CONFLIT · CGMA-EST-014 · Mar 22 déc. : RES-0142 (Ntoum Nord) vs RES-0147 (Kango Est)'),
    ],
  ),
  _MachineRow(
    name: 'Gyrobroyeur 1,80 m',
    code: 'CGMA-EST-022',
    slots: [
      _Slot('Libre', _SlotTone.libre, 'CGMA-EST-022 · Jeu 17 déc. · Base Ntoum (Disponible)'),
      _Slot('Confirmée', _SlotTone.confirme, 'CGMA-EST-022 · Ven 18 déc. · Kango Est (RES-0136) · Agent P. Mba'),
      _Slot('Confirmée', _SlotTone.confirme, 'CGMA-EST-022 · Lun 21 déc. · Kango Est (RES-0136) · Agent P. Mba'),
      _Slot('Retour', _SlotTone.retour, 'CGMA-EST-022 · Mar 22 déc. · Retour & checklist prévus'),
    ],
  ),
  _MachineRow(
    name: 'Charrue 3 socs',
    code: 'CGMA-EST-041',
    slots: [
      _Slot('Mission', _SlotTone.mission, 'CGMA-EST-041 · Jeu 17 déc. · Ferme Kango (RES-0139) · Autonome'),
      _Slot('Libre', _SlotTone.libre, 'CGMA-EST-041 · Ven 18 déc. · Base Ntoum (Disponible)'),
      _Slot('Libre', _SlotTone.libre, 'CGMA-EST-041 · Lun 21 déc. · Base Ntoum (Disponible)'),
      _Slot('Libre', _SlotTone.libre, 'CGMA-EST-041 · Mar 22 déc. · Base Ntoum (Disponible)'),
    ],
  ),
  _MachineRow(
    name: 'Remorque 6 T',
    code: 'CGMA-EST-052',
    slots: [
      _Slot('Mission', _SlotTone.mission, 'CGMA-EST-052 · Jeu 17 déc. · Transport intrants Ntoum · Agent J. Ondo'),
      _Slot('Mission', _SlotTone.mission, 'CGMA-EST-052 · Ven 18 déc. · Transport intrants Ntoum · Agent J. Ondo'),
      _Slot('Libre', _SlotTone.libre, 'CGMA-EST-052 · Lun 21 déc. · Base Ntoum (Disponible)'),
      _Slot('Libre', _SlotTone.libre, 'CGMA-EST-052 · Mar 22 déc. · Base Ntoum (Disponible)'),
    ],
  ),
];

class AgentPlanningScreen extends StatefulWidget {
  const AgentPlanningScreen({super.key});

  @override
  State<AgentPlanningScreen> createState() => _AgentPlanningScreenState();
}

class _AgentPlanningScreenState extends State<AgentPlanningScreen> {
  int _filter = 0;
  bool _conflictResolved = false;
  String _selectedCode = 'CGMA-EST-014';
  int _selectedCol = 3;
  String _selectedDetail = 'CONFLIT · CGMA-EST-014 · Mar 22 déc. : RES-0142 (Ntoum Nord) vs RES-0147 (Kango Est)';

  List<_MachineRow> get _visibleRows => _filter == 1 ? _machineRows.where((r) => r.hasConflict).toList() : _machineRows;

  void _selectSlot(_MachineRow row, int col) {
    setState(() {
      _selectedCode = row.code;
      _selectedCol = col;
      _selectedDetail = row.slots[col].detail;
    });
  }

  void _resolveConflict() {
    setState(() {
      _conflictResolved = true;
      _selectedCode = 'CGMA-EST-014';
      _selectedCol = 3;
      _selectedDetail = 'ARBITRÉ · CGMA-EST-014 · Mar 22 déc. : RES-0147 (Kango Est) confirmé, RES-0142 (Ntoum Nord) replanifié le 23 déc.';
    });
    showCgmaMessage(context, 'Conflit arbitré : créneau du 22 déc. réattribué à Kango Est (RES-0147).');
  }

  @override
  Widget build(BuildContext context) {
    final rows = _visibleRows;
    return PortalScaffold(
      portalLabel: "Portail Agent d'antenne",
      navItems: _agentNavItems,
      activeLabel: 'Planning & affectations',
      accountName: 'Patrick Obiang',
      accountRole: 'Agent · Estuaire',
      onAccountTap: () => Navigator.of(context).pushReplacementNamed(Routes.profileAgent),
      banner: _PlanningBanner(resolved: _conflictResolved, onResolve: _resolveConflict),
      footerLeft: 'Centre Gabonais de Machines Agricoles (CGMA) · Planning & Flotte',
      footerRight: 'Dispatching (RES-04) · Transport (RES-10) · Géorepérage (TEL-03)',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ContentSection(
            vertical: 32,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final calendar = _buildCalendar(context, rows);
                final fleet = _buildFleetPanel();
                if (constraints.maxWidth >= 960) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 7, child: calendar),
                      const SizedBox(width: 24),
                      Expanded(flex: 5, child: fleet),
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [calendar, const SizedBox(height: 24), fleet],
                );
              },
            ),
          ),
          _buildMissionsSection(context),
        ],
      ),
    );
  }

  Widget _buildCalendar(BuildContext context, List<_MachineRow> rows) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PanelHeader(
          title: 'Calendrier des créneaux réservés',
          titleStyle: AppText.headlineMd,
          trailing: FilterPills(
            labels: const ['Tout le parc (4)', 'Conflits (1)'],
            onChanged: (i) => setState(() => _filter = i),
          ),
        ),
        const SizedBox(height: 16),
        CgmaTable(
          headers: const ['Machine / Code', 'Jeu 17', 'Ven 18', 'Lun 21', 'Mar 22'],
          flex: const [3, 2, 2, 2, 2],
          minWidth: 640,
          rows: [
            for (final row in rows)
              [
                cellStack(
                  row.name,
                  secondary: row.code,
                  primaryStyle: AppText.labelLg.copyWith(fontWeight: FontWeight.w600),
                ),
                for (var col = 0; col < row.slots.length; col++)
                  _SlotButton(
                    slot: row.slots[col],
                    selected: _selectedCode == row.code && _selectedCol == col,
                    onTap: () => _selectSlot(row, col),
                  ),
              ],
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: CgmaColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(CgmaRadius.md),
            border: Border.all(
              color: _selectedDetail.startsWith('CONFLIT') ? CgmaColors.error : CgmaColors.outlineVariant,
            ),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final detail = Text(_selectedDetail, style: AppText.bodyMd);
              final hint = Text(
                'Cliquez sur un créneau',
                style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w400),
              );
              if (constraints.maxWidth < 480) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [detail, const SizedBox(height: 6), hint],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: detail),
                  const SizedBox(width: 12),
                  hint,
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFleetPanel() {
    return CgmaCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.all(20),
            child: _PanelHeader(
              title: 'Suivi temps réel de la flotte',
              subtitle: 'Télématique GPS & géorepérage (TEL-03 / TEL-04)',
              trailing: CgmaBadge('En direct', tone: CgmaBadgeTone.success, icon: Icons.sensors_outlined),
            ),
          ),
          StitchImage(
            'node_3837402180278607622__img1.jpg',
            height: 220,
            width: double.infinity,
          ),
          const Divider(height: 1),
          const Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _FleetRow(
                  title: 'CGMA-EST-014 · MF 4709',
                  subtitle: 'Ntoum Nord · Géorepérage parcelle OK',
                  status: '1 420 h · Actif',
                  tone: CgmaBadgeTone.success,
                ),
                Divider(height: 21),
                _FleetRow(
                  title: 'CGMA-EST-041 · Charrue 3 socs',
                  subtitle: 'Kango Sud · Dans la zone contrat',
                  status: 'En mission',
                  tone: CgmaBadgeTone.info,
                ),
                Divider(height: 21),
                _FleetRow(
                  title: 'Porte-char #TR-02 (OMT-034)',
                  subtitle: 'RN1 vers Kango · Vitesse 48 km/h',
                  status: 'En transit',
                  tone: CgmaBadgeTone.warning,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMissionsSection(BuildContext context) {
    return ContentSection(
      background: CgmaColors.surfaceContainerLow,
      topBorder: true,
      bottomBorder: true,
      vertical: 44,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _PanelHeader(
            title: 'Ordres de mission transport (RES-10)',
            subtitle: "Suivi des livraisons et récupérations d'équipements avec imputation des coûts de logistique.",
            titleStyle: AppText.headlineMd,
          ),
          const SizedBox(height: 20),
          CgmaTable(
            headers: const ['N° Ordre / Machine', 'Trajet & véhicule', 'Coût imputé', 'Statut'],
            flex: const [3, 4, 2, 2],
            minWidth: 760,
            rows: [
              [
                cellStack(
                  'OMT-2026-034',
                  secondary: 'Gyrobroyeur 1,80 m (CGMA-EST-022)',
                  primaryStyle: AppText.monoMd.copyWith(color: CgmaColors.onSurface, fontWeight: FontWeight.w600),
                ),
                Text('Base Ntoum → Kango Est · Porte-char #TR-02', style: AppText.bodyMd),
                Text('28 000 FCFA', style: AppText.monoMd.copyWith(fontWeight: FontWeight.w600)),
                statusBadge('En transit'),
              ],
              [
                cellStack(
                  'OMT-2026-035',
                  secondary: 'Charrue 3 socs (CGMA-EST-041)',
                  primaryStyle: AppText.monoMd.copyWith(color: CgmaColors.onSurface, fontWeight: FontWeight.w600),
                ),
                Text('Kango Sud → Base Ntoum (Récupération 17h)', style: AppText.bodyMd),
                Text('15 000 FCFA', style: AppText.monoMd.copyWith(fontWeight: FontWeight.w600)),
                statusBadge('Planifié'),
              ],
              [
                cellStack(
                  'OMT-2026-031',
                  secondary: 'MF 4709 (CGMA-EST-014)',
                  primaryStyle: AppText.monoMd.copyWith(color: CgmaColors.onSurface, fontWeight: FontWeight.w600),
                ),
                Text('Base Ntoum → Ntoum Nord · Autonome', style: AppText.bodyMd),
                Text('15 000 FCFA', style: AppText.monoMd.copyWith(fontWeight: FontWeight.w600)),
                statusBadge('Livré'),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _PlanningBanner extends StatelessWidget {
  const _PlanningBanner({required this.resolved, required this.onResolve});

  final bool resolved;
  final VoidCallback onResolve;

  @override
  Widget build(BuildContext context) {
    final mobile = isMobileWidth(context);
    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BannerEyebrow(
          'Dispatching (RES-04) · Transport (RES-10) · Flotte GPS (TEL-04)',
          icon: Icons.event_available_outlined,
          tone: CgmaBadgeTone.success,
        ),
        const SizedBox(height: 10),
        Text(
          "Planning et affectations de l'antenne",
          style: mobile ? AppText.headlineLgMobile : AppText.headlineLg,
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Text(
            'Visualisez les créneaux réservés, arbitrez les conflits de planning bloquants, suivez la flotte en temps réel et pilotez les ordres de mission transport.',
            style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
        ),
      ],
    );
    final week = Text(
      'Semaine 51 · 16–22 déc. 2026',
      style: AppText.monoMd.copyWith(color: CgmaColors.onSurfaceVariant),
    );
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
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 760) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [titleBlock, const SizedBox(height: 12), week],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(child: titleBlock),
                    const SizedBox(width: 24),
                    week,
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
            if (resolved) _resolvedBanner() else _conflictBanner(),
          ],
        ),
      ),
    );
  }

  Widget _resolvedBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CgmaColors.successContainer,
        borderRadius: BorderRadius.circular(CgmaRadius.md),
        border: Border.all(color: CgmaColors.success),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_outline, size: 22, color: CgmaColors.onSuccessContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Conflit de créneau arbitré (RES-04)',
                  style: AppText.labelLg.copyWith(color: CgmaColors.onSuccessContainer),
                ),
                const SizedBox(height: 2),
                Text(
                  'Créneau du 22 déc. réattribué à Kango Est (RES-0147) ; Ntoum Nord (RES-0142) replanifié le 23 déc. avec le Gyrobroyeur 1,80 m (CGMA-EST-022).',
                  style: AppText.bodyMd.copyWith(color: CgmaColors.onSuccessContainer),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _conflictBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CgmaColors.errorContainer,
        borderRadius: BorderRadius.circular(CgmaRadius.md),
        border: Border.all(color: CgmaColors.error),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final message = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.warning_amber_rounded, size: 22, color: CgmaColors.onErrorContainer),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '1 conflit de créneau bloquant détecté (RES-04)',
                      style: AppText.labelLg.copyWith(color: CgmaColors.onErrorContainer),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Massey Ferguson 4709 (CGMA-EST-014) sollicité simultanément le 22 déc. sur Ntoum Nord (RES-0142) et Kango Est (RES-0147).',
                      style: AppText.bodyMd.copyWith(color: CgmaColors.onErrorContainer),
                    ),
                  ],
                ),
              ),
            ],
          );
          final button = CgmaButton(
            label: 'Arbitrer le créneau',
            compact: true,
            onPressed: onResolve,
          );
          if (constraints.maxWidth < 620) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [message, const SizedBox(height: 12), button],
            );
          }
          return Row(
            children: [
              Expanded(child: message),
              const SizedBox(width: 16),
              button,
            ],
          );
        },
      ),
    );
  }
}

class _SlotButton extends StatelessWidget {
  const _SlotButton({required this.slot, required this.selected, required this.onTap});

  final _Slot slot;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    late Color bg;
    late Color fg;
    switch (slot.tone) {
      case _SlotTone.mission:
        bg = CgmaColors.successContainer;
        fg = CgmaColors.onSuccessContainer;
      case _SlotTone.libre:
        bg = CgmaColors.surfaceContainer;
        fg = CgmaColors.onSurfaceVariant;
      case _SlotTone.preventif:
        bg = CgmaColors.warningContainer;
        fg = CgmaColors.onWarningContainer;
      case _SlotTone.conflit:
        bg = CgmaColors.errorContainer;
        fg = CgmaColors.onErrorContainer;
      case _SlotTone.confirme:
        bg = CgmaColors.secondaryContainer;
        fg = CgmaColors.onSecondaryContainer;
      case _SlotTone.retour:
        bg = CgmaColors.surfaceContainer;
        fg = CgmaColors.onSurfaceVariant;
    }
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(CgmaRadius.base),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(CgmaRadius.base),
            border: selected ? Border.all(color: CgmaColors.primary, width: 2) : null,
          ),
          child: Text(
            slot.label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.labelSm.copyWith(color: fg),
          ),
        ),
      ),
    );
  }
}

class _FleetRow extends StatelessWidget {
  const _FleetRow({required this.title, required this.subtitle, required this.status, required this.tone});

  final String title;
  final String subtitle;
  final String status;
  final CgmaBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final textBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: AppText.labelLg),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w400),
        ),
      ],
    );
    final badge = CgmaBadge(status, tone: tone);
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 320) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [textBlock, const SizedBox(height: 8), badge],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: textBlock),
            const SizedBox(width: 10),
            badge,
          ],
        );
      },
    );
  }
}

class _PanelHeader extends StatelessWidget {
  const _PanelHeader({required this.title, this.subtitle, this.trailing, this.titleStyle});

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final TextStyle? titleStyle;

  @override
  Widget build(BuildContext context) {
    final textBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: titleStyle ?? AppText.titleLg),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
        ],
      ],
    );
    if (trailing == null) return textBlock;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 480) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [textBlock, const SizedBox(height: 12), trailing!],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: textBlock),
            const SizedBox(width: 12),
            trailing!,
          ],
        );
      },
    );
  }
}
