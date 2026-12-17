import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

const _portalLabel = "Portail Responsable d'antenne";
const _topBarText = "CGMA · Portail Responsable d'antenne · Antenne de l'Estuaire (Libreville / Ntoum)";
const _accountName = 'Sylvain Ondo';
const _accountRole = 'Responsable · Estuaire';

const _articleOptions = <String>[
  'PCE-HYD-014 · Filtre hydraulique 90 CV',
  'PCE-LUB-020 · Huile moteur 15W40 (200 L)',
  'PCE-PNE-090 · Pneu agraire 16.9-34',
];

const _movementOptions = <String>[
  'Sortie atelier (OT)',
  'Entrée fournisseur',
];

class _PurchaseLine {
  const _PurchaseLine({
    required this.ref,
    required this.requester,
    required this.designation,
    required this.amount,
    required this.tier,
  });

  final String ref;
  final String requester;
  final String designation;
  final String amount;
  final String tier;
}

const _purchaseLines = <_PurchaseLine>[
  _PurchaseLine(
    ref: 'DA-EST-2026-091',
    requester: 'L. Mboumba · Magasin Ntoum',
    designation: 'Filtres & huile hydraulique Tracteur 90 CV',
    amount: '245 000 FCFA',
    tier: 'Sous seuil',
  ),
  _PurchaseLine(
    ref: 'DA-EST-2026-090',
    requester: 'B. Nzoghe · Atelier Estuaire',
    designation: '4 socs de charrue renforcés + boulonnerie',
    amount: '380 000 FCFA',
    tier: 'Sous seuil',
  ),
  _PurchaseLine(
    ref: 'DA-EST-2026-089',
    requester: 'B. Nzoghe · Atelier Estuaire',
    designation: 'Boîte de transfert Moissonneuse-batteuse',
    amount: '1 250 000 FCFA',
    tier: 'Hors seuil',
  ),
  _PurchaseLine(
    ref: 'DA-EST-2026-088',
    requester: 'OT-2026-118 · Ntoum',
    designation: "Kit d'étanchéité pompe injection",
    amount: '165 000 FCFA',
    tier: 'Sous seuil',
  ),
];

class _StockLine {
  const _StockLine({
    required this.name,
    required this.code,
    required this.available,
    required this.minimum,
    required this.status,
  });

  final String name;
  final String code;
  final String available;
  final String minimum;
  final String status;
}

const _stockLines = <_StockLine>[
  _StockLine(name: 'Filtre hydraulique 90 CV', code: 'PCE-HYD-014', available: '2 unités', minimum: '6', status: 'Critique'),
  _StockLine(name: 'Soc de charrue réversible', code: 'PCE-CHR-004', available: '0 unité', minimum: '8', status: 'Rupture'),
  _StockLine(name: 'Huile moteur 15W40 (200 L)', code: 'PCE-LUB-020', available: '4 fûts', minimum: '2', status: 'Disponible'),
  _StockLine(name: 'Pneu agraire 16.9-34', code: 'PCE-PNE-090', available: '1 unité', minimum: '2', status: 'Critique'),
];

class AchatsStocksScreen extends StatefulWidget {
  const AchatsStocksScreen({super.key});

  @override
  State<AchatsStocksScreen> createState() => _AchatsStocksScreenState();
}

class _AchatsStocksScreenState extends State<AchatsStocksScreen> {
  final _qtyController = TextEditingController(text: '2');
  final _refController = TextEditingController(text: 'OT-2026-118');
  final Map<String, String> _decisions = {
    'DA-EST-2026-091': 'pending',
    'DA-EST-2026-090': 'pending',
    'DA-EST-2026-089': 'pending',
    'DA-EST-2026-088': 'validated',
  };
  int _filter = 0;
  String _article = _articleOptions.first;
  String _movementType = _movementOptions.first;

  @override
  void dispose() {
    _qtyController.dispose();
    _refController.dispose();
    super.dispose();
  }

  void _decide(_PurchaseLine line, String decision) {
    setState(() => _decisions[line.ref] = decision);
    showCgmaMessage(
      context,
      decision == 'validated'
          ? 'Demande ${line.ref} validée (${line.amount}) et transmise au magasin Ntoum.'
          : 'Demande ${line.ref} refusée. Le demandeur a été notifié.',
    );
  }

  void _escalate(_PurchaseLine line) {
    setState(() => _decisions[line.ref] = 'escalated');
    showCgmaMessage(context, 'Demande ${line.ref} (${line.amount}) transmise à la Direction générale pour arbitrage.');
  }

  void _saveMovement() {
    final qty = _qtyController.text.trim();
    final ref = _refController.text.trim();
    if (qty.isEmpty) {
      showCgmaMessage(context, 'Veuillez saisir une quantité valide.');
      return;
    }
    if (ref.isEmpty) {
      showCgmaMessage(context, 'Veuillez renseigner la référence OT ou le bon de livraison.');
      return;
    }
    final articleCode = _article.split(' · ').first;
    if (_movementType == 'Entrée fournisseur') {
      showCgmaMessage(context, 'Entrée fournisseur enregistrée pour $articleCode (BL $ref).');
    } else {
      showCgmaMessage(context, 'Mouvement de stock enregistré et imputé sur $ref.');
    }
  }

  bool _matchesFilter(_PurchaseLine line) {
    switch (_filter) {
      case 1:
        return line.tier == 'Sous seuil';
      case 2:
        return line.tier == 'Hors seuil';
      case 3:
        return (_decisions[line.ref] ?? 'pending') == 'validated';
      default:
        return true;
    }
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
      activeLabel: 'Achats & stocks',
      accountName: _accountName,
      accountRole: _accountRole,
      onAccountTap: () => Navigator.of(context).pushReplacementNamed(Routes.profileManager),
      footerLeft: "Centre Gabonais de Machines Agricoles (CGMA) · Portail Responsable d'antenne",
      footerRight: 'Gouvernance antenne & traçabilité magasin · +241 01 76 42 10',
      banner: banner,
      body: body,
    );
  }

  Widget _buildBanner(bool mobile) {
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CgmaBadge(
          "Magasin Ntoum · 3 pièces sous seuil d'alerte",
          tone: CgmaBadgeTone.warning,
          icon: Icons.inventory_outlined,
        ),
        const SizedBox(height: 14),
        Text(
          "Validation des demandes d'achat et gestion des stocks",
          style: mobile ? AppText.headlineLgMobile : AppText.headlineLg,
        ),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Text(
            "Arbitrez les demandes d'achat sous seuil, escaladez les commandes majeures vers le siège et supervisez les niveaux de stock du magasin provincial.",
            style: AppText.bodyLg.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
        ),
      ],
    );
    final inventory = Text(
      'Inventaire au 17/12/2026',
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
            if (mobile) ...[header, const SizedBox(height: 10), inventory] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: header),
                  const SizedBox(width: 24),
                  inventory,
                ],
              ),
            const SizedBox(height: 24),
            const ResponsiveGrid(
              columns: 4,
              tabletColumns: 2,
              mobileColumns: 1,
              children: [
                KpiCard(
                  label: 'Demandes en attente',
                  value: '3 demandes',
                  footnote: '2 sous seuil · 1 hors seuil',
                  icon: Icons.approval_outlined,
                ),
                KpiCard(
                  label: 'Enveloppe mensuelle',
                  value: '1 420 000 FCFA',
                  footnote: '56,8 % sur 2 500 000 FCFA',
                  icon: Icons.account_balance_outlined,
                  compactValue: true,
                ),
                KpiCard(
                  label: 'Références en stock',
                  value: '148 articles',
                  footnote: 'Valorisation : 18,4 M FCFA',
                  icon: Icons.warehouse_outlined,
                ),
                KpiCard(
                  label: 'Alertes rupture',
                  value: '3 critiques',
                  footnote: '1 rupture totale (Soc charrue)',
                  icon: Icons.report_outlined,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _decisionCell(_PurchaseLine line) {
    final state = _decisions[line.ref] ?? 'pending';
    if (state == 'validated') return statusBadge('Validée');
    if (state == 'refused') return statusBadge('Refusée');
    if (state == 'escalated') return statusBadge('Transmise DG', tone: CgmaBadgeTone.info);
    if (line.tier == 'Hors seuil') {
      return CgmaButton(
        label: 'Transmettre DG',
        variant: CgmaButtonVariant.secondary,
        compact: true,
        onPressed: () => _escalate(line),
      );
    }
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        CgmaButton(label: 'Valider', compact: true, onPressed: () => _decide(line, 'validated')),
        CgmaButton(
          label: 'Refuser',
          variant: CgmaButtonVariant.secondary,
          compact: true,
          onPressed: () => _decide(line, 'refused'),
        ),
      ],
    );
  }

  Widget _purchaseSection() {
    final list = _purchaseLines.where(_matchesFilter).toList();
    return ContentSection(
      vertical: 40,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: "Demandes d'achat à valider",
            subtitle:
                'Les demandes ≤ 500 000 FCFA sont validées directement par l\'antenne ; les montants supérieurs sont transmis à la Direction générale.',
            trailing: FilterPills(
              labels: const ['Toutes (4)', 'Sous seuil (≤ 500k)', 'Hors seuil', 'Validées'],
              initialIndex: _filter,
              onChanged: (i) => setState(() => _filter = i),
            ),
          ),
          const SizedBox(height: 20),
          if (list.isEmpty)
            const OutlineBox(child: Text("Aucune demande d'achat ne correspond à ce filtre."))
          else
            CgmaTable(
              headers: const ['Référence', 'Demandeur & Service', 'Désignation', 'Montant TTC', 'Palier', 'Décision'],
              flex: const [3, 3, 4, 2, 2, 3],
              minWidth: 1160,
              rows: [
                for (final line in list)
                  [
                    Text(line.ref, style: AppText.monoMd.copyWith(fontWeight: FontWeight.w600)),
                    Text(line.requester, style: AppText.bodyMd),
                    Text(line.designation, style: AppText.bodyMd),
                    Text(line.amount, style: AppText.monoMd.copyWith(fontWeight: FontWeight.w600)),
                    CgmaBadge(
                      line.tier,
                      tone: line.tier == 'Hors seuil' ? CgmaBadgeTone.warning : CgmaBadgeTone.neutral,
                    ),
                    _decisionCell(line),
                  ],
              ],
            ),
        ],
      ),
    );
  }

  Widget _stocksColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(
          title: 'État des stocks magasin',
          trailing: CgmaBadge('Magasin central Ntoum', tone: CgmaBadgeTone.outline, icon: Icons.warehouse_outlined),
        ),
        const SizedBox(height: 16),
        CgmaTable(
          headers: const ['Code & Pièce', 'Disponible', 'Seuil min.', 'Statut'],
          flex: const [4, 2, 2, 2],
          minWidth: 560,
          rows: [
            for (final item in _stockLines)
              [
                cellStack(item.name, secondary: item.code),
                Text(item.available, style: AppText.monoMd.copyWith(fontWeight: FontWeight.w600)),
                Text(item.minimum, style: AppText.monoMd.copyWith(color: CgmaColors.onSurfaceVariant)),
                statusBadge(item.status),
              ],
          ],
        ),
      ],
    );
  }

  Widget _movementCard() {
    return CgmaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Enregistrer un mouvement de stock', style: AppText.titleLg),
          const SizedBox(height: 6),
          Text(
            'Imputez chaque sortie de pièce à un ordre de travail (OT) ou validez une réception fournisseur.',
            style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
          const SizedBox(height: 18),
          const FieldLabel('Article / Référence'),
          const SizedBox(height: 6),
          CgmaDropdown(
            value: _article,
            options: _articleOptions,
            onChanged: (v) => setState(() => _article = v),
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final typeField = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const FieldLabel('Type de mouvement'),
                  const SizedBox(height: 6),
                  CgmaDropdown(
                    value: _movementType,
                    options: _movementOptions,
                    onChanged: (v) => setState(() => _movementType = v),
                  ),
                ],
              );
              final qtyField = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const FieldLabel('Quantité'),
                  const SizedBox(height: 6),
                  CgmaInput(controller: _qtyController, keyboardType: TextInputType.number),
                ],
              );
              if (constraints.maxWidth < 400) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [typeField, const SizedBox(height: 14), qtyField],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: typeField),
                  const SizedBox(width: 12),
                  Expanded(flex: 2, child: qtyField),
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          const FieldLabel('Référence OT ou Bon de livraison'),
          const SizedBox(height: 6),
          CgmaInput(controller: _refController),
          const SizedBox(height: 18),
          CgmaButton(
            label: 'Valider le mouvement',
            icon: Icons.swap_horiz,
            expand: true,
            onPressed: _saveMovement,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mobile = isMobileWidth(context);
    final desktop = isDesktopWidth(context);
    return _scaffold(
      banner: _buildBanner(mobile),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _purchaseSection(),
          ContentSection(
            background: CgmaColors.surfaceContainerLow,
            topBorder: true,
            vertical: 40,
            child: desktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 7, child: _stocksColumn()),
                      const SizedBox(width: 24),
                      Expanded(flex: 5, child: _movementCard()),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _stocksColumn(),
                      const SizedBox(height: 32),
                      _movementCard(),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
