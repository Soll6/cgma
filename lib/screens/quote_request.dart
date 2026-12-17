import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

class _Equipment {
  const _Equipment({
    required this.option,
    required this.shortName,
    required this.unit,
    required this.commercial,
    required this.inter,
    required this.social,
    required this.caution,
  });

  final String option;
  final String shortName;
  final String unit;
  final double commercial;
  final double inter;
  final double social;
  final double caution;
}

const _equipments = <_Equipment>[
  _Equipment(
    option: 'Massey Ferguson 4709 (90 CV) — Labour lourd (FCFA / ha)',
    shortName: 'Massey Ferguson 4709 (90 CV)',
    unit: 'ha',
    commercial: 65000,
    inter: 48000,
    social: 35000,
    caution: 45000,
  ),
  _Equipment(
    option: 'Moissonneuse Yanmar YH850 — Récolte céréales (FCFA / ha)',
    shortName: 'Moissonneuse Yanmar YH850',
    unit: 'ha',
    commercial: 78000,
    inter: 58000,
    social: 42000,
    caution: 60000,
  ),
  _Equipment(
    option: 'Gyrobroyeur lourd 1,80 m — Préparation parcelle (FCFA / ha)',
    shortName: 'Gyrobroyeur lourd 1,80 m',
    unit: 'ha',
    commercial: 42000,
    inter: 32000,
    social: 24000,
    caution: 30000,
  ),
  _Equipment(
    option: 'Remorque basculante 6 T — Transport agricole (FCFA / h)',
    shortName: 'Remorque basculante 6 T',
    unit: 'h',
    commercial: 22000,
    inter: 16500,
    social: 12000,
    caution: 25000,
  ),
];

const _antenneOptions = <String>[
  'Estuaire (Libreville / Ntoum)',
  'Woleu-Ntem (Oyem)',
  'Ngounié (Mouila)',
  'Haut-Ogooué (Franceville)',
  'Ogooué-Lolo (Koulamoutou)',
];

const _tierOptions = <String>[
  'Social — Producteur individuel éligible',
  'Intermédiaire — Coopérative agricole',
  'Commercial — Entreprise / Non subventionné',
];

const _tierLabels = <String>[
  'Palier Social · Subvention maximale',
  'Palier Intermédiaire · Enveloppe État',
  'Palier Commercial · Sans subvention',
];

const _parcelOptions = <String>[
  'Ntoum Nord · 4,5 ha (OSM vérifiée)',
  'Kango Est · 6,0 ha (OSM vérifiée)',
  'Ntoum Sud · 3,2 ha (OSM vérifiée)',
];

String _fcfa(double amount) {
  final rounded = amount.round();
  final digits = rounded.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
    buffer.write(digits[i]);
  }
  return '${rounded < 0 ? '-' : ''}$buffer FCFA';
}

String _formatQty(double value) {
  if (value == value.roundToDouble()) return value.round().toString();
  return value.toStringAsFixed(1).replaceAll('.', ',');
}

class QuoteRequestScreen extends StatefulWidget {
  const QuoteRequestScreen({super.key});

  @override
  State<QuoteRequestScreen> createState() => _QuoteRequestScreenState();
}

class _QuoteRequestScreenState extends State<QuoteRequestScreen> {
  final _qtyController = TextEditingController(text: '4,5');
  final _daysController = TextEditingController(text: '2');
  final _dateController = TextEditingController(text: '22/12/2026');

  int _equipmentIndex = 0;
  int _tierIndex = 1;
  String _antenne = _antenneOptions.first;
  String _parcelle = _parcelOptions.first;
  double _quantity = 4.5;
  int _days = 2;
  bool _withAgent = true;
  bool _submitted = false;

  @override
  void dispose() {
    _qtyController.dispose();
    _daysController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  void _setQuantity(double value) {
    final next = value < 0.5 ? 0.5 : value;
    setState(() => _quantity = next);
    final text = _formatQty(next);
    _qtyController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _onQtyChanged(String raw) {
    final parsed = double.tryParse(raw.replaceAll(',', '.').trim());
    if (parsed == null) return;
    setState(() => _quantity = parsed < 0.5 ? 0.5 : parsed);
  }

  void _onDaysChanged(String raw) {
    final parsed = int.tryParse(raw.trim());
    if (parsed == null) return;
    setState(() => _days = parsed < 1 ? 1 : parsed);
  }

  void _submit() {
    setState(() => _submitted = true);
    showCgmaMessage(context, 'Demande enregistrée sous la référence DEV-2026-0148. Réponse sous 48 h ouvrées.');
  }

  @override
  Widget build(BuildContext context) {
    final eq = _equipments[_equipmentIndex];
    final qty = _quantity < 0.5 ? 0.5 : _quantity;
    final days = _days < 1 ? 1 : _days;
    final activeRate = _tierIndex == 0 ? eq.social : (_tierIndex == 1 ? eq.inter : eq.commercial);
    final grossOp = eq.commercial * qty;
    final netOp = activeRate * qty;
    final subsidy = grossOp - netOp;
    final agentCost = _withAgent ? 12000.0 * days : 0.0;
    const transportCost = 15000.0;
    final total = netOp + agentCost + transportCost;
    final subtitle = '${eq.shortName} · ${_formatQty(qty)} ${eq.unit}';

    final formColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _formBlock(
          title: '1. Équipement et antenne',
          code: 'RES-01 / PARC-01',
          child: LayoutBuilder(
            builder: (context, constraints) {
              final twoCols = constraints.maxWidth >= 520;
              final equipmentField = _field(
                'Équipement souhaité',
                CgmaDropdown(
                  value: eq.option,
                  options: [for (final e in _equipments) e.option],
                  onChanged: (v) => setState(() => _equipmentIndex = _equipments.indexWhere((e) => e.option == v)),
                ),
              );
              final antenneField = _field(
                'Antenne provinciale',
                CgmaDropdown(
                  value: _antenne,
                  options: _antenneOptions,
                  onChanged: (v) => setState(() => _antenne = v),
                ),
              );
              final tierField = _field(
                'Catégorie tarifaire (CLI-02)',
                CgmaDropdown(
                  value: _tierOptions[_tierIndex],
                  options: _tierOptions,
                  onChanged: (v) => setState(() => _tierIndex = _tierOptions.indexOf(v)),
                ),
              );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  equipmentField,
                  const SizedBox(height: 16),
                  if (twoCols)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: antenneField),
                        const SizedBox(width: 16),
                        Expanded(child: tierField),
                      ],
                    )
                  else ...[
                    antenneField,
                    const SizedBox(height: 16),
                    tierField,
                  ],
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        _formBlock(
          title: '2. Surface, durée et parcelle',
          code: 'Règle §11 OSM',
          child: LayoutBuilder(
            builder: (context, constraints) {
              final twoCols = constraints.maxWidth >= 520;
              final quantityField = _field(
                eq.unit == 'h' ? 'Durée de location (heures)' : 'Surface à travailler (hectares)',
                Row(
                  children: [
                    _stepperButton(Icons.remove, 'Diminuer', () => _setQuantity(qty - 0.5)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: CgmaInput(
                        controller: _qtyController,
                        hint: eq.unit == 'h' ? '12' : '4,5',
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: _onQtyChanged,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _stepperButton(Icons.add, 'Augmenter', () => _setQuantity(qty + 0.5)),
                  ],
                ),
              );
              final parcelField = _field(
                'Parcelle agricole rattachée',
                CgmaDropdown(
                  value: _parcelle,
                  options: _parcelOptions,
                  icon: Icons.landscape_outlined,
                  onChanged: (v) => setState(() => _parcelle = v),
                ),
              );
              final dateField = _field(
                'Date de début souhaitée',
                CgmaInput(
                  controller: _dateController,
                  hint: 'JJ/MM/AAAA',
                  prefixIcon: Icons.calendar_today_outlined,
                  keyboardType: TextInputType.datetime,
                ),
              );
              final daysField = _field(
                "Durée estimée (jours d'intervention)",
                CgmaInput(
                  controller: _daysController,
                  hint: '2',
                  prefixIcon: Icons.schedule_outlined,
                  keyboardType: TextInputType.number,
                  onChanged: _onDaysChanged,
                ),
              );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (twoCols)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: quantityField),
                        const SizedBox(width: 16),
                        Expanded(child: parcelField),
                      ],
                    )
                  else ...[
                    quantityField,
                    const SizedBox(height: 16),
                    parcelField,
                  ],
                  const SizedBox(height: 16),
                  if (twoCols)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: dateField),
                        const SizedBox(width: 16),
                        Expanded(child: daysField),
                      ],
                    )
                  else ...[
                    dateField,
                    const SizedBox(height: 16),
                    daysField,
                  ],
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        _formBlock(
          title: '3. Accompagnement agent technique',
          code: 'Sécurité RES-08',
          child: LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < 480;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _agentOption(withAgent: true, narrow: narrow),
                  const SizedBox(height: 10),
                  _agentOption(withAgent: false, narrow: narrow),
                ],
              );
            },
          ),
        ),
      ],
    );

    final summary = _summaryCard(
      eq: eq,
      subtitle: subtitle,
      days: days,
      grossOp: grossOp,
      agentCost: agentCost,
      transportCost: transportCost,
      subsidy: subsidy,
      total: total,
    );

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
      activeLabel: 'Demande de devis',
      accountName: 'Coopérative Ntoum Vivriers',
      accountRole: 'Producteur · CLI-06',
      onAccountTap: () => Navigator.of(context).pushReplacementNamed(Routes.profileProducer),
      actions: [
        CgmaButton(
          label: 'Catalogue',
          icon: Icons.arrow_back,
          variant: CgmaButtonVariant.secondary,
          compact: true,
          onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.catalogue, arguments: Routes.producerHome),
        ),
        CgmaButton(
          label: 'Quitter',
          icon: Icons.logout,
          variant: CgmaButtonVariant.secondary,
          compact: true,
          onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(Routes.accessPortal, (route) => false),
        ),
      ],
      banner: const PageBanner(
        leading: BannerEyebrow(
          'Workflow M03 · Estimation transparente & subventionnée',
          icon: Icons.request_quote_outlined,
          tone: CgmaBadgeTone.success,
        ),
        title: 'Demande de devis de location agricole',
        subtitle:
            "Sélectionnez votre équipement, précisez la surface ou la durée et choisissez l'accompagnement terrain. Le montant estimé et la subvention publique sont calculés en direct.",
      ),
      body: ContentSection(
        vertical: 40,
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 1024) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [formColumn, const SizedBox(height: 20), summary],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 7, child: formColumn),
                const SizedBox(width: 24),
                Expanded(flex: 5, child: summary),
              ],
            );
          },
        ),
      ),
      footerLeft: 'Centre Gabonais de Machines Agricoles (CGMA) · Demande de devis M03',
      footerRight: 'Subvention explicite (SUB-01) · Hotline +241 01 76 42 10',
    );
  }

  Widget _formBlock({required String title, required String code, required Widget child}) {
    return CgmaCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 4,
              children: [
                Text(title, style: AppText.titleLg),
                Text(
                  code,
                  style: AppText.monoMd.copyWith(fontSize: 11.5, color: CgmaColors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(padding: const EdgeInsets.all(20), child: child),
        ],
      ),
    );
  }

  Widget _field(String label, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: FieldLabel(label),
        ),
        child,
      ],
    );
  }

  Widget _stepperButton(IconData icon, String tooltip, VoidCallback onPressed) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: CgmaColors.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(CgmaRadius.base),
          side: const BorderSide(color: CgmaColors.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, size: 20, color: CgmaColors.onSurface),
          ),
        ),
      ),
    );
  }

  Widget _agentOption({required bool withAgent, required bool narrow}) {
    final title = withAgent ? 'Avec agent technique terrain' : 'Sans agent (location autonome)';
    final description = withAgent
        ? 'Conduite, checklists et relevés inclus. Sensibilisation sécurité tracée.'
        : 'Exige un certificat CGMA valide (#CGMA-FOR-2026-0418 vérifié).';
    final price = withAgent ? '+12 000 FCFA / jour' : '0 FCFA / jour';
    return CgmaRadioOption(
      selected: _withAgent == withAgent,
      onTap: () => setState(() => _withAgent = withAgent),
      title: title,
      subtitle: narrow ? '$description\n$price' : description,
      trailing: narrow
          ? null
          : Text(
              price,
              style: AppText.labelSm.copyWith(
                color: withAgent ? CgmaColors.primary : CgmaColors.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
    );
  }

  Widget _summaryCard({
    required _Equipment eq,
    required String subtitle,
    required int days,
    required double grossOp,
    required double agentCost,
    required double transportCost,
    required double subsidy,
    required double total,
  }) {
    final agentLabel = _withAgent
        ? 'Agent technique terrain ($days ${days > 1 ? 'jours' : 'jour'})'
        : 'Sans agent technique (certificat requis)';
    return CgmaCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Text('Récapitulatif du devis estimé', style: AppText.titleLg),
                    const CgmaBadge('Estimation en direct', tone: CgmaBadgeTone.secondary),
                  ],
                ),
                const SizedBox(height: 4),
                Text(subtitle, style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant)),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _summaryLine('Coût brut opération (tarif plein)', _fcfa(grossOp)),
                const SizedBox(height: 10),
                _summaryLine(agentLabel, _fcfa(agentCost)),
                const SizedBox(height: 10),
                _summaryLine('Transport / logistique antenne', _fcfa(transportCost)),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: CgmaColors.successContainer,
                    borderRadius: BorderRadius.circular(CgmaRadius.base),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Subvention publique déduite',
                              style: AppText.labelLg.copyWith(color: CgmaColors.onSuccessContainer),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _tierLabels[_tierIndex],
                              style: AppText.labelSm.copyWith(
                                color: CgmaColors.onSuccessContainer,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        subsidy > 0 ? '-${_fcfa(subsidy)}' : '0 FCFA',
                        style: AppText.labelLg.copyWith(
                          color: CgmaColors.onSuccessContainer,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.only(top: 14),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: CgmaColors.outlineVariant)),
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.end,
                    spacing: 12,
                    runSpacing: 6,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Reste à charge producteur', style: AppText.titleMd),
                          const SizedBox(height: 2),
                          Text(
                            'TTC · Paiement Mobile Money ou guichet',
                            style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w400),
                          ),
                        ],
                      ),
                      Text(
                        _fcfa(total),
                        style: AppText.headlineMd.copyWith(
                          color: CgmaColors.primary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: CgmaColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(CgmaRadius.base),
                    border: Border.all(color: CgmaColors.outlineVariant),
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      Text('Caution remboursable (PAI-02)', style: AppText.labelLg),
                      Text(
                        _fcfa(eq.caution),
                        style: AppText.labelLg.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                CgmaButton(
                  label: 'Soumettre la demande de devis',
                  icon: Icons.send_outlined,
                  expand: true,
                  onPressed: _submit,
                ),
                if (_submitted) ...[
                  const SizedBox(height: 12),
                  const CgmaCallout(
                    tone: CgmaBadgeTone.success,
                    icon: Icons.check_circle_outline,
                    child: Text(
                      "Demande enregistrée sous la référence DEV-2026-0148. Le responsable d'antenne vous répondra sous 48 h ouvrées.",
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  'Engagement CGMA : réponse garantie sous 48 h ouvrées (RES-02).',
                  textAlign: TextAlign.center,
                  style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryLine(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(label, style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant)),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: AppText.labelLg.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        ),
      ],
    );
  }
}
