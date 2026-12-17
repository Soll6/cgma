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

const _inspectionLabels = <String>[
  'Carrosserie, cabine et éclairage',
  'Pneumatiques, jantes et essieux',
  'Circuit hydraulique & flexibles',
  'Charrue 4 socs (usure & attelage)',
];

const _inspectionOptions = <String>[
  'Conforme',
  'Réserve mineure',
  'Dommage constaté',
];

class _LogEntry {
  const _LogEntry(this.text, this.time);

  final String text;
  final String time;
}

const _logSeed = <_LogEntry>[
  _LogEntry('Fin de labour parcelle B2 (6,0 ha achevés)', '15:10'),
  _LogEntry('Arrivée sur parcelle & démarrage compteur', '08:12'),
  _LogEntry("Checklist départ signée à l'antenne Ntoum", '07:35'),
];

class MissionScreen extends StatefulWidget {
  const MissionScreen({super.key});

  @override
  State<MissionScreen> createState() => _MissionScreenState();
}

class _MissionScreenState extends State<MissionScreen> {
  final _compteurController = TextEditingController(text: '1 432,5');
  final _carburantController = TextEditingController(text: '75');
  final _surfaceController = TextEditingController(text: '6,0');
  final List<String> _inspections = ['Conforme', 'Conforme', 'Conforme', 'Conforme'];
  late final List<_LogEntry> _logs = List.of(_logSeed);
  int _tab = 1;
  int _extraLogCount = 0;
  bool _signed = false;
  bool _closed = false;

  @override
  void dispose() {
    _compteurController.dispose();
    _carburantController.dispose();
    _surfaceController.dispose();
    super.dispose();
  }

  void _addLogPoint() {
    final totalMinutes = 15 * 60 + 18 + _extraLogCount;
    final time =
        '${(totalMinutes ~/ 60).toString().padLeft(2, '0')}:${(totalMinutes % 60).toString().padLeft(2, '0')}';
    setState(() {
      _logs.insert(0, _LogEntry("Point d'étape : contrôle visuel du tracteur sur parcelle", time));
      _extraLogCount++;
    });
    showCgmaMessage(context, "Point d'étape ajouté au journal d'exécution ($time).");
  }

  void _collectSignature() {
    if (_signed) {
      showCgmaMessage(context, 'Signature de Paul Ondo déjà recueillie sur la tablette.');
      return;
    }
    setState(() => _signed = true);
    showCgmaMessage(context, 'Signature du représentant producteur recueillie sur tablette.');
  }

  void _closeMission() {
    if (_closed) {
      showCgmaMessage(context, 'Mission MIS-2026-0842 déjà clôturée.');
      return;
    }
    if (!_signed) {
      showCgmaMessage(
        context,
        "Recueillez d'abord la signature du représentant producteur pour clôturer la mission.",
      );
      return;
    }
    setState(() {
      _closed = true;
      _logs.insert(0, const _LogEntry("Mission clôturée & checklist retour transmise à l'antenne", '15:18'));
    });
    showCgmaMessage(
      context,
      "Mission MIS-2026-0842 clôturée. Checklist retour transmise à l'antenne pour libération de caution.",
    );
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
      activeLabel: 'Exécution de mission',
      accountName: _accountName,
      accountRole: _accountRole,
      onAccountTap: () => Navigator.of(context).pushReplacementNamed(Routes.profileField),
      footerLeft: 'Centre Gabonais de Machines Agricoles (CGMA) · Portail Agent technique',
      footerRight: 'Contrôle contradictoire & suivi GPS · +241 01 76 42 10',
      banner: banner,
      body: body,
    );
  }

  Widget _stepCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool done,
    required bool highlight,
  }) {
    final Color iconBackground;
    final Color iconColor;
    if (done) {
      iconBackground = CgmaColors.successContainer;
      iconColor = CgmaColors.onSuccessContainer;
    } else if (highlight) {
      iconBackground = CgmaColors.primaryContainer;
      iconColor = CgmaColors.onPrimaryContainer;
    } else {
      iconBackground = CgmaColors.surfaceContainer;
      iconColor = CgmaColors.onSurfaceVariant;
    }
    return CgmaCard(
      padding: const EdgeInsets.all(16),
      borderColor: highlight ? CgmaColors.primary : CgmaColors.outlineVariant,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(icon, size: 38, background: iconBackground, color: iconColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.titleMd),
                const SizedBox(height: 2),
                Text(
                  subtitle,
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

  Widget _buildBanner(bool mobile) {
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CgmaBadge(
          'MIS-2026-0842 · Mode hors-ligne prêt',
          tone: CgmaBadgeTone.success,
          icon: Icons.offline_pin_outlined,
        ),
        const SizedBox(height: 14),
        Text(
          'Exécution de mission & checklist départ/retour',
          style: mobile ? AppText.headlineLgMobile : AppText.headlineLg,
        ),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Text(
            'Coopérative Ntoum Agro · Parcelle B2 (6 ha) · Tracteur 90 CV (CGMA-EST-014) + Charrue 4 socs.',
            style: AppText.bodyLg.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
        ),
      ],
    );
    final timestamp = Text(
      '17/12/2026 · 15:18 UTC+1',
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
            if (mobile) ...[header, const SizedBox(height: 10), timestamp] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: header),
                  const SizedBox(width: 24),
                  timestamp,
                ],
              ),
            const SizedBox(height: 24),
            ResponsiveGrid(
              columns: 3,
              tabletColumns: 3,
              mobileColumns: 1,
              children: [
                _stepCard(
                  icon: Icons.check_circle_outline,
                  title: '1. Checklist départ',
                  subtitle: 'Validée à 07:35 · 1 428,0 h',
                  done: true,
                  highlight: false,
                ),
                _stepCard(
                  icon: Icons.agriculture_outlined,
                  title: '2. Exécution parcelle',
                  subtitle: '6,0 ha labourés · 4,5 h',
                  done: true,
                  highlight: false,
                ),
                _stepCard(
                  icon: Icons.fact_check_outlined,
                  title: '3. Checklist retour',
                  subtitle: _closed ? 'Validée · 1 432,5 h' : 'À saisir & faire signer',
                  done: _closed,
                  highlight: !_closed,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _departPanel() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CgmaCallout(
          tone: CgmaBadgeTone.success,
          icon: Icons.verified_outlined,
          child: Text('Checklist départ validée le 17/12/2026 à 07:35 par K. Mintsa et P. Obiang.'),
        ),
        SizedBox(height: 16),
        ResponsiveGrid(
          columns: 3,
          tabletColumns: 3,
          mobileColumns: 1,
          spacing: 12,
          runSpacing: 12,
          children: [
            _SummaryTile(label: 'Compteur départ', value: '1 428,0 h'),
            _SummaryTile(label: 'Carburant départ', value: '100 %'),
            _SummaryTile(label: 'État général', value: '4/4 Conforme'),
          ],
        ),
      ],
    );
  }

  Widget _photoBlock(BuildContext context) {
    const image = StitchImage(
      'node_12109327292555412360__img1.jpg',
      width: 92,
      height: 72,
      borderRadius: BorderRadius.all(Radius.circular(CgmaRadius.base)),
    );
    final caption = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Constat photo retour', style: AppText.labelLg),
        const SizedBox(height: 2),
        Text(
          'IMG_0842_RET.jpg · Horodatée',
          style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w400),
        ),
      ],
    );
    final addButton = CgmaButton(
      label: 'Ajouter photo',
      icon: Icons.add_a_photo_outlined,
      variant: CgmaButtonVariant.secondary,
      compact: true,
      onPressed: () => showCgmaMessage(context, 'Photo de constat ajoutée : IMG_0842_RET_02.jpg (horodatée).'),
    );
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: CgmaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(CgmaRadius.base),
        border: Border.all(color: CgmaColors.outlineVariant),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 420) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    image,
                    const SizedBox(width: 12),
                    Expanded(child: caption),
                  ],
                ),
                const SizedBox(height: 10),
                Align(alignment: Alignment.centerLeft, child: addButton),
              ],
            );
          }
          return Row(
            children: [
              image,
              const SizedBox(width: 12),
              Expanded(child: caption),
              const SizedBox(width: 12),
              addButton,
            ],
          );
        },
      ),
    );
  }

  Widget _retourPanel(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ResponsiveGrid(
          columns: 3,
          tabletColumns: 3,
          mobileColumns: 1,
          spacing: 12,
          runSpacing: 12,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const FieldLabel('Compteur retour (h)'),
                const SizedBox(height: 6),
                CgmaInput(controller: _compteurController, keyboardType: TextInputType.number),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const FieldLabel('Carburant retour (%)'),
                const SizedBox(height: 6),
                CgmaInput(controller: _carburantController, keyboardType: TextInputType.number),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const FieldLabel('Surface réalisée (ha)'),
                const SizedBox(height: 6),
                CgmaInput(controller: _surfaceController, keyboardType: TextInputType.number),
              ],
            ),
          ],
        ),
        const SizedBox(height: 18),
        const Text("Points d'inspection retour", style: AppText.labelLg),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: CgmaColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(CgmaRadius.base),
            border: Border.all(color: CgmaColors.outlineVariant),
          ),
          child: Column(
            children: [
              for (var i = 0; i < _inspectionLabels.length; i++) ...[
                if (i > 0) const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final label = Text(_inspectionLabels[i], style: AppText.bodyMd);
                      final dropdown = CgmaDropdown(
                        value: _inspections[i],
                        options: _inspectionOptions,
                        onChanged: (v) => setState(() => _inspections[i] = v),
                      );
                      if (constraints.maxWidth < 460) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [label, const SizedBox(height: 6), dropdown],
                        );
                      }
                      return Row(
                        children: [
                          Expanded(child: label),
                          const SizedBox(width: 12),
                          SizedBox(width: 200, child: dropdown),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        _photoBlock(context),
        if (_closed) ...[
          const SizedBox(height: 14),
          const CgmaCallout(
            tone: CgmaBadgeTone.success,
            icon: Icons.check_circle_outline,
            child: Text(
              "Mission MIS-2026-0842 clôturée. Checklist retour transmise à l'antenne pour libération de caution.",
            ),
          ),
        ],
      ],
    );
  }

  Widget _checklistCard() {
    return CgmaCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final title = Text('Contrôle contradictoire du matériel', style: AppText.titleLg);
                final tabs = Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _TabPill(
                      label: 'Départ (Validée)',
                      selected: _tab == 0,
                      onTap: () => setState(() => _tab = 0),
                    ),
                    _TabPill(
                      label: _closed ? 'Retour (Validée)' : 'Retour (En cours)',
                      selected: _tab == 1,
                      onTap: () => setState(() => _tab = 1),
                    ),
                  ],
                );
                if (constraints.maxWidth < 620) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [title, const SizedBox(height: 12), tabs],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: title),
                    const SizedBox(width: 12),
                    tabs,
                  ],
                );
              },
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(20),
            child: _tab == 0 ? _departPanel() : _retourPanel(context),
          ),
        ],
      ),
    );
  }

  Widget _journalCard() {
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
              Text("Journal d'exécution terrain", style: AppText.titleLg),
              CgmaButton(
                label: "+ Point d'étape",
                variant: CgmaButtonVariant.secondary,
                compact: true,
                onPressed: _addLogPoint,
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < _logs.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == 0 ? CgmaColors.primary : CgmaColors.outlineVariant,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _logs[i].text,
                      style: AppText.labelLg.copyWith(fontWeight: FontWeight.w500),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _logs[i].time,
                    style: AppText.monoMd.copyWith(fontSize: 12, color: CgmaColors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _closingRow(String label, Widget value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: CgmaColors.outlineVariant)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Text(
              label,
              style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 6,
            child: Align(alignment: Alignment.centerRight, child: value),
          ),
        ],
      ),
    );
  }

  Widget _closingCard() {
    return CgmaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Clôture & signature producteur', style: AppText.titleLg),
          const SizedBox(height: 8),
          _closingRow(
            'Durée moteur relevée',
            const Text(
              '+4,5 h (1 428 → 1 432,5 h)',
              textAlign: TextAlign.right,
              style: AppText.labelLg,
            ),
          ),
          _closingRow(
            'Surface validée',
            const Text('6,0 ha / 6,0 ha', textAlign: TextAlign.right, style: AppText.labelLg),
          ),
          _closingRow(
            'Impact caution',
            const CgmaBadge('Libérable (150 000 FCFA)', tone: CgmaBadgeTone.success),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: CgmaColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(CgmaRadius.base),
              border: Border.all(color: CgmaColors.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text('Représentant producteur', style: AppText.titleMd),
                    ),
                    const SizedBox(width: 8),
                    CgmaBadge(
                      _signed ? 'Signée' : 'En attente',
                      tone: _signed ? CgmaBadgeTone.success : CgmaBadgeTone.warning,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text('Paul Ondo · Coopérative Ntoum Agro', style: AppText.bodyMd),
                const SizedBox(height: 12),
                CgmaButton(
                  label: 'Recueillir signature tablette',
                  icon: Icons.draw_outlined,
                  variant: CgmaButtonVariant.secondary,
                  compact: true,
                  expand: true,
                  onPressed: _collectSignature,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          CgmaButton(
            label: 'Valider et clôturer la mission',
            icon: Icons.task_alt,
            expand: true,
            onPressed: _closeMission,
          ),
          if (_closed) ...[
            const SizedBox(height: 12),
            const CgmaCallout(
              tone: CgmaBadgeTone.success,
              icon: Icons.check_circle_outline,
              child: Text(
                "Mission MIS-2026-0842 clôturée. Checklist retour transmise à l'antenne pour libération de caution.",
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _machineCard() {
    return CgmaCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const StitchImage(
            'node_12109327292555412360__img2.jpg',
            width: 104,
            height: 84,
            borderRadius: BorderRadius.all(Radius.circular(CgmaRadius.base)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CGMA-EST-014',
                  style: AppText.monoMd.copyWith(fontWeight: FontWeight.w600, color: CgmaColors.primary),
                ),
                const SizedBox(height: 4),
                const Text('Tracteur 90 CV · Massey Ferguson', style: AppText.titleMd),
                const SizedBox(height: 4),
                Text(
                  'GPS : 0.382° N, 9.761° E',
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

  @override
  Widget build(BuildContext context) {
    final mobile = isMobileWidth(context);
    final desktop = isDesktopWidth(context);
    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _checklistCard(),
        const SizedBox(height: 24),
        _journalCard(),
      ],
    );
    final right = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _closingCard(),
        const SizedBox(height: 24),
        _machineCard(),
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
                children: [left, const SizedBox(height: 24), right],
              ),
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? CgmaColors.primary : CgmaColors.surfaceContainer,
      borderRadius: BorderRadius.circular(CgmaRadius.full),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            label,
            style: AppText.labelSm.copyWith(
              color: selected ? CgmaColors.onPrimary : CgmaColors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: CgmaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(CgmaRadius.base),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppText.labelSm.copyWith(
              color: CgmaColors.onSurfaceVariant,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 4),
          Text(value, style: AppText.titleLg),
        ],
      ),
    );
  }
}
