import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

const _provinces = <String>[
  'Estuaire',
  'Woleu-Ntem',
  'Ngounié',
  'Haut-Ogooué',
  'Moyen-Ogooué',
  'Nyanga',
  'Ogooué-Ivindo',
  'Ogooué-Lolo',
  'Ogooué-Maritime',
];

String _groupDigits(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

String _fcfa(int value) => '${_groupDigits(value)} FCFA';

CgmaBadgeTone _partTone(String status) {
  switch (status) {
    case 'Rupture':
      return CgmaBadgeTone.danger;
    case 'Critique':
      return CgmaBadgeTone.warning;
    default:
      return CgmaBadgeTone.success;
  }
}

IconData _partIcon(String status) {
  switch (status) {
    case 'Rupture':
      return Icons.remove_shopping_cart_outlined;
    case 'Critique':
      return Icons.warning_amber_rounded;
    default:
      return Icons.check_circle_outline;
  }
}

class _Supplier {
  _Supplier({
    required this.code,
    required this.name,
    required this.contact,
    required this.province,
    required this.lead,
    required this.status,
  });

  final String code;
  String name;
  String contact;
  String province;
  String lead;
  String status;
}

class _Part {
  _Part({
    required this.code,
    required this.name,
    required this.supplier,
    required this.price,
    required this.stock,
    required this.threshold,
  });

  final String code;
  String name;
  String supplier;
  int price;
  int stock;
  int threshold;

  String get status {
    if (stock <= 0) return 'Rupture';
    if (stock < threshold) return 'Critique';
    return 'Disponible';
  }

  String get priceLabel => _fcfa(price);
}

class AdminFournisseursScreen extends StatefulWidget {
  const AdminFournisseursScreen({super.key});

  @override
  State<AdminFournisseursScreen> createState() => _AdminFournisseursScreenState();
}

class _AdminFournisseursScreenState extends State<AdminFournisseursScreen> {
  final TextEditingController _partSearchController = TextEditingController();

  final List<_Supplier> _suppliers = [
    _Supplier(
      code: 'FRN-001',
      name: 'Gabon Agro Parts',
      contact: 'S. Ondo · +241 06 11 22 33',
      province: 'Estuaire',
      lead: '4 j',
      status: 'Agréé',
    ),
    _Supplier(
      code: 'FRN-002',
      name: 'Olam Équipements',
      contact: 'M. Boussougou · achats@olam-eq.ga',
      province: 'Woleu-Ntem',
      lead: '7 j',
      status: 'Agréé',
    ),
    _Supplier(
      code: 'FRN-003',
      name: 'CIM Gabon',
      contact: 'P. Mavoungou · +241 05 44 88 12',
      province: 'Haut-Ogooué',
      lead: '10 j',
      status: 'Agréé',
    ),
    _Supplier(
      code: 'FRN-004',
      name: 'Méca Services Mouila',
      contact: 'J. Nguema · mouila@mecaservices.ga',
      province: 'Ngounié',
      lead: '5 j',
      status: 'Agréé',
    ),
    _Supplier(
      code: 'FRN-005',
      name: 'Agri Pièces Lolo',
      contact: 'E. Koumba · +241 07 90 12 40',
      province: 'Ogooué-Lolo',
      lead: '12 j',
      status: 'Suspendu',
    ),
    _Supplier(
      code: 'FRN-006',
      name: 'Estuaire Machines Services',
      contact: 'A. Mba · contact@ems.ga',
      province: 'Estuaire',
      lead: '3 j',
      status: 'Agréé',
    ),
  ];

  final List<_Part> _parts = [
    _Part(
      code: 'PCE-HYD-014',
      name: 'Filtre hydraulique 90 CV',
      supplier: 'Gabon Agro Parts',
      price: 85000,
      stock: 2,
      threshold: 6,
    ),
    _Part(
      code: 'PCE-CHR-004',
      name: 'Soc de charrue réversible',
      supplier: 'CIM Gabon',
      price: 210000,
      stock: 0,
      threshold: 8,
    ),
    _Part(
      code: 'PCE-LUB-020',
      name: 'Huile moteur 15W40 (200 L)',
      supplier: 'Estuaire Machines Services',
      price: 450000,
      stock: 4,
      threshold: 2,
    ),
    _Part(
      code: 'PCE-PNE-090',
      name: 'Pneu agraire 16.9-34',
      supplier: 'Olam Équipements',
      price: 620000,
      stock: 1,
      threshold: 2,
    ),
    _Part(
      code: 'PCE-INJ-012',
      name: 'Kit étanchéité pompe',
      supplier: 'Méca Services Mouila',
      price: 96000,
      stock: 5,
      threshold: 3,
    ),
    _Part(
      code: 'PCE-FIL-008',
      name: 'Filtre gazole primaire',
      supplier: 'Gabon Agro Parts',
      price: 28000,
      stock: 12,
      threshold: 5,
    ),
  ];

  String _partQuery = '';

  @override
  void dispose() {
    _partSearchController.dispose();
    super.dispose();
  }

  List<_Part> get _filteredParts {
    final query = _partQuery.trim().toLowerCase();
    if (query.isEmpty) return _parts;
    return _parts
        .where(
          (part) =>
              part.code.toLowerCase().contains(query) ||
              part.name.toLowerCase().contains(query) ||
              part.supplier.toLowerCase().contains(query),
        )
        .toList();
  }

  String _nextSupplierCode() {
    var max = 0;
    for (final supplier in _suppliers) {
      final value = int.tryParse(supplier.code.split('-').last) ?? 0;
      if (value > max) max = value;
    }
    return 'FRN-${(max + 1).toString().padLeft(3, '0')}';
  }

  String _nextPartCode() {
    var max = 0;
    for (final part in _parts) {
      final value = int.tryParse(part.code.split('-').last) ?? 0;
      if (value > max) max = value;
    }
    return 'PCE-GEN-${(max + 1).toString().padLeft(3, '0')}';
  }

  Future<void> _openSupplierDialog({_Supplier? supplier}) async {
    final result = await showDialog<_Supplier>(
      context: context,
      builder: (dialogContext) => _SupplierFormDialog(
        supplier: supplier,
        nextCode: _nextSupplierCode(),
      ),
    );
    if (!mounted || result == null) return;
    setState(() {
      if (supplier == null) {
        _suppliers.add(result);
      } else {
        final index = _suppliers.indexOf(supplier);
        if (index >= 0) _suppliers[index] = result;
      }
    });
    showCgmaMessage(
      context,
      supplier == null
          ? 'Fournisseur ${result.name} ajouté au référentiel.'
          : 'Fournisseur ${result.name} mis à jour.',
    );
  }

  Future<void> _openPartDialog({_Part? part}) async {
    final result = await showDialog<_Part>(
      context: context,
      builder: (dialogContext) => _PartFormDialog(
        part: part,
        nextCode: _nextPartCode(),
        supplierNames: [for (final supplier in _suppliers) supplier.name],
      ),
    );
    if (!mounted || result == null) return;
    setState(() {
      if (part == null) {
        _parts.add(result);
      } else {
        final index = _parts.indexOf(part);
        if (index >= 0) _parts[index] = result;
      }
    });
    showCgmaMessage(
      context,
      part == null ? 'Pièce ${result.code} ajoutée au catalogue.' : 'Pièce ${result.code} mise à jour.',
    );
  }

  void _toggleSupplier(_Supplier supplier) {
    final suspend = supplier.status == 'Agréé';
    setState(() => supplier.status = suspend ? 'Suspendu' : 'Agréé');
    showCgmaMessage(
      context,
      suspend
          ? '${supplier.name} suspendu du référentiel achats.'
          : '${supplier.name} réactivé dans le référentiel achats.',
    );
  }

  void _restock(_Part part) {
    setState(() => part.stock += 10);
    showCgmaMessage(
      context,
      '${part.code} : +10 unités réceptionnées · stock ${part.stock}.',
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
        PortalNavItem(label: 'Fournisseurs & pièces', route: Routes.adminFournisseurs, icon: Icons.local_shipping_outlined),
      ],
      activeLabel: 'Fournisseurs & pièces',
      accountName: 'K. Mbourou',
      accountRole: 'Admin Système · NOC Siège',
      onAccountTap: () => Navigator.of(context).pushReplacementNamed(Routes.profileAdmin),
      footerLeft: 'CGMA — Centre Gabonais de Machinisme Agricole · Administration Système',
      footerRight: 'Fournisseurs & pièces · Backoffice métier · Libreville, Gabon',
      banner: PageBanner(
        leading: const BannerEyebrow(
          'Achats & approvisionnement · Référentiel unique',
          icon: Icons.local_shipping_outlined,
          tone: CgmaBadgeTone.neutral,
        ),
        title: 'Fournisseurs & pièces détachées',
        subtitle:
            'Référentiel des fournisseurs agréés, catalogue des pièces de rechange et seuils de réapprovisionnement du magasin CGMA.',
        trailing: CgmaButton(
          label: 'Ajouter un fournisseur',
          icon: Icons.add_business_outlined,
          onPressed: () => _openSupplierDialog(),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildKpis(),
          ContentSection(
            vertical: 48,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSuppliers(),
                const SizedBox(height: 48),
                _buildParts(),
                const SizedBox(height: 24),
                const CgmaCallout(
                  icon: Icons.verified_user_outlined,
                  tone: CgmaBadgeTone.info,
                  title: 'Séparation des tâches §4.4',
                  child: Text(
                    'Les bons de commande fournisseurs restent soumis à la règle §4.4 : demandeur ≠ approbateur ≠ réceptionnaire magasin. Toute suspension de fournisseur est journalisée dans l\'audit.',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpis() {
    return ContentSection(
      background: CgmaColors.surfaceContainerLow,
      bottomBorder: true,
      vertical: 40,
      child: const ResponsiveGrid(
        columns: 4,
        tabletColumns: 2,
        mobileColumns: 1,
        spacing: 16,
        runSpacing: 16,
        children: [
          KpiCard(
            label: 'Fournisseurs agréés',
            footnote: 'Référentiel achats CGMA',
            value: '6',
            icon: Icons.storefront_outlined,
            compactValue: true,
          ),
          KpiCard(
            label: 'Références pièces',
            footnote: 'Magasin central + antennes',
            value: '24',
            icon: Icons.inventory_2_outlined,
            compactValue: true,
          ),
          KpiCard(
            label: 'Pièces en rupture',
            footnote: 'Sous le seuil mini',
            value: '3',
            icon: Icons.warning_amber_outlined,
            valueColor: CgmaColors.error,
            compactValue: true,
          ),
          KpiCard(
            label: 'Fournisseurs suspendus',
            footnote: 'Accès achats bloqué',
            value: '1',
            icon: Icons.block_outlined,
            valueColor: CgmaColors.warning,
            compactValue: true,
          ),
        ],
      ),
    );
  }

  Widget _sectionHeading({required String title, required String subtitle, Widget? trailing}) {
    final text = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppText.headlineMd),
          const SizedBox(height: 4),
          Text(subtitle, style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant)),
        ],
      ),
    );
    if (trailing == null) return text;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: 16,
      runSpacing: 10,
      children: [text, trailing],
    );
  }

  Widget _buildSuppliers() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionHeading(
          title: 'Fournisseurs agréés (${_suppliers.length})',
          subtitle:
              'Partenaires pièces détachées et consommables, délais contractuels et statut d\'accès au circuit d\'achat.',
          trailing: CgmaButton(
            label: 'Ajouter un fournisseur',
            icon: Icons.add_business_outlined,
            variant: CgmaButtonVariant.secondary,
            compact: true,
            onPressed: () => _openSupplierDialog(),
          ),
        ),
        const SizedBox(height: 16),
        CgmaTable(
          headers: const ['Fournisseur & code', 'Contact', 'Province', 'Délai moyen', 'Statut', 'Actions'],
          flex: const [4, 4, 2, 2, 2, 3],
          minWidth: 980,
          rows: [for (final supplier in _suppliers) _supplierRow(supplier)],
        ),
      ],
    );
  }

  List<Widget> _supplierRow(_Supplier supplier) {
    return [
      cellStack(supplier.name, secondary: supplier.code),
      Text(supplier.contact, style: AppText.bodyMd),
      Text(supplier.province, style: AppText.labelLg),
      Text(supplier.lead, style: AppText.monoMd),
      CgmaBadge(
        supplier.status,
        tone: supplier.status == 'Agréé' ? CgmaBadgeTone.success : CgmaBadgeTone.danger,
        icon: supplier.status == 'Agréé' ? Icons.verified_outlined : Icons.block_outlined,
      ),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          CgmaButton(
            label: 'Modifier',
            variant: CgmaButtonVariant.text,
            compact: true,
            onPressed: () => _openSupplierDialog(supplier: supplier),
          ),
          CgmaButton(
            label: supplier.status == 'Agréé' ? 'Suspendre' : 'Réactiver',
            variant: supplier.status == 'Agréé' ? CgmaButtonVariant.danger : CgmaButtonVariant.secondary,
            compact: true,
            onPressed: () => _toggleSupplier(supplier),
          ),
        ],
      ),
    ];
  }

  Widget _buildParts() {
    final parts = _filteredParts;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionHeading(
          title: 'Catalogue des pièces détachées (${_parts.length})',
          subtitle:
              'Références magasin, prix unitaires, seuils mini et alertes de réapprovisionnement du magasin central CGMA.',
          trailing: CgmaButton(
            label: 'Ajouter une pièce',
            icon: Icons.add,
            compact: true,
            onPressed: () => _openPartDialog(),
          ),
        ),
        const SizedBox(height: 16),
        CgmaInput(
          controller: _partSearchController,
          hint: 'Rechercher une pièce, un code ou un fournisseur…',
          prefixIcon: Icons.search,
          onChanged: (value) => setState(() => _partQuery = value),
        ),
        const SizedBox(height: 12),
        if (parts.isEmpty)
          OutlineBox(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const Icon(Icons.search_off, color: CgmaColors.onSurfaceVariant),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Aucune pièce ne correspond à cette recherche.',
                    style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          )
        else
          CgmaTable(
            headers: const [
              'Code',
              'Désignation',
              'Fournisseur',
              'Prix unitaire',
              'Stock',
              'Seuil mini',
              'Statut',
              'Actions',
            ],
            flex: const [2, 5, 4, 2, 2, 2, 2, 4],
            minWidth: 1240,
            rows: [for (final part in parts) _partRow(part)],
          ),
      ],
    );
  }

  List<Widget> _partRow(_Part part) {
    final low = part.stock < part.threshold;
    return [
      Text(part.code, style: AppText.monoMd),
      Text(part.name, style: AppText.labelLg),
      Text(part.supplier, style: AppText.bodyMd),
      Text(part.priceLabel, style: AppText.monoMd),
      Text(
        part.stock.toString(),
        style: AppText.monoMd.copyWith(
          color: low ? CgmaColors.error : CgmaColors.onSurface,
          fontWeight: low ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      Text(
        part.threshold.toString(),
        style: AppText.monoMd.copyWith(color: CgmaColors.onSurfaceVariant),
      ),
      CgmaBadge(part.status, tone: _partTone(part.status), icon: _partIcon(part.status)),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          CgmaButton(
            label: 'Réapprovisionner',
            icon: Icons.add_box_outlined,
            variant: CgmaButtonVariant.secondary,
            compact: true,
            onPressed: () => _restock(part),
          ),
          CgmaButton(
            label: 'Modifier',
            variant: CgmaButtonVariant.text,
            compact: true,
            onPressed: () => _openPartDialog(part: part),
          ),
        ],
      ),
    ];
  }
}

class _SupplierFormDialog extends StatefulWidget {
  const _SupplierFormDialog({this.supplier, required this.nextCode});

  final _Supplier? supplier;
  final String nextCode;

  @override
  State<_SupplierFormDialog> createState() => _SupplierFormDialogState();
}

class _SupplierFormDialogState extends State<_SupplierFormDialog> {
  late final TextEditingController _codeController;
  late final TextEditingController _nameController;
  late final TextEditingController _contactController;
  late final TextEditingController _leadController;

  late String _province;
  late String _status;
  String? _error;

  bool get _isEdit => widget.supplier != null;

  @override
  void initState() {
    super.initState();
    final supplier = widget.supplier;
    _province = supplier?.province ?? _provinces.first;
    _status = supplier?.status ?? 'Agréé';
    _codeController = TextEditingController(text: supplier?.code ?? widget.nextCode);
    _nameController = TextEditingController(text: supplier?.name ?? '');
    _contactController = TextEditingController(text: supplier?.contact ?? '');
    _leadController = TextEditingController(
      text: supplier == null ? '7' : supplier.lead.replaceAll(' j', ''),
    );
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _contactController.dispose();
    _leadController.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'La raison sociale du fournisseur est obligatoire.');
      return;
    }
    final contact = _contactController.text.trim();
    final days = int.tryParse(_leadController.text.trim()) ?? 7;
    final result = _Supplier(
      code: widget.supplier?.code ?? widget.nextCode,
      name: name,
      contact: contact.isEmpty ? 'Contact à compléter' : contact,
      province: _province,
      lead: '${days <= 0 ? 7 : days} j',
      status: _status,
    );
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.86;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: CgmaColors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(CgmaRadius.md)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 560, maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 14),
              child: Row(
                children: [
                  IconTile(_isEdit ? Icons.edit_outlined : Icons.add_business_outlined, size: 38),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_isEdit ? 'Modifier un fournisseur' : 'Ajouter un fournisseur', style: AppText.titleLg),
                        Text(
                          _isEdit ? widget.supplier!.code : 'Code fournisseur généré automatiquement',
                          style: AppText.labelSm.copyWith(
                            color: CgmaColors.onSurfaceVariant,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Fermer',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _field(
                      'Code fournisseur',
                      CgmaInput(
                        controller: _codeController,
                        readOnly: true,
                        prefixIcon: Icons.tag,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _field(
                      'Raison sociale',
                      CgmaInput(controller: _nameController, hint: 'Ex. Gabon Agro Parts'),
                    ),
                    const SizedBox(height: 14),
                    _field(
                      'Contact (nom · téléphone ou courriel)',
                      CgmaInput(controller: _contactController, hint: 'Ex. S. Ondo · +241 06 11 22 33'),
                    ),
                    const SizedBox(height: 14),
                    _FieldColumns(
                      children: [
                        _field(
                          'Province',
                          CgmaDropdown(
                            value: _province,
                            options: _provinces,
                            onChanged: (value) => setState(() => _province = value),
                          ),
                        ),
                        _field(
                          'Statut',
                          CgmaDropdown(
                            value: _status,
                            options: const ['Agréé', 'Suspendu'],
                            onChanged: (value) => setState(() => _status = value),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _field(
                      'Délai moyen de livraison (jours)',
                      CgmaInput(
                        controller: _leadController,
                        hint: '7',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 14),
                      CgmaCallout(
                        icon: Icons.error_outline,
                        tone: CgmaBadgeTone.danger,
                        child: Text(_error!),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 10,
                runSpacing: 8,
                children: [
                  CgmaButton(
                    label: 'Annuler',
                    variant: CgmaButtonVariant.text,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  CgmaButton(
                    label: _isEdit ? 'Enregistrer les modifications' : 'Ajouter le fournisseur',
                    icon: Icons.save_outlined,
                    onPressed: _save,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(String label, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: AppText.labelSm),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

class _PartFormDialog extends StatefulWidget {
  const _PartFormDialog({this.part, required this.nextCode, required this.supplierNames});

  final _Part? part;
  final String nextCode;
  final List<String> supplierNames;

  @override
  State<_PartFormDialog> createState() => _PartFormDialogState();
}

class _PartFormDialogState extends State<_PartFormDialog> {
  late final TextEditingController _codeController;
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;
  late final TextEditingController _thresholdController;

  late String _supplier;
  String? _error;

  bool get _isEdit => widget.part != null;

  @override
  void initState() {
    super.initState();
    final part = widget.part;
    _supplier = part?.supplier ??
        (widget.supplierNames.isEmpty ? 'Aucun fournisseur' : widget.supplierNames.first);
    _codeController = TextEditingController(text: part?.code ?? widget.nextCode);
    _nameController = TextEditingController(text: part?.name ?? '');
    _priceController = TextEditingController(text: part?.price.toString() ?? '');
    _stockController = TextEditingController(text: part?.stock.toString() ?? '0');
    _thresholdController = TextEditingController(text: part?.threshold.toString() ?? '0');
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _thresholdController.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    final price = int.tryParse(_priceController.text.trim().replaceAll(' ', ''));
    if (name.isEmpty) {
      setState(() => _error = 'La désignation de la pièce est obligatoire.');
      return;
    }
    if (price == null || price <= 0) {
      setState(() => _error = 'Le prix unitaire doit être un montant supérieur à 0 FCFA.');
      return;
    }
    final result = _Part(
      code: widget.part?.code ?? widget.nextCode,
      name: name,
      supplier: _supplier,
      price: price,
      stock: int.tryParse(_stockController.text.trim()) ?? 0,
      threshold: int.tryParse(_thresholdController.text.trim()) ?? 0,
    );
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.86;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: CgmaColors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(CgmaRadius.md)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 560, maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 14),
              child: Row(
                children: [
                  IconTile(_isEdit ? Icons.edit_outlined : Icons.add, size: 38),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_isEdit ? 'Modifier une pièce' : 'Ajouter une pièce', style: AppText.titleLg),
                        Text(
                          _isEdit ? widget.part!.code : 'Code pièce généré automatiquement',
                          style: AppText.labelSm.copyWith(
                            color: CgmaColors.onSurfaceVariant,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Fermer',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _field(
                      'Code pièce',
                      CgmaInput(
                        controller: _codeController,
                        readOnly: true,
                        prefixIcon: Icons.tag,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _field(
                      'Désignation',
                      CgmaInput(controller: _nameController, hint: 'Ex. Filtre hydraulique 90 CV'),
                    ),
                    const SizedBox(height: 14),
                    _field(
                      'Fournisseur',
                      CgmaDropdown(
                        value: _supplier,
                        options: widget.supplierNames,
                        onChanged: (value) => setState(() => _supplier = value),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _field(
                      'Prix unitaire (FCFA)',
                      CgmaInput(
                        controller: _priceController,
                        hint: '85000',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _FieldColumns(
                      children: [
                        _field(
                          'Stock disponible',
                          CgmaInput(
                            controller: _stockController,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        _field(
                          'Seuil mini',
                          CgmaInput(
                            controller: _thresholdController,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 14),
                      CgmaCallout(
                        icon: Icons.error_outline,
                        tone: CgmaBadgeTone.danger,
                        child: Text(_error!),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 10,
                runSpacing: 8,
                children: [
                  CgmaButton(
                    label: 'Annuler',
                    variant: CgmaButtonVariant.text,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  CgmaButton(
                    label: _isEdit ? 'Enregistrer les modifications' : 'Ajouter la pièce',
                    icon: Icons.save_outlined,
                    onPressed: _save,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(String label, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: AppText.labelSm),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

/// Two-column field layout that stacks below 420px.
class _FieldColumns extends StatelessWidget {
  const _FieldColumns({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 420) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(height: 14),
                children[i],
              ],
            ],
          );
        }
        final itemWidth = (constraints.maxWidth - 16) / 2;
        return Wrap(
          spacing: 16,
          runSpacing: 14,
          children: [
            for (final child in children) SizedBox(width: itemWidth, child: child),
          ],
        );
      },
    );
  }
}
