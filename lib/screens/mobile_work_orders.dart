import 'package:flutter/material.dart';

import '../routes.dart';
import '../screen_directory.dart';
import '../theme/tokens.dart';
import '../widgets/ui.dart';

/// Mobile-first screen (Stitch frame 390×884). Rendered as a phone-width
/// column even on desktop, without the portal chrome.
class MobileWorkOrdersScreen extends StatefulWidget {
  const MobileWorkOrdersScreen({super.key});

  @override
  State<MobileWorkOrdersScreen> createState() => _MobileWorkOrdersScreenState();
}

class _MobileWorkOrdersScreenState extends State<MobileWorkOrdersScreen> {
  int _tab = 0;
  bool _online = false;
  bool _otClosed = false;
  bool _panneSaved = false;
  String _machine = 'Tracteur 90 CV · CGMA-EST-014';
  int _symptom = 0;
  final _pieces = <String>['Kit étanchéité pompe (PCE-INJ-012) × 1', 'Filtre gazole primaire (PCE-FIL-008) × 1'];

  static const _tabs = ['Mes OT (3)', 'Workflow OT', '+ Panne'];
  static const _machines = [
    'Tracteur 90 CV · CGMA-EST-014',
    'Moissonneuse · CGMA-EST-022',
    'Charrue 4 socs · CGMA-OUT-004',
  ];
  static const _symptoms = ['Fuite hydraulique', 'Surchauffe moteur', 'Panne électrique', 'Casse attelage'];

  void _sync() {
    setState(() => _online = true);
    showCgmaMessage(context, 'Synchronisation effectuée · 2 éléments envoyés au serveur CGMA.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CgmaColors.surfaceContainerLow,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Container(
              width: double.infinity,
              color: CgmaColors.surface,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _appBar(context),
                  if (!_online) _offlineBanner(),
                  _titleAndTabs(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                      child: switch (_tab) {
                        0 => _listView(),
                        1 => _workflowView(),
                        _ => _newPanneView(),
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _appBar(BuildContext context) {
    return Container(
      color: CgmaColors.primary,
      padding: const EdgeInsets.fromLTRB(8, 8, 12, 10),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Retour au portail Terrain',
            onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.fieldHome),
            icon: const Icon(Icons.arrow_back, color: CgmaColors.onPrimary, size: 20),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('CGMA Terrain', style: AppText.titleMd.copyWith(color: CgmaColors.onPrimary, fontWeight: FontWeight.w700)),
                Text('K. Mintsa · Estuaire', style: AppText.labelSm.copyWith(color: CgmaColors.onPrimary.withValues(alpha: 0.8), fontWeight: FontWeight.w400)),
              ],
            ),
          ),
          Material(
            color: CgmaColors.secondaryContainer,
            borderRadius: BorderRadius.circular(CgmaRadius.full),
            child: InkWell(
              onTap: _sync,
              borderRadius: BorderRadius.circular(CgmaRadius.full),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_online ? Icons.cloud_done_outlined : Icons.sync, size: 16, color: CgmaColors.onSecondaryContainer),
                    const SizedBox(width: 6),
                    Text('Synchroniser', style: AppText.labelSm.copyWith(color: CgmaColors.onSecondaryContainer)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            tooltip: 'Tous les écrans ($screenCount)',
            onPressed: () => showScreenIndex(context),
            icon: const Icon(Icons.grid_view_rounded, color: CgmaColors.onPrimary, size: 18),
          ),
        ],
      ),
    );
  }

  Widget _offlineBanner() {
    return Container(
      decoration: const BoxDecoration(
        color: CgmaColors.warningContainer,
        border: Border(bottom: BorderSide(color: CgmaColors.warning, width: 2)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.cloud_off_outlined, size: 16, color: CgmaColors.onWarningContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text('Hors-ligne · 2 en attente de synchro', style: AppText.labelSm.copyWith(color: CgmaColors.onWarningContainer)),
          ),
          Text('12:18', style: AppText.monoMd.copyWith(fontSize: 12, color: CgmaColors.onWarningContainer)),
        ],
      ),
    );
  }

  Widget _titleAndTabs() {
    return Container(
      decoration: const BoxDecoration(
        color: CgmaColors.surfaceContainerLow,
        border: Border(bottom: BorderSide(color: CgmaColors.outlineVariant)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Ordres de travail et pannes', style: AppText.headlineMd),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < _tabs.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: Material(
                    color: i == _tab ? CgmaColors.primary : CgmaColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(CgmaRadius.base),
                    child: InkWell(
                      onTap: () => setState(() => _tab = i),
                      borderRadius: BorderRadius.circular(CgmaRadius.base),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(CgmaRadius.base),
                          border: Border.all(color: i == _tab ? CgmaColors.primary : CgmaColors.outlineVariant),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _tabs[i],
                          textAlign: TextAlign.center,
                          style: AppText.labelSm.copyWith(color: i == _tab ? CgmaColors.onPrimary : CgmaColors.onSurfaceVariant),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _listView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _otCard(
          code: 'OT-2026-118',
          badge: 'CRITIQUE · 19h 42m',
          badgeBg: CgmaColors.errorContainer,
          badgeFg: CgmaColors.onErrorContainer,
          title: 'Tracteur 90 CV · CGMA-EST-019',
          body: 'Ntoum Est · Fuite pompe injection haute pression (immobilisé sur parcelle)',
          action: CgmaButton(
            label: 'Ouvrir le workflow réparation',
            icon: Icons.build_outlined,
            compact: true,
            expand: true,
            onPressed: () => setState(() => _tab = 1),
          ),
          critical: true,
        ),
        const SizedBox(height: 12),
        _otCard(
          code: 'OT-2026-121',
          badge: 'SLA : 53h 15m',
          badgeBg: CgmaColors.successContainer,
          badgeFg: CgmaColors.onSuccessContainer,
          title: 'Moissonneuse · CGMA-EST-022',
          body: 'Essassa · Révision préventive 250 h et graissage complet',
          action: CgmaButton(
            label: "Démarrer l'intervention",
            icon: Icons.play_arrow,
            variant: CgmaButtonVariant.secondary,
            compact: true,
            expand: true,
            onPressed: () => showCgmaMessage(context, 'Intervention OT-2026-121 démarrée · horodatage local enregistré.'),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: CgmaColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(CgmaRadius.md),
            border: Border.all(color: CgmaColors.warning),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('OT-2026-115', style: AppText.monoMd.copyWith(fontSize: 12, color: CgmaColors.onSurfaceVariant)),
                  const Spacer(),
                  const CgmaBadge('En file hors-ligne', tone: CgmaBadgeTone.warning),
                ],
              ),
              const SizedBox(height: 8),
              Text('Charrue 4 socs · CGMA-OUT-004', style: AppText.titleMd),
              const SizedBox(height: 4),
              Text(
                'Kango · Soc n°2 remplacé et boulonné (clôturé à 10:40)',
                style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _otCard({
    required String code,
    required String badge,
    required Color badgeBg,
    required Color badgeFg,
    required String title,
    required String body,
    required Widget action,
    bool critical = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: CgmaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(CgmaRadius.md),
        border: Border.all(color: critical ? CgmaColors.error : CgmaColors.outlineVariant, width: critical ? 2 : 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(code, style: AppText.monoMd.copyWith(fontSize: 12, color: CgmaColors.onSurfaceVariant)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(CgmaRadius.full)),
                child: Text(badge, style: AppText.labelSm.copyWith(color: badgeFg, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(title, style: AppText.titleMd),
          const SizedBox(height: 4),
          Text(body, style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant)),
          const SizedBox(height: 12),
          action,
        ],
      ),
    );
  }

  Widget _workflowView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: CgmaColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(CgmaRadius.md),
            border: Border.all(color: CgmaColors.error, width: 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('OT-2026-118 · EST-019', style: AppText.monoMd.copyWith(fontSize: 12, color: CgmaColors.onSurfaceVariant)),
                  const Spacer(),
                  const CgmaBadge('CRITIQUE · 19h 42m', tone: CgmaBadgeTone.danger),
                ],
              ),
              const SizedBox(height: 6),
              Text('Workflow de réparation', style: AppText.headlineMd),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _stepCard(
          index: '1. Diagnostic terrain',
          status: 'Validé',
          statusTone: CgmaBadgeTone.success,
          child: Text(
            'Joint spi pompe injection fissuré (code P0087). Pression carburant insuffisante au démarrage.',
            style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
        ),
        const SizedBox(height: 12),
        _stepCard(
          index: '2. Pièces consommées',
          status: 'En cours',
          statusTone: CgmaBadgeTone.warning,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final piece in _pieces)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.inventory_2_outlined, size: 15, color: CgmaColors.onSurfaceVariant),
                      const SizedBox(width: 8),
                      Expanded(child: Text(piece, style: AppText.bodyMd)),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              CgmaButton(
                label: '+ Ajouter une pièce magasin',
                variant: CgmaButtonVariant.secondary,
                compact: true,
                onPressed: () {
                  setState(() => _pieces.add('Filtre hydraulique (PCE-HYD-021) × 1'));
                  showCgmaMessage(context, 'Pièce ajoutée localement à la consommation de l\'OT.');
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _stepCard(
          index: '3. Résolution & essai',
          status: _otClosed ? 'Clôturé' : 'À clôturer',
          statusTone: _otClosed ? CgmaBadgeTone.success : CgmaBadgeTone.warning,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StitchImage('node_5213818428210185596__img1.jpg', height: 150, width: double.infinity, borderRadius: BorderRadius.circular(CgmaRadius.base)),
              const SizedBox(height: 12),
              CgmaButton(
                label: "Clôturer l'OT (hors-ligne)",
                icon: Icons.task_alt,
                expand: true,
                compact: true,
                onPressed: _otClosed
                    ? null
                    : () {
                        setState(() => _otClosed = true);
                        showCgmaMessage(context, 'OT-2026-118 clôturé localement.');
                      },
              ),
              if (_otClosed) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: CgmaColors.successContainer, borderRadius: BorderRadius.circular(CgmaRadius.base)),
                  child: Text(
                    'OT-2026-118 clôturé localement. Synchronisation automatique dès retour réseau.',
                    style: AppText.bodySm.copyWith(color: CgmaColors.onSuccessContainer),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _stepCard({
    required String index,
    required String status,
    required CgmaBadgeTone statusTone,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: CgmaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(CgmaRadius.md),
        border: Border.all(color: CgmaColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(index, style: AppText.titleMd)),
              CgmaBadge(status, tone: statusTone),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _newPanneView() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CgmaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(CgmaRadius.md),
        border: Border.all(color: CgmaColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Déclarer une nouvelle panne', style: AppText.titleLg),
          const SizedBox(height: 14),
          Text('Machine concernée', style: AppText.labelLg),
          const SizedBox(height: 6),
          CgmaDropdown(value: _machine, options: _machines, onChanged: (v) => setState(() => _machine = v)),
          const SizedBox(height: 14),
          Text('Symptôme principal', style: AppText.labelLg),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < _symptoms.length; i++)
                Material(
                  color: i == _symptom ? CgmaColors.primary : CgmaColors.surface,
                  borderRadius: BorderRadius.circular(CgmaRadius.base),
                  child: InkWell(
                    onTap: () => setState(() => _symptom = i),
                    borderRadius: BorderRadius.circular(CgmaRadius.base),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(CgmaRadius.base),
                        border: Border.all(color: i == _symptom ? CgmaColors.primary : CgmaColors.outlineVariant),
                      ),
                      child: Text(
                        _symptoms[i],
                        style: AppText.labelSm.copyWith(color: i == _symptom ? CgmaColors.onPrimary : CgmaColors.onSurfaceVariant),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text('Photo de l\'anomalie', style: AppText.labelLg),
          const SizedBox(height: 6),
          CgmaButton(
            label: 'Prendre une photo',
            icon: Icons.add_a_photo_outlined,
            variant: CgmaButtonVariant.secondary,
            compact: true,
            onPressed: () => showCgmaMessage(context, 'Appareil photo simulé · photo prête à être jointe.'),
          ),
          const SizedBox(height: 16),
          CgmaButton(
            label: 'Enregistrer le ticket (hors-ligne)',
            icon: Icons.save_outlined,
            expand: true,
            compact: true,
            onPressed: () => setState(() => _panneSaved = true),
          ),
          if (_panneSaved) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: CgmaColors.successContainer, borderRadius: BorderRadius.circular(CgmaRadius.base)),
              child: Text(
                'Ticket panne enregistré hors-ligne et ajouté à la file de synchronisation.',
                style: AppText.bodySm.copyWith(color: CgmaColors.onSuccessContainer),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
