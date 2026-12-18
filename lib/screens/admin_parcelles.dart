import 'package:flutter/material.dart';

import '../data/parc.dart';
import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

/// Parcelle déclarée par une coopérative, avec son statut de vérification GPS.
class _Parcelle {
  _Parcelle({
    required this.code,
    required this.cooperative,
    required this.culture,
    required this.area,
    required this.antenna,
    required this.gpsStatus,
  });

  final String code;
  final String cooperative;
  final String culture;
  final String area;
  final String antenna;
  String gpsStatus;

  CgmaBadgeTone get gpsTone => switch (gpsStatus) {
        'Vérifiée' => CgmaBadgeTone.success,
        'À valider' => CgmaBadgeTone.warning,
        _ => CgmaBadgeTone.danger,
      };

  IconData get gpsIcon => switch (gpsStatus) {
        'Vérifiée' => Icons.gps_fixed,
        'À valider' => Icons.gps_not_fixed,
        _ => Icons.gps_off,
      };
}

/// Membre d'une coopérative avec sa certification CGMA.
class _Member {
  _Member({
    required this.name,
    required this.fonction,
    required this.cooperative,
    required this.certification,
    required this.status,
  });

  final String name;
  final String fonction;
  final String cooperative;
  final String certification;
  final String status;

  CgmaBadgeTone get certificationTone => switch (certification) {
        'Valide' => CgmaBadgeTone.success,
        'À renouveler' => CgmaBadgeTone.warning,
        _ => CgmaBadgeTone.danger,
      };

  CgmaBadgeTone get statusTone => switch (status) {
        'Actif' => CgmaBadgeTone.success,
        'En attente' => CgmaBadgeTone.warning,
        _ => CgmaBadgeTone.danger,
      };
}

class _MemberDraft {
  const _MemberDraft({
    required this.name,
    required this.fonction,
    required this.cooperative,
    required this.certification,
  });

  final String name;
  final String fonction;
  final String cooperative;
  final String certification;
}

const _allCooperatives = 'Toutes les coopératives';

const _cooperativeNames = <String>[
  'Coopérative Ntoum Vivriers',
  'Coopérative Kango Agro',
  'Ferme Essassa',
];

const _cooperativeFilterOptions = <String>[
  _allCooperatives,
  'Coopérative Ntoum Vivriers',
  'Coopérative Kango Agro',
  'Ferme Essassa',
];

const _memberFunctionOptions = <String>[
  'Exploitant',
  'Magasinier',
  'Formateur',
  'Président coopérative',
  'Trésorier',
  'Chef d\'équipe',
];

const _certificationOptions = <String>['Valide', 'À renouveler', 'Absente'];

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

class AdminParcellesScreen extends StatefulWidget {
  const AdminParcellesScreen({super.key});

  @override
  State<AdminParcellesScreen> createState() => _AdminParcellesScreenState();
}

class _AdminParcellesScreenState extends State<AdminParcellesScreen> {
  String _cooperative = _allCooperatives;
  int _tab = 0;

  final List<_Parcelle> _parcelles = [
    _Parcelle(code: 'PCL-EST-021', cooperative: 'Coopérative Ntoum Vivriers', culture: 'Manioc', area: '4,5 ha', antenna: 'Estuaire', gpsStatus: 'Vérifiée'),
    _Parcelle(code: 'PCL-EST-022', cooperative: 'Coopérative Ntoum Vivriers', culture: 'Banane plantain', area: '6,0 ha', antenna: 'Estuaire', gpsStatus: 'Vérifiée'),
    _Parcelle(code: 'PCL-EST-023', cooperative: 'Coopérative Ntoum Vivriers', culture: 'Maïs', area: '3,2 ha', antenna: 'Estuaire', gpsStatus: 'À valider'),
    _Parcelle(code: 'PCL-MOY-004', cooperative: 'Coopérative Kango Agro', culture: 'Riz', area: '8,4 ha', antenna: 'Moyen-Ogooué', gpsStatus: 'Vérifiée'),
    _Parcelle(code: 'PCL-MOY-005', cooperative: 'Coopérative Kango Agro', culture: 'Maraîchage', area: '5,2 ha', antenna: 'Moyen-Ogooué', gpsStatus: 'À valider'),
    _Parcelle(code: 'PCL-HOG-002', cooperative: 'Ferme Essassa', culture: 'Maïs', area: '9,8 ha', antenna: 'Haut-Ogooué', gpsStatus: 'Vérifiée'),
    _Parcelle(code: 'PCL-HOG-003', cooperative: 'Ferme Essassa', culture: 'Soja', area: '5,4 ha', antenna: 'Haut-Ogooué', gpsStatus: 'Rejetée'),
  ];

  final List<_Member> _members = [
    _Member(name: 'Jean-Baptiste Ndong', fonction: 'Président coopérative', cooperative: 'Coopérative Ntoum Vivriers', certification: 'Valide', status: 'Actif'),
    _Member(name: 'Marie-Claire Obame', fonction: 'Trésorier', cooperative: 'Coopérative Ntoum Vivriers', certification: 'Valide', status: 'Actif'),
    _Member(name: 'Sylvain Ella', fonction: 'Exploitant', cooperative: 'Coopérative Ntoum Vivriers', certification: 'À renouveler', status: 'Actif'),
    _Member(name: 'Rodrigue Mintsa', fonction: 'Magasinier', cooperative: 'Coopérative Kango Agro', certification: 'Valide', status: 'Actif'),
    _Member(name: 'Nadège Mboumba', fonction: 'Formateur', cooperative: 'Ferme Essassa', certification: 'Absente', status: 'En attente'),
    _Member(name: 'Paul Ondo', fonction: 'Chef d\'équipe', cooperative: 'Coopérative Kango Agro', certification: 'À renouveler', status: 'Suspendu'),
  ];

  List<_Parcelle> get _visibleParcelles => _cooperative == _allCooperatives
      ? _parcelles
      : _parcelles.where((parcelle) => parcelle.cooperative == _cooperative).toList();

  List<_Member> get _visibleMembers => _cooperative == _allCooperatives
      ? _members
      : _members.where((member) => member.cooperative == _cooperative).toList();

  void _validateParcelle(_Parcelle parcelle) {
    setState(() => parcelle.gpsStatus = 'Vérifiée');
    showCgmaMessage(context, 'Parcelle ${parcelle.code} validée · coordonnées GPS conformes au contour OSM.');
  }

  void _rejectParcelle(_Parcelle parcelle) {
    setState(() => parcelle.gpsStatus = 'Rejetée');
    showCgmaMessage(context, 'Parcelle ${parcelle.code} rejetée · le producteur sera notifié pour correction.');
  }

  void _showOnMap(_Parcelle parcelle) {
    final city = parcProvinces[parcelle.antenna] ?? 'antenne provinciale';
    showCgmaMessage(context, 'Parcelle ${parcelle.code} affichée sur fond OpenStreetMap · ${parcelle.antenna} ($city) · ${parcelle.area}.');
  }

  Future<void> _openMemberDialog({_Member? member}) async {
    final draft = await showDialog<_MemberDraft>(
      context: context,
      builder: (_) => _MemberDialog(
        initial: member,
        defaultCooperative: _cooperative == _allCooperatives ? null : _cooperative,
      ),
    );
    if (!mounted) return;
    if (draft == null) return;
    setState(() {
      if (member == null) {
        _members.add(
          _Member(
            name: draft.name,
            fonction: draft.fonction,
            cooperative: draft.cooperative,
            certification: draft.certification,
            status: 'Actif',
          ),
        );
      } else {
        final index = _members.indexOf(member);
        if (index >= 0) {
          _members[index] = _Member(
            name: draft.name,
            fonction: draft.fonction,
            cooperative: draft.cooperative,
            certification: draft.certification,
            status: member.status,
          );
        }
      }
    });
    showCgmaMessage(
      context,
      member == null
          ? 'Membre ${draft.name} ajouté à l\'annuaire · certification ${draft.certification}.'
          : 'Fiche de ${draft.name} mise à jour · ${draft.fonction} · ${draft.cooperative}.',
    );
  }

  Future<void> _revokeMember(_Member member) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: CgmaColors.surfaceContainerLowest,
        title: Text('Révoquer ${member.name} ?', style: AppText.titleLg),
        content: Text(
          'Le membre perdra l\'accès à la coopérative ${member.cooperative} et sa certification ${member.certification.toLowerCase()} sera invalidée. Cette action est journalisée.',
          style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
        ),
        actions: [
          CgmaButton(
            label: 'Annuler',
            variant: CgmaButtonVariant.text,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          CgmaButton(
            label: 'Révoquer le membre',
            icon: Icons.person_remove_outlined,
            variant: CgmaButtonVariant.danger,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (confirmed != true) return;
    setState(() => _members.remove(member));
    showCgmaMessage(context, '${member.name} révoqué · certificat invalidé et parcelle réassignée.');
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
        PortalNavItem(label: 'Parcelles & membres', route: Routes.adminParcelles, icon: Icons.map_outlined),
      ],
      activeLabel: 'Parcelles & membres',
      accountName: 'K. Mbourou',
      accountRole: 'Admin Système · NOC Siège',
      onAccountTap: () => Navigator.of(context).pushReplacementNamed(Routes.profileAdmin),
      footerLeft: 'CGMA — Centre Gabonais de Machinisme Agricole · Administration Système',
      footerRight: 'Parcelles & membres · Backoffice métier · Libreville, Gabon',
      banner: PageBanner(
        leading: const BannerEyebrow(
          'M07 · Parcelles GPS & annuaire des membres',
          icon: Icons.map_outlined,
          tone: CgmaBadgeTone.success,
        ),
        title: 'Parcelles & membres des coopératives',
        subtitle:
            'Validation des parcelles géolocalisées, gestion des membres de coopérative et de leurs certifications.',
        trailing: CgmaButton(
          label: 'Ajouter un membre',
          icon: Icons.person_add_outlined,
          onPressed: () => _openMemberDialog(),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildKpis(),
          _buildWorkspace(),
        ],
      ),
    );
  }

  Widget _buildKpis() {
    return const ContentSection(
      background: CgmaColors.surfaceContainerLow,
      bottomBorder: true,
      vertical: 40,
      child: ResponsiveGrid(
        columns: 4,
        tabletColumns: 2,
        mobileColumns: 1,
        spacing: 16,
        runSpacing: 16,
        children: [
          KpiCard(
            label: 'Coopératives suivies',
            footnote: 'Ntoum, Kango, Essassa',
            value: '3',
            badge: 'M07',
            badgeTone: CgmaBadgeTone.success,
            icon: Icons.groups_outlined,
            compactValue: true,
          ),
          KpiCard(
            label: 'Parcelles déclarées',
            footnote: 'Contours OSM soumis',
            value: '14',
            badge: '5 vérifiées',
            badgeTone: CgmaBadgeTone.success,
            icon: Icons.landscape_outlined,
            compactValue: true,
          ),
          KpiCard(
            label: 'Surface vérifiée',
            footnote: 'Superficie GPS calculée',
            value: '42,5 ha',
            badge: 'OSM',
            badgeTone: CgmaBadgeTone.info,
            icon: Icons.square_foot_outlined,
            compactValue: true,
          ),
          KpiCard(
            label: 'Membres certifiés',
            footnote: 'Certificats CGMA valides',
            value: '5',
            badge: '1 à renouveler',
            badgeTone: CgmaBadgeTone.warning,
            icon: Icons.verified_user_outlined,
            compactValue: true,
          ),
        ],
      ),
    );
  }

  Widget _buildWorkspace() {
    return ContentSection(
      vertical: 40,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(
            title: 'Coopératives, parcelles & annuaire',
            subtitle:
                'Validation GPS des parcelles déclarées et gestion des membres certifiés par coopérative.',
            trailing: CgmaBadge('Synchronisé OSM', tone: CgmaBadgeTone.success, icon: Icons.cloud_done_outlined),
          ),
          const SizedBox(height: 16),
          _buildFilters(),
          const SizedBox(height: 16),
          _buildTabContent(),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final dropdownWidth = constraints.maxWidth < 280 ? constraints.maxWidth : 280.0;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: dropdownWidth,
              child: CgmaDropdown(
                value: _cooperative,
                options: _cooperativeFilterOptions,
                icon: Icons.groups_outlined,
                onChanged: (value) => setState(() => _cooperative = value),
              ),
            ),
            FilterPills(
              labels: const ['Parcelles (14)', 'Membres (9)', 'Candidats (2)'],
              initialIndex: _tab,
              onChanged: (index) => setState(() => _tab = index),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTabContent() => switch (_tab) {
        1 => _buildMembersTable(),
        2 => _buildCandidates(),
        _ => _buildParcellesTable(),
      };

  Widget _buildParcellesTable() {
    final rows = _visibleParcelles;
    if (rows.isEmpty) {
      return const OutlineBox(child: Text('Aucune parcelle ne correspond à cette coopérative.'));
    }
    return CgmaTable(
      headers: const ['Code', 'Coopérative', 'Culture', 'Surface', 'Antenne', 'Statut GPS', 'Actions'],
      flex: const [2, 3, 2, 1, 2, 2, 3],
      minWidth: 1120,
      rowBackgrounds: [
        for (final parcelle in rows)
          switch (parcelle.gpsStatus) {
            'Rejetée' => CgmaColors.errorContainer.withValues(alpha: 0.35),
            'À valider' => CgmaColors.warningContainer.withValues(alpha: 0.25),
            _ => null,
          },
      ],
      rows: [
        for (final parcelle in rows)
          [
            Text(
              parcelle.code,
              style: AppText.monoMd.copyWith(color: CgmaColors.primary, fontWeight: FontWeight.w600),
            ),
            Text(parcelle.cooperative, style: AppText.labelLg),
            Text(parcelle.culture, style: AppText.bodyMd),
            Text(parcelle.area, style: AppText.monoMd),
            cellStack(parcelle.antenna, secondary: parcProvinces[parcelle.antenna]),
            CgmaBadge(parcelle.gpsStatus, tone: parcelle.gpsTone, icon: parcelle.gpsIcon),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                CgmaButton(
                  label: 'Valider',
                  compact: true,
                  onPressed: parcelle.gpsStatus == 'Vérifiée' ? null : () => _validateParcelle(parcelle),
                ),
                CgmaButton(
                  label: 'Rejeter',
                  compact: true,
                  variant: CgmaButtonVariant.danger,
                  onPressed: parcelle.gpsStatus == 'Rejetée' ? null : () => _rejectParcelle(parcelle),
                ),
                CgmaButton(
                  label: 'Voir sur la carte',
                  compact: true,
                  variant: CgmaButtonVariant.text,
                  onPressed: () => _showOnMap(parcelle),
                ),
              ],
            ),
          ],
      ],
    );
  }

  Widget _buildMembersTable() {
    final rows = _visibleMembers;
    if (rows.isEmpty) {
      return const OutlineBox(child: Text('Aucun membre ne correspond à cette coopérative.'));
    }
    return CgmaTable(
      headers: const ['Nom', 'Fonction', 'Coopérative', 'Certification', 'Statut', 'Actions'],
      flex: const [3, 2, 3, 2, 2, 3],
      minWidth: 1040,
      rows: [
        for (final member in rows)
          [
            cellStack(member.name, secondary: 'Membre M07'),
            Text(member.fonction, style: AppText.bodyMd),
            Text(member.cooperative, style: AppText.labelLg),
            CgmaBadge(member.certification, tone: member.certificationTone),
            CgmaBadge(member.status, tone: member.statusTone),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                CgmaButton(
                  label: 'Modifier',
                  compact: true,
                  variant: CgmaButtonVariant.secondary,
                  onPressed: () => _openMemberDialog(member: member),
                ),
                CgmaButton(
                  label: 'Révoquer',
                  compact: true,
                  variant: CgmaButtonVariant.danger,
                  onPressed: () => _revokeMember(member),
                ),
              ],
            ),
          ],
      ],
    );
  }

  Widget _buildCandidates() {
    const candidates = <(String, String, String)>[
      ('M. Ondo Elie', 'Coopérative Ntoum Vivriers', '14/12/2026'),
      ('S. Mba Léa', 'Ferme Essassa', '11/12/2026'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CgmaCallout(
          tone: CgmaBadgeTone.info,
          icon: Icons.how_to_reg_outlined,
          title: 'Candidatures en attente d\'examen',
          child: Text(
            'Les candidatures sont rattachées à une coopérative et ne rejoignent l\'annuaire qu\'après vérification de la pièce d\'identité.',
          ),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < candidates.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          CgmaCard(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 10,
              children: [
                cellStack(
                  candidates[i].$1,
                  secondary: '${candidates[i].$2} · candidature du ${candidates[i].$3}',
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    CgmaButton(
                      label: 'Accepter',
                      compact: true,
                      onPressed: () => showCgmaMessage(
                        context,
                        'Candidature de ${candidates[i].$1} acceptée · rattachement à ${candidates[i].$2}.',
                      ),
                    ),
                    CgmaButton(
                      label: 'Refuser',
                      compact: true,
                      variant: CgmaButtonVariant.text,
                      onPressed: () => showCgmaMessage(
                        context,
                        'Candidature de ${candidates[i].$1} refusée · notification envoyée.',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Formulaire de création / modification d'un membre de coopérative.
class _MemberDialog extends StatefulWidget {
  const _MemberDialog({this.initial, this.defaultCooperative});

  final _Member? initial;
  final String? defaultCooperative;

  @override
  State<_MemberDialog> createState() => _MemberDialogState();
}

class _MemberDialogState extends State<_MemberDialog> {
  late final TextEditingController _nameController =
      TextEditingController(text: widget.initial?.name ?? '');
  late String _fonction = widget.initial?.fonction ?? _memberFunctionOptions.first;
  late String _cooperative =
      widget.initial?.cooperative ?? widget.defaultCooperative ?? _cooperativeNames.first;
  late String _certification = widget.initial?.certification ?? _certificationOptions.first;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      showCgmaMessage(context, 'Saisissez le nom complet du membre.');
      return;
    }
    Navigator.of(context).pop(
      _MemberDraft(
        name: name,
        fonction: _fonction,
        cooperative: _cooperative,
        certification: _certification,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.initial != null;
    return AlertDialog(
      backgroundColor: CgmaColors.surfaceContainerLowest,
      title: Text(editing ? 'Modifier le membre' : 'Ajouter un membre', style: AppText.titleLg),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          child: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _labeledField(
                  'Nom complet',
                  CgmaInput(
                    controller: _nameController,
                    hint: 'Ex. J.-B. Ndong',
                    textInputAction: TextInputAction.next,
                  ),
                ),
                const SizedBox(height: 12),
                _labeledField(
                  'Fonction',
                  CgmaDropdown(
                    value: _fonction,
                    options: _memberFunctionOptions,
                    onChanged: (value) => setState(() => _fonction = value),
                  ),
                ),
                const SizedBox(height: 12),
                _labeledField(
                  'Coopérative',
                  CgmaDropdown(
                    value: _cooperative,
                    options: _cooperativeNames,
                    onChanged: (value) => setState(() => _cooperative = value),
                  ),
                ),
                const SizedBox(height: 12),
                _labeledField(
                  'Certification',
                  CgmaDropdown(
                    value: _certification,
                    options: _certificationOptions,
                    onChanged: (value) => setState(() => _certification = value),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        CgmaButton(
          label: 'Annuler',
          variant: CgmaButtonVariant.text,
          onPressed: () => Navigator.of(context).pop(),
        ),
        CgmaButton(
          label: editing ? 'Enregistrer' : 'Ajouter',
          icon: Icons.check,
          onPressed: _submit,
        ),
      ],
    );
  }
}
