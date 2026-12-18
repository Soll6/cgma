import 'package:flutter/material.dart';

import '../data/parc.dart';
import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

const _machineImages = <String>[
  'node_8506726949252215900__img1.jpg',
  'node_8506726949252215900__img2.jpg',
  'node_8506726949252215900__img3.jpg',
  'node_8506726949252215900__img4.jpg',
  'node_8506726949252215900__img5.jpg',
  'node_8506726949252215900__img6.jpg',
];

const _imageLabels = <String>[
  'Visuel 1',
  'Visuel 2',
  'Visuel 3',
  'Visuel 4',
  'Visuel 5',
  'Visuel 6',
];

final _provinceOptions = <String>['Toutes les antennes (9)', ...parcProvinces.keys];
final _statusOptions = <String>['Tous les statuts', ...parcStatuses];

String _groupDigits(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

CgmaBadgeTone _statusTone(String status) {
  switch (status) {
    case 'Disponible':
      return CgmaBadgeTone.success;
    case 'En mission':
      return CgmaBadgeTone.warning;
    case 'Maintenance':
      return CgmaBadgeTone.danger;
    default:
      return CgmaBadgeTone.neutral;
  }
}

IconData _statusIcon(String status) {
  switch (status) {
    case 'Disponible':
      return Icons.check_circle_outline;
    case 'En mission':
      return Icons.local_shipping_outlined;
    case 'Maintenance':
      return Icons.build_outlined;
    default:
      return Icons.archive_outlined;
  }
}

CgmaBadgeTone _ownerTone(String owner) {
  switch (owner) {
    case 'État':
      return CgmaBadgeTone.primary;
    case 'Coopérative':
      return CgmaBadgeTone.teal;
    case 'CGMA':
      return CgmaBadgeTone.info;
    default:
      return CgmaBadgeTone.neutral;
  }
}

class AdminParcScreen extends StatefulWidget {
  const AdminParcScreen({super.key});

  @override
  State<AdminParcScreen> createState() => _AdminParcScreenState();
}

class _AdminParcScreenState extends State<AdminParcScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _search = '';
  String _province = _provinceOptions.first;
  String _status = _statusOptions.first;
  int _category = 0;
  int _pillsEpoch = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ParcMachine> get _filtered {
    final query = _search.trim().toLowerCase();
    return ParcCatalog.instance.machines.where((machine) {
      if (_category > 0 && machine.category != parcCategories[_category - 1]) return false;
      if (!_province.startsWith('Toutes') && machine.province != _province) return false;
      if (_status != _statusOptions.first && machine.status != _status) return false;
      if (query.isEmpty) return true;
      return machine.code.toLowerCase().contains(query) ||
          machine.name.toLowerCase().contains(query) ||
          machine.province.toLowerCase().contains(query);
    }).toList();
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _search = '';
      _province = _provinceOptions.first;
      _status = _statusOptions.first;
      _category = 0;
      _pillsEpoch++;
    });
  }

  void _changeStatus(ParcMachine machine, String status) {
    ParcCatalog.instance.setStatus(machine.code, status);
    setState(() {});
    showCgmaMessage(context, '${machine.name} : statut « $status ».');
  }

  void _showQr(ParcMachine machine) {
    showCgmaMessage(context, 'Fiche QR « ${machine.code} » régénérée · ${machine.name}.');
  }

  void _generateAllQr() {
    final total = ParcCatalog.instance.machines.length;
    showCgmaMessage(context, 'Lot de $total fiches QR généré · PDF prêt pour impression 10 × 10 cm.');
  }

  Future<void> _openMachineDialog({ParcMachine? machine}) async {
    final message = await showDialog<String>(
      context: context,
      builder: (dialogContext) => _MachineFormDialog(machine: machine),
    );
    if (!mounted || message == null) return;
    setState(() {});
    showCgmaMessage(context, message);
  }

  Future<void> _deleteMachine(ParcMachine machine) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: CgmaColors.surfaceContainerLowest,
        title: const Text('Supprimer la machine ?'),
        content: Text(
          '${machine.name} (${machine.code}) sera retirée du parc et du catalogue public. Cette action est irréversible.',
        ),
        actions: [
          CgmaButton(
            label: 'Annuler',
            variant: CgmaButtonVariant.text,
            compact: true,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          CgmaButton(
            label: 'Supprimer',
            icon: Icons.delete_outline,
            variant: CgmaButtonVariant.danger,
            compact: true,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    ParcCatalog.instance.remove(machine.code);
    setState(() {});
    showCgmaMessage(context, 'Machine ${machine.code} supprimée du parc.');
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
        PortalNavItem(label: 'Parc & catalogue', route: Routes.adminParc, icon: Icons.agriculture_outlined),
      ],
      activeLabel: 'Parc & catalogue',
      accountName: 'K. Mbourou',
      accountRole: 'Admin Système · NOC Siège',
      onAccountTap: () => Navigator.of(context).pushReplacementNamed(Routes.profileAdmin),
      footerLeft: 'CGMA — Centre Gabonais de Machinisme Agricole · Administration Système',
      footerRight: 'Parc & catalogue · Backoffice métier · Libreville, Gabon',
      banner: PageBanner(
        leading: const BannerEyebrow(
          'Inventaire M01 · Fiches QR vérifiées',
          icon: Icons.agriculture_outlined,
          tone: CgmaBadgeTone.success,
        ),
        title: 'Parc & catalogue machines',
        subtitle:
            'Gestion du parc national : ajout, modification, statut de disponibilité et fiches QR des machines publiées dans le catalogue public.',
        trailing: CgmaButton(
          label: 'Ajouter une machine',
          icon: Icons.add,
          onPressed: () => _openMachineDialog(),
        ),
      ),
      body: ListenableBuilder(
        listenable: ParcCatalog.instance,
        builder: (context, child) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildKpis(),
            _buildWorkspace(),
          ],
        ),
      ),
    );
  }

  Widget _buildKpis() {
    final catalog = ParcCatalog.instance;
    int count(String status) => catalog.machines.where((machine) => machine.status == status).length;
    return ContentSection(
      background: CgmaColors.surfaceContainerLow,
      bottomBorder: true,
      vertical: 40,
      child: ResponsiveGrid(
        columns: 5,
        tabletColumns: 3,
        mobileColumns: 1,
        spacing: 16,
        runSpacing: 16,
        children: [
          KpiCard(
            label: 'Machines au parc',
            footnote: 'Inventaire M01 · 9 antennes',
            value: catalog.machines.length.toString(),
            icon: Icons.agriculture_outlined,
            compactValue: true,
          ),
          KpiCard(
            label: 'Disponibles',
            footnote: 'Publiées au catalogue',
            value: catalog.availableCount.toString(),
            icon: Icons.check_circle_outline,
            valueColor: CgmaColors.success,
            compactValue: true,
          ),
          KpiCard(
            label: 'En mission',
            footnote: 'Affectées aux antennes',
            value: count('En mission').toString(),
            icon: Icons.local_shipping_outlined,
            valueColor: CgmaColors.warning,
            compactValue: true,
          ),
          KpiCard(
            label: 'En maintenance',
            footnote: 'GMAO · OT ouverts',
            value: count('Maintenance').toString(),
            icon: Icons.build_outlined,
            valueColor: CgmaColors.error,
            compactValue: true,
          ),
          KpiCard(
            label: 'Réformées',
            footnote: 'Hors service',
            value: count('Réformée').toString(),
            icon: Icons.archive_outlined,
            compactValue: true,
          ),
        ],
      ),
    );
  }

  Widget _buildWorkspace() {
    return ContentSection(
      vertical: 48,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionHeading(
            title: 'Inventaire du parc & publication catalogue',
            subtitle:
                'Chaque fiche machine alimente le catalogue public, les fiches QR et les demandes de devis des producteurs.',
            trailing: CgmaButton(
              label: 'Générer les fiches QR du parc',
              icon: Icons.qr_code_2,
              variant: CgmaButtonVariant.secondary,
              compact: true,
              onPressed: _generateAllQr,
            ),
          ),
          const SizedBox(height: 18),
          _buildFilters(),
          const SizedBox(height: 16),
          _buildTable(),
          const SizedBox(height: 20),
          const CgmaCallout(
            icon: Icons.sync_alt,
            tone: CgmaBadgeTone.info,
            title: 'Catalogue public synchronisé',
            child: Text(
              'Toute modification (ajout, tarif, statut, suppression) est immédiatement répercutée sur le catalogue public et les fiches QR des machines publiées.',
            ),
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

  Widget _labeled(String label, Widget field) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: AppText.labelSm),
        const SizedBox(height: 6),
        field,
      ],
    );
  }

  Widget _buildFilters() {
    final catalog = ParcCatalog.instance;
    final search = _labeled(
      'Rechercher (code, modèle, province)',
      CgmaInput(
        controller: _searchController,
        hint: 'Ex. CGMA-EST-014, Massey, Estuaire…',
        prefixIcon: Icons.search,
        onChanged: (value) => setState(() => _search = value),
      ),
    );
    final province = _labeled(
      'Antenne provinciale',
      CgmaDropdown(
        value: _province,
        options: _provinceOptions,
        icon: Icons.location_on_outlined,
        onChanged: (value) => setState(() => _province = value),
      ),
    );
    final status = _labeled(
      'Statut machine',
      CgmaDropdown(
        value: _status,
        options: _statusOptions,
        icon: Icons.filter_alt_outlined,
        onChanged: (value) => setState(() => _status = value),
      ),
    );
    final pills = FilterPills(
      key: ValueKey('parc-pills-$_pillsEpoch'),
      labels: [
        'Tout le parc (${catalog.machines.length})',
        for (final category in parcCategories) '$category (${catalog.countByCategory(category)})',
      ],
      initialIndex: _category,
      onChanged: (index) => setState(() => _category = index),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 760) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              search,
              const SizedBox(height: 12),
              province,
              const SizedBox(height: 12),
              status,
              const SizedBox(height: 14),
              pills,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(flex: 5, child: search),
                const SizedBox(width: 12),
                Expanded(flex: 3, child: province),
                const SizedBox(width: 12),
                Expanded(flex: 3, child: status),
              ],
            ),
            const SizedBox(height: 14),
            pills,
          ],
        );
      },
    );
  }

  Widget _buildTable() {
    final machines = _filtered;
    if (machines.isEmpty) {
      return OutlineBox(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.search_off, color: CgmaColors.onSurfaceVariant),
            const SizedBox(height: 8),
            Text('Aucune machine ne correspond aux filtres.', style: AppText.labelLg),
            const SizedBox(height: 12),
            CgmaButton(
              label: 'Réinitialiser les filtres',
              variant: CgmaButtonVariant.secondary,
              compact: true,
              onPressed: _resetFilters,
            ),
          ],
        ),
      );
    }
    return CgmaTable(
      headers: const [
        'Modèle & code',
        'Catégorie',
        'Antenne',
        'Propriétaire',
        'Statut',
        'Tarif social',
        'Heures compteur',
        'Actions',
      ],
      flex: const [5, 2, 3, 2, 3, 2, 2, 3],
      minWidth: 1180,
      rows: [for (final machine in machines) _machineRow(machine)],
    );
  }

  List<Widget> _machineRow(ParcMachine machine) {
    return [
      cellStack(machine.name, secondary: machine.code),
      Text(machine.category, style: AppText.bodyMd),
      cellStack(machine.province, secondary: parcProvinces[machine.province]),
      CgmaBadge(machine.owner, tone: _ownerTone(machine.owner)),
      _statusCell(machine),
      cellStack(machine.priceLabel, secondary: machine.unit, mono: true),
      Text(
        machine.hours == 0 ? '—' : '${_groupDigits(machine.hours)} h',
        style: AppText.monoMd,
      ),
      _rowActions(machine),
    ];
  }

  Widget _statusCell(ParcMachine machine) {
    return Wrap(
      spacing: 2,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        CgmaBadge(
          machine.status,
          tone: _statusTone(machine.status),
          icon: _statusIcon(machine.status),
        ),
        PopupMenuButton<String>(
          tooltip: 'Changer le statut',
          padding: EdgeInsets.zero,
          onSelected: (status) => _changeStatus(machine, status),
          itemBuilder: (context) => [
            for (final status in parcStatuses)
              PopupMenuItem<String>(
                value: status,
                child: Row(
                  children: [
                    Icon(_statusIcon(status), size: 16, color: CgmaColors.onSurfaceVariant),
                    const SizedBox(width: 8),
                    Text(status),
                  ],
                ),
              ),
          ],
          child: const Padding(
            padding: EdgeInsets.all(4),
            child: Icon(Icons.arrow_drop_down, size: 20),
          ),
        ),
      ],
    );
  }

  Widget _rowActions(ParcMachine machine) {
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        _iconAction(Icons.edit_outlined, 'Modifier', () => _openMachineDialog(machine: machine)),
        _iconAction(Icons.qr_code_2, 'Fiche QR', () => _showQr(machine)),
        _iconAction(Icons.delete_outline, 'Supprimer', () => _deleteMachine(machine), danger: true),
      ],
    );
  }

  Widget _iconAction(IconData icon, String tooltip, VoidCallback onTap, {bool danger = false}) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: danger ? CgmaColors.errorContainer : CgmaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(CgmaRadius.base),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(CgmaRadius.base),
          child: Padding(
            padding: const EdgeInsets.all(7),
            child: Icon(
              icon,
              size: 18,
              color: danger ? CgmaColors.onErrorContainer : CgmaColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}

class _MachineFormDialog extends StatefulWidget {
  const _MachineFormDialog({this.machine});

  final ParcMachine? machine;

  @override
  State<_MachineFormDialog> createState() => _MachineFormDialogState();
}

class _MachineFormDialogState extends State<_MachineFormDialog> {
  late final TextEditingController _codeController;
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _hoursController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _tagController;

  late String _category;
  late String _province;
  late String _owner;
  late String _status;
  late String _unit;
  late String _image;
  String? _error;

  bool get _isEdit => widget.machine != null;

  @override
  void initState() {
    super.initState();
    final machine = widget.machine;
    _province = machine?.province ?? parcProvinces.keys.first;
    _category = machine?.category ?? parcCategories.first;
    _owner = machine?.owner ?? parcOwners.first;
    _status = machine?.status ?? parcStatuses.first;
    _unit = machine?.unit ?? '/ ha';
    _image = machine?.image ?? _machineImages.first;
    _codeController = TextEditingController(
      text: machine?.code ?? ParcCatalog.instance.nextCode(_province),
    );
    _nameController = TextEditingController(text: machine?.name ?? '');
    _priceController = TextEditingController(text: machine?.price.toString() ?? '');
    _hoursController = TextEditingController(
      text: machine == null || machine.hours == 0 ? '' : machine.hours.toString(),
    );
    _descriptionController = TextEditingController(text: machine?.description ?? '');
    _tagController = TextEditingController(text: machine?.tag ?? '');
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _priceController.dispose();
    _hoursController.dispose();
    _descriptionController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  void _onProvinceChanged(String value) {
    setState(() {
      _province = value;
      if (!_isEdit) _codeController.text = ParcCatalog.instance.nextCode(value);
    });
  }

  void _save() {
    final name = _nameController.text.trim();
    final price = int.tryParse(_priceController.text.trim().replaceAll(' ', ''));
    final hours = int.tryParse(_hoursController.text.trim()) ?? 0;
    if (name.isEmpty) {
      setState(() => _error = 'Le modèle de la machine est obligatoire.');
      return;
    }
    if (price == null || price <= 0) {
      setState(() => _error = 'Le tarif social doit être un montant supérieur à 0 FCFA.');
      return;
    }
    final code = _isEdit ? widget.machine!.code : ParcCatalog.instance.nextCode(_province);
    final description = _descriptionController.text.trim();
    final tag = _tagController.text.trim();
    final machine = ParcMachine(
      code: code,
      name: name,
      category: _category,
      province: _province,
      owner: _owner,
      status: _status,
      price: price,
      unit: _unit,
      hours: hours,
      description: description.isEmpty ? 'Antenne $_province · Fiche à compléter par l\'atelier.' : description,
      tag: tag.isEmpty ? 'Sans tag opérationnel' : tag,
      image: _image,
    );
    if (_isEdit) {
      ParcCatalog.instance.update(widget.machine!.code, machine);
    } else {
      ParcCatalog.instance.add(machine);
    }
    Navigator.of(context).pop(
      _isEdit ? 'Machine $code mise à jour.' : 'Machine $code ajoutée au parc.',
    );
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
                  IconTile(_isEdit ? Icons.edit_outlined : Icons.agriculture_outlined, size: 38),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_isEdit ? 'Modifier une machine' : 'Ajouter une machine', style: AppText.titleLg),
                        Text(
                          _isEdit ? widget.machine!.code : 'Code inventaire généré automatiquement',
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
                      'Code inventaire',
                      CgmaInput(
                        controller: _codeController,
                        readOnly: true,
                        prefixIcon: Icons.qr_code_2,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _field(
                      'Modèle de la machine',
                      CgmaInput(
                        controller: _nameController,
                        hint: 'Ex. Massey Ferguson 4709 (90 CV)',
                      ),
                    ),
                    const SizedBox(height: 14),
                    _FieldColumns(
                      children: [
                        _field(
                          'Catégorie',
                          CgmaDropdown(
                            value: _category,
                            options: parcCategories,
                            onChanged: (value) => setState(() => _category = value),
                          ),
                        ),
                        _field(
                          'Antenne provinciale',
                          CgmaDropdown(
                            value: _province,
                            options: parcProvinces.keys.toList(),
                            onChanged: _onProvinceChanged,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _FieldColumns(
                      children: [
                        _field(
                          'Propriétaire',
                          CgmaDropdown(
                            value: _owner,
                            options: parcOwners,
                            onChanged: (value) => setState(() => _owner = value),
                          ),
                        ),
                        _field(
                          'Statut de disponibilité',
                          CgmaDropdown(
                            value: _status,
                            options: parcStatuses,
                            onChanged: (value) => setState(() => _status = value),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _FieldColumns(
                      children: [
                        _field(
                          'Tarif social (FCFA)',
                          CgmaInput(
                            controller: _priceController,
                            hint: '35000',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        _field(
                          'Unité de tarification',
                          CgmaDropdown(
                            value: _unit,
                            options: const ['/ ha', '/ h'],
                            onChanged: (value) => setState(() => _unit = value),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _FieldColumns(
                      children: [
                        _field(
                          'Heures compteur',
                          CgmaInput(
                            controller: _hoursController,
                            hint: '0',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        _field(
                          'Visuel catalogue',
                          CgmaDropdown(
                            value: _imageLabels[_imageIndex],
                            options: _imageLabels,
                            onChanged: (value) => setState(
                              () => _image = _machineImages[_imageLabels.indexOf(value)],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    StitchImage(
                      _image,
                      height: 110,
                      width: double.infinity,
                      borderRadius: BorderRadius.circular(CgmaRadius.base),
                    ),
                    const SizedBox(height: 14),
                    _field(
                      'Description',
                      CgmaInput(
                        controller: _descriptionController,
                        hint: 'Antenne, compteur, compatibilité attelage…',
                        maxLines: 3,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _field(
                      'Tag opérationnel',
                      CgmaInput(
                        controller: _tagController,
                        hint: 'Ex. Sans agent : certificat CGMA requis',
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
                    label: _isEdit ? 'Enregistrer les modifications' : 'Ajouter la machine',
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

  int get _imageIndex {
    final index = _machineImages.indexOf(_image);
    return index < 0 ? 0 : index;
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
