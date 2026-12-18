import 'package:flutter/material.dart';

import '../data/parc.dart';
import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

/// Dotation T4 d'une antenne provinciale, modifiable dans le backoffice.
class _Dotation {
  _Dotation({
    required this.province,
    required this.amount,
    required this.eligibles,
    required this.status,
  });

  final String province;
  int amount;
  final int eligibles;
  String status;
}

/// Entrée du journal des révisions (enveloppe ou dotation provinciale).
class _Revision {
  _Revision({
    required this.date,
    required this.author,
    required this.oldValue,
    required this.newValue,
    required this.badge,
    required this.tone,
    this.province,
  });

  final String date;
  final String author;
  final String? province;
  final String oldValue;
  final String newValue;
  final String badge;
  final CgmaBadgeTone tone;
}

String _groupDigits(int value) {
  final negative = value < 0;
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
    buffer.write(digits[i]);
  }
  return '${negative ? '-' : ''}$buffer';
}

String _formatFcfa(int value) => '${_groupDigits(value)} FCFA';

String _formatMillions(int value) =>
    '${(value / 1000000).toStringAsFixed(1).replaceAll('.', ',')} M FCFA';

String _formatPercent(double ratio) =>
    '${(ratio * 100).toStringAsFixed(1).replaceAll('.', ',')} %';

int? _parseAmount(String text) {
  final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) return null;
  return int.tryParse(digits);
}

String _nowStamp() {
  final now = DateTime.now();
  String two(int value) => value.toString().padLeft(2, '0');
  return '${two(now.day)}/${two(now.month)}/${now.year} · ${two(now.hour)}:${two(now.minute)}';
}

Widget _labeledField(String label, Widget field) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(label, style: AppText.labelSm),
      const SizedBox(height: 4),
      field,
    ],
  );
}

class AdminSubventionsScreen extends StatefulWidget {
  const AdminSubventionsScreen({super.key});

  @override
  State<AdminSubventionsScreen> createState() => _AdminSubventionsScreenState();
}

class _AdminSubventionsScreenState extends State<AdminSubventionsScreen> {
  final TextEditingController _enveloppeController = TextEditingController(text: '125 000 000');

  int _enveloppe = 125000000;
  bool _repartitionValidated = false;

  final List<_Dotation> _dotations = [
    _Dotation(province: 'Estuaire', amount: 31400000, eligibles: 142, status: 'Validée'),
    _Dotation(province: 'Woleu-Ntem', amount: 24800000, eligibles: 118, status: 'Validée'),
    _Dotation(province: 'Ngounié', amount: 18200000, eligibles: 96, status: 'Validée'),
    _Dotation(province: 'Haut-Ogooué', amount: 14600000, eligibles: 89, status: 'Validée'),
    _Dotation(province: 'Moyen-Ogooué', amount: 2200000, eligibles: 74, status: 'À valider'),
    _Dotation(province: 'Ogooué-Maritime', amount: 2800000, eligibles: 61, status: 'À valider'),
    _Dotation(province: 'Nyanga', amount: 2000000, eligibles: 52, status: 'À valider'),
    _Dotation(province: 'Ogooué-Ivindo', amount: 1200000, eligibles: 44, status: 'Validée'),
    _Dotation(province: 'Ogooué-Lolo', amount: 1200000, eligibles: 38, status: 'Validée'),
  ];

  final List<_Revision> _revisions = [
    _Revision(
      date: '16/12/2026 · 10:42',
      author: 'K. Mbourou (Admin)',
      province: 'Estuaire',
      oldValue: '28 900 000 FCFA',
      newValue: '31 400 000 FCFA',
      badge: 'Ajustée',
      tone: CgmaBadgeTone.warning,
    ),
    _Revision(
      date: '15/12/2026 · 16:18',
      author: 'Dr. J.-B. Ndong (DG)',
      province: 'Woleu-Ntem',
      oldValue: '23 500 000 FCFA',
      newValue: '24 800 000 FCFA',
      badge: 'Visée DG',
      tone: CgmaBadgeTone.success,
    ),
    _Revision(
      date: '12/12/2026 · 09:05',
      author: 'A. Mba (Tutelle)',
      province: 'Ngounié',
      oldValue: '17 600 000 FCFA',
      newValue: '18 200 000 FCFA',
      badge: 'Conforme',
      tone: CgmaBadgeTone.info,
    ),
  ];

  int get _totalDotations => _dotations.fold(0, (sum, dotation) => sum + dotation.amount);

  int get _remaining => _enveloppe - _totalDotations;

  double get _engagementRate => _totalDotations / _enveloppe;

  @override
  void dispose() {
    _enveloppeController.dispose();
    super.dispose();
  }

  void _applyEnveloppe() {
    final value = _parseAmount(_enveloppeController.text);
    if (value == null || value <= 0) {
      showCgmaMessage(context, 'Saisissez une enveloppe numérique valide en FCFA.');
      return;
    }
    final previous = _enveloppe;
    setState(() {
      _enveloppe = value;
      _enveloppeController.text = _groupDigits(value);
      _repartitionValidated = false;
      _revisions.insert(
        0,
        _Revision(
          date: _nowStamp(),
          author: 'K. Mbourou (Admin)',
          oldValue: _formatMillions(previous),
          newValue: _formatMillions(value),
          badge: 'Enveloppe',
          tone: CgmaBadgeTone.secondary,
        ),
      );
    });
    showCgmaMessage(
      context,
      'Enveloppe nationale T4 appliquée : ${_formatMillions(value)} · reste à répartir ${_formatMillions(_remaining)}.',
    );
  }

  Future<void> _editDotation(_Dotation dotation) async {
    final value = await showDialog<int>(
      context: context,
      builder: (_) => _DotationDialog(dotation: dotation),
    );
    if (!mounted) return;
    if (value == null || value == dotation.amount) return;
    final previous = dotation.amount;
    setState(() {
      dotation.amount = value;
      dotation.status = 'À valider';
      _repartitionValidated = false;
      _revisions.insert(
        0,
        _Revision(
          date: _nowStamp(),
          author: 'K. Mbourou (Admin)',
          province: dotation.province,
          oldValue: _formatFcfa(previous),
          newValue: _formatFcfa(value),
          badge: value > previous ? 'Revalorisée' : 'Réduite',
          tone: value > previous ? CgmaBadgeTone.success : CgmaBadgeTone.warning,
        ),
      );
    });
    showCgmaMessage(
      context,
      'Dotation ${dotation.province} mise à jour · ${_formatFcfa(value)}.',
    );
  }

  void _showHistory(_Dotation dotation) {
    final entries = _revisions.where((revision) => revision.province == dotation.province).toList();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: CgmaColors.surfaceContainerLowest,
        title: Text('Historique · ${dotation.province}', style: AppText.titleLg),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: SingleChildScrollView(
            child: SizedBox(
              width: double.maxFinite,
              child: entries.isEmpty
                  ? Text(
                      'Aucune révision enregistrée pour cette province.',
                      style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < entries.length; i++) ...[
                          if (i > 0) const Divider(height: 20),
                          _revisionTile(entries[i]),
                        ],
                      ],
                    ),
            ),
          ),
        ),
        actions: [
          CgmaButton(
            label: 'Fermer',
            variant: CgmaButtonVariant.text,
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
      ),
    );
  }

  Future<void> _validateRepartition() async {
    if (_totalDotations > _enveloppe) {
      showCgmaMessage(
        context,
        'Répartition incohérente : la somme des dotations dépasse l\'enveloppe nationale.',
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: CgmaColors.surfaceContainerLowest,
        title: Text('Valider la répartition T4 2026 ?', style: AppText.titleLg),
        content: Text(
          'Les 9 dotations provinciales (${_formatFcfa(_totalDotations)}) seront verrouillées et transmises pour visa à la Direction Générale. Le reste à répartir (${_formatFcfa(_remaining)}) restera disponible pour une révision ultérieure.',
          style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
        ),
        actions: [
          CgmaButton(
            label: 'Annuler',
            variant: CgmaButtonVariant.text,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          CgmaButton(
            label: 'Confirmer la répartition',
            icon: Icons.verified_outlined,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (confirmed != true) return;
    setState(() {
      _repartitionValidated = true;
      for (final dotation in _dotations) {
        dotation.status = 'Validée';
      }
    });
    showCgmaMessage(
      context,
      'Répartition T4 2026 validée · 9 dotations provinciales verrouillées pour visa DG.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final compactBrand = MediaQuery.sizeOf(context).width < 680;
    return PortalScaffold(
      portalLabel: compactBrand ? 'Admin' : 'Portail Administrateur Système',
      topBarText: 'CGMA · Administration Système & Sécurité · Backoffices métier',
      topBarHotline: 'MFA obligatoire · 8 rôles actifs',
      topBarLocation: 'Libreville (UTC+1)',
      brandRoute: Routes.adminHome,
      navItems: [
        PortalNavItem(label: 'Accueil', route: Routes.adminHome, icon: Icons.dashboard_outlined),
        PortalNavItem(label: 'Utilisateurs & rôles', route: Routes.adminUsers, icon: Icons.group_outlined),
        PortalNavItem(label: 'Référentiels', route: Routes.adminReferentiels, icon: Icons.tune),
        PortalNavItem(label: 'Subventions', route: Routes.adminSubventions, icon: Icons.account_balance_outlined),
      ],
      activeLabel: 'Subventions',
      accountName: 'K. Mbourou',
      accountRole: 'Admin Système · NOC Siège',
      onAccountTap: () => Navigator.of(context).pushReplacementNamed(Routes.profileAdmin),
      footerLeft: 'CGMA — Centre Gabonais de Machinisme Agricole · Administration Système',
      footerRight: 'Subventions · Backoffice métier · Libreville, Gabon',
      banner: PageBanner(
        leading: const BannerEyebrow(
          'SUB-01 · Dotations T4 2026 · Validation DG requise',
          icon: Icons.account_balance_outlined,
          tone: CgmaBadgeTone.secondary,
        ),
        title: 'Enveloppe & dotations de subventions',
        subtitle:
            'Paramétrage de l’enveloppe nationale T4 et répartition des dotations par antenne provinciale avant visa de la Direction Générale.',
        trailing: const CgmaBadge('Exercice T4 2026', tone: CgmaBadgeTone.success),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildKpis(),
          _buildEnvelopeWorkspace(),
          _buildHistoryAndRules(),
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
        children: [
          KpiCard(
            label: 'Enveloppe nationale',
            footnote: 'Exercice T4 2026',
            value: _formatMillions(_enveloppe),
            icon: Icons.account_balance_outlined,
            compactValue: true,
          ),
          KpiCard(
            label: 'Dotations cumulées',
            footnote: '9 antennes provinciales',
            value: _formatMillions(_totalDotations),
            icon: Icons.savings_outlined,
            compactValue: true,
          ),
          KpiCard(
            label: 'Taux d\'engagement',
            footnote: 'Dotations / enveloppe',
            value: _formatPercent(_engagementRate),
            badge: _engagementRate > 0.8 ? 'Élevé' : 'Maîtrisé',
            badgeTone: _engagementRate > 0.8 ? CgmaBadgeTone.warning : CgmaBadgeTone.success,
            icon: Icons.percent_outlined,
            compactValue: true,
          ),
          KpiCard(
            label: 'Reste à répartir',
            footnote: 'Disponible pour révision',
            value: _formatMillions(_remaining),
            valueColor: _remaining < 0 ? CgmaColors.error : null,
            icon: Icons.pie_chart_outline,
            compactValue: true,
          ),
          KpiCard(
            label: 'Statut de la répartition',
            footnote: 'Visa DG requis',
            value: _repartitionValidated ? 'Validée' : 'À valider',
            badge: _repartitionValidated ? 'Verrouillée' : 'En cours',
            badgeTone: _repartitionValidated ? CgmaBadgeTone.success : CgmaBadgeTone.warning,
            icon: Icons.verified_outlined,
            compactValue: true,
          ),
        ],
      ),
    );
  }

  Widget _buildEnvelopeWorkspace() {
    return ContentSection(
      vertical: 40,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(
            title: 'Enveloppe nationale & dotations provinciales',
            subtitle:
                'Paramétrage de l\'enveloppe T4 2026 et répartition par antenne avant visa de la Direction Générale.',
            trailing: CgmaBadge('SUB-01', tone: CgmaBadgeTone.secondary),
          ),
          const SizedBox(height: 16),
          _buildEnvelopeCard(),
          const SizedBox(height: 16),
          _buildControlCallout(),
          const SizedBox(height: 16),
          _buildDotationsTable(),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 12,
            runSpacing: 8,
            children: [
              CgmaButton(
                label: _repartitionValidated ? 'Répartition validée' : 'Valider la répartition',
                icon: Icons.verified_outlined,
                onPressed: _repartitionValidated ? null : _validateRepartition,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEnvelopeCard() {
    return CgmaCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('Enveloppe nationale T4 2026', style: AppText.titleLg)),
              const SizedBox(width: 8),
              CgmaBadge(_formatMillions(_enveloppe), tone: CgmaBadgeTone.primary),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Montant global alloué aux 9 antennes provinciales. Toute modification recalcule le reste à répartir et le taux d\'engagement.',
            style: AppText.bodySm.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final input = CgmaInput(
                controller: _enveloppeController,
                hint: 'Ex. 125 000 000',
                keyboardType: TextInputType.number,
                prefixIcon: Icons.payments_outlined,
                onSubmitted: (_) => _applyEnveloppe(),
              );
              final button = CgmaButton(
                label: 'Appliquer',
                icon: Icons.check,
                onPressed: _applyEnveloppe,
              );
              if (constraints.maxWidth < 420) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [input, const SizedBox(height: 10), button],
                );
              }
              return Row(
                children: [
                  Expanded(child: input),
                  const SizedBox(width: 12),
                  button,
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildControlCallout() {
    if (_totalDotations > _enveloppe) {
      final overflow = _totalDotations - _enveloppe;
      return CgmaCallout(
        tone: CgmaBadgeTone.danger,
        icon: Icons.warning_amber_rounded,
        title: 'Dépassement de ${_formatFcfa(overflow)}',
        child: Text(
          'La somme des dotations (${_formatFcfa(_totalDotations)}) dépasse l\'enveloppe nationale (${_formatFcfa(_enveloppe)}). Ajustez une dotation avant validation.',
        ),
      );
    }
    return CgmaCallout(
      tone: CgmaBadgeTone.info,
      icon: Icons.verified_outlined,
      title: 'Répartition cohérente avec l\'enveloppe.',
      child: Text(
        'Dotations cumulées : ${_formatFcfa(_totalDotations)} · reste à répartir : ${_formatFcfa(_remaining)}.',
      ),
    );
  }

  Widget _buildDotationsTable() {
    return CgmaTable(
      headers: const [
        'Province',
        'Dotation T4',
        'Part de l\'enveloppe',
        'Producteurs éligibles',
        'Statut',
        'Actions',
      ],
      flex: const [3, 2, 2, 2, 2, 3],
      minWidth: 1180,
      rows: [
        for (final dotation in _dotations)
          [
            cellStack(dotation.province, secondary: parcProvinces[dotation.province]),
            Text(
              _formatFcfa(dotation.amount),
              style: AppText.monoMd.copyWith(color: CgmaColors.primary, fontWeight: FontWeight.w600),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CgmaProgressBar(value: dotation.amount / _enveloppe, height: 6),
                const SizedBox(height: 4),
                Text(
                  _formatPercent(dotation.amount / _enveloppe),
                  style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant),
                ),
              ],
            ),
            Text('${dotation.eligibles}', style: AppText.monoMd),
            CgmaBadge(
              dotation.status,
              tone: dotation.status == 'Validée' ? CgmaBadgeTone.success : CgmaBadgeTone.warning,
            ),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                CgmaButton(
                  label: 'Modifier la dotation',
                  compact: true,
                  variant: CgmaButtonVariant.secondary,
                  onPressed: () => _editDotation(dotation),
                ),
                CgmaButton(
                  label: 'Historique',
                  compact: true,
                  variant: CgmaButtonVariant.text,
                  onPressed: () => _showHistory(dotation),
                ),
              ],
            ),
          ],
      ],
    );
  }

  Widget _buildHistoryAndRules() {
    final history = _buildHistoryCard();
    final rules = _buildRulesCard();
    return ContentSection(
      background: CgmaColors.surfaceContainerLow,
      topBorder: true,
      vertical: 48,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 960) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [history, const SizedBox(height: 24), rules],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 6, child: history),
              const SizedBox(width: 28),
              Expanded(flex: 5, child: rules),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHistoryCard() {
    return CgmaCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('Historique des révisions', style: AppText.titleLg)),
              const SizedBox(width: 8),
              CgmaBadge('${_revisions.length} entrées', tone: CgmaBadgeTone.neutral),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Journal des modifications de l\'enveloppe et des dotations provinciales (horodatage UTC+1).',
            style: AppText.bodySm.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < _revisions.length; i++) ...[
            if (i > 0) const Divider(height: 20),
            _revisionTile(_revisions[i]),
          ],
        ],
      ),
    );
  }

  Widget _revisionTile(_Revision revision) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            CgmaBadge(revision.badge, tone: revision.tone),
            Text(
              revision.date,
              style: AppText.monoMd.copyWith(fontSize: 12, color: CgmaColors.onSurfaceVariant),
            ),
            Text(
              revision.author,
              style: AppText.labelSm.copyWith(
                color: CgmaColors.onSurfaceVariant,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              revision.oldValue,
              style: AppText.monoMd.copyWith(
                color: CgmaColors.onSurfaceVariant,
                decoration: TextDecoration.lineThrough,
              ),
            ),
            const Icon(Icons.arrow_forward, size: 14, color: CgmaColors.outline),
            Text(
              revision.newValue,
              style: AppText.monoMd.copyWith(
                color: CgmaColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRulesCard() {
    return CgmaCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Règles d\'éligibilité', style: AppText.titleLg),
          const SizedBox(height: 4),
          Text(
            'Paliers de subvention appliqués aux producteurs et filières reconnues pour la campagne T4 2026.',
            style: AppText.bodySm.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          const _EligibilityRow(label: 'Palier Social', value: '50 %', tone: CgmaBadgeTone.success),
          const SizedBox(height: 8),
          const _EligibilityRow(label: 'Palier Intermédiaire', value: '25 %', tone: CgmaBadgeTone.warning),
          const SizedBox(height: 8),
          const _EligibilityRow(label: 'Palier Commercial', value: '100 %', tone: CgmaBadgeTone.neutral),
          const SizedBox(height: 16),
          Text('Filières éligibles', style: AppText.labelLg),
          const SizedBox(height: 8),
          const Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              CgmaBadge('Manioc', tone: CgmaBadgeTone.success),
              CgmaBadge('Banane plantain', tone: CgmaBadgeTone.success),
              CgmaBadge('Maïs', tone: CgmaBadgeTone.success),
              CgmaBadge('Riz', tone: CgmaBadgeTone.secondary),
              CgmaBadge('Maraîchage', tone: CgmaBadgeTone.success),
            ],
          ),
          const SizedBox(height: 16),
          CgmaButton(
            label: 'Voir les référentiels',
            icon: Icons.tune,
            variant: CgmaButtonVariant.secondary,
            expand: true,
            onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.adminReferentiels),
          ),
        ],
      ),
    );
  }
}

class _EligibilityRow extends StatelessWidget {
  const _EligibilityRow({required this.label, required this.value, required this.tone});

  final String label;
  final String value;
  final CgmaBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
        ),
        const SizedBox(width: 8),
        CgmaBadge(value, tone: tone),
      ],
    );
  }
}

/// Dialogue d'édition d'une dotation provinciale (montant en FCFA).
class _DotationDialog extends StatefulWidget {
  const _DotationDialog({required this.dotation});

  final _Dotation dotation;

  @override
  State<_DotationDialog> createState() => _DotationDialogState();
}

class _DotationDialogState extends State<_DotationDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: _groupDigits(widget.dotation.amount));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _parseAmount(_controller.text);
    if (value == null || value <= 0) {
      showCgmaMessage(context, 'Saisissez un montant de dotation valide en FCFA.');
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: CgmaColors.surfaceContainerLowest,
      title: Text('Dotation · ${widget.dotation.province}', style: AppText.titleLg),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _labeledField(
                'Dotation T4 (FCFA)',
                CgmaInput(
                  controller: _controller,
                  keyboardType: TextInputType.number,
                  prefixIcon: Icons.payments_outlined,
                  onSubmitted: (_) => _submit(),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Producteurs éligibles : ${widget.dotation.eligibles} · statut actuel : ${widget.dotation.status}.',
                style: AppText.bodySm.copyWith(color: CgmaColors.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
      actions: [
        CgmaButton(
          label: 'Annuler',
          variant: CgmaButtonVariant.text,
          onPressed: () => Navigator.of(context).pop(),
        ),
        CgmaButton(label: 'Enregistrer', icon: Icons.check, onPressed: _submit),
      ],
    );
  }
}
