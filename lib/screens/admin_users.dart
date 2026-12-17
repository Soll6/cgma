import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

class _RoleDefinition {
  const _RoleDefinition(this.label, this.count, this.policy);

  final String label;
  final String count;
  final String policy;
}

const _roleDefinitions = <_RoleDefinition>[
  _RoleDefinition('1. Administrateur Système', '3', 'MFA TOTP obligatoire · NOC'),
  _RoleDefinition('2. Direction Générale', '4', 'MFA TOTP obligatoire · Visas > 500k'),
  _RoleDefinition('3. Tutelle / Auditeur', '6', 'MFA obligatoire · Lecture seule'),
  _RoleDefinition('4. Responsable d\'antenne', '9', 'MFA obligatoire · Pilotage provincial'),
  _RoleDefinition('5. Agent d\'antenne', '28', 'MFA obligatoire · Caisse & Planning'),
  _RoleDefinition('6. Technicien de terrain', '42', 'MFA / Biométrie mobile · OT & Pannes'),
  _RoleDefinition('7. Magasinier / Comptable', '18', 'MFA obligatoire · Stocks & Caisse'),
  _RoleDefinition('8. Producteur / Coopérative', '74', 'OTP SMS actif · Portail client'),
];

/// Role keys aligned with [_roleDefinitions] (filter index = position + 1).
const _roleFilterKeys = <String>[
  '',
  'admin',
  'dg',
  'tutelle',
  'responsable',
  'agent',
  'technicien',
  'magasinier',
  'producteur',
];

const _antennaOptions = <String>[
  'Siège — Libreville',
  'Estuaire — Ntoum',
  'Woleu-Ntem — Oyem',
  'Haut-Ogooué — Franceville',
  'Ngounié — Mouila',
];

const _newUserRoleOptions = <String>[
  'Agent d\'antenne',
  'Responsable d\'antenne',
  'Agent technique de terrain',
  'Magasinier / Comptable',
  'Direction Générale',
  'Tutelle / Auditeur',
  'Administrateur Système',
  'Producteur / Coopérative',
];

const _habilitationLabels = <String>['Magasin', 'Formateur', 'Comptabilité'];

const _createConfirmation = 'Compte créé avec enrôlement MFA obligatoire envoyé par courriel.';
const _enforceMfaConfirmation = 'Demande d\'enrôlement MFA obligatoire envoyée à l\'utilisateur.';

String _roleKeyFor(String role) {
  final lower = role.toLowerCase();
  if (lower.contains('administrateur')) return 'admin';
  if (lower.contains('direction générale')) return 'dg';
  if (lower.contains('tutelle')) return 'tutelle';
  if (lower.contains('responsable')) return 'responsable';
  if (lower.contains('agent d\'antenne')) return 'agent';
  if (lower.contains('technicien') || lower.contains('technique')) return 'technicien';
  if (lower.contains('magasinier')) return 'magasinier';
  if (lower.contains('producteur')) return 'producteur';
  return '';
}

class _Account {
  _Account({
    required this.name,
    required this.email,
    required this.antenna,
    required List<String> roles,
    required this.primaryRole,
    required this.habilitations,
    this.mfaMethod,
  }) : roles = List<String>.of(roles),
       roleKey = _roleKeyFor(primaryRole);

  final String name;
  final String email;
  final String antenna;

  /// Growable copy: the primary role is moved to the front when changed.
  final List<String> roles;
  String primaryRole;
  String roleKey;

  /// Magasin, Formateur, Comptabilité.
  final List<bool> habilitations;

  /// Null while the account still awaits MFA enrolment.
  final String? mfaMethod;

  bool get mfaPending => mfaMethod == null;
}

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final TextEditingController _nameController = TextEditingController();

  final List<_Account> _accounts = [
    _Account(
      name: 'M. Obiang',
      email: 'm.obiang@cgma.ga',
      antenna: 'Estuaire',
      roles: const [
        'Responsable d\'antenne',
        'Agent d\'antenne',
        'Direction Générale',
        'Administrateur Système',
      ],
      primaryRole: 'Responsable d\'antenne',
      habilitations: [false, true, false],
      mfaMethod: 'TOTP Actif',
    ),
    _Account(
      name: 'P. Nkoghe',
      email: 'p.nkoghe@cgma.ga',
      antenna: 'Estuaire',
      roles: const ['Magasinier / Comptable', 'Agent d\'antenne', 'Technicien de terrain'],
      primaryRole: 'Magasinier / Comptable',
      habilitations: [true, false, true],
    ),
    _Account(
      name: 'C. Mboumba',
      email: 'c.mboumba@cgma.ga',
      antenna: 'Woleu-Ntem',
      roles: const ['Agent d\'antenne', 'Magasinier / Comptable', 'Responsable d\'antenne'],
      primaryRole: 'Agent d\'antenne',
      habilitations: [false, false, true],
      mfaMethod: 'TOTP Actif',
    ),
    _Account(
      name: 'E. Bongo',
      email: 'e.bongo@cgma.ga',
      antenna: 'Haut-Ogooué',
      roles: const ['Technicien de terrain', 'Agent d\'antenne', 'Magasinier / Comptable'],
      primaryRole: 'Technicien de terrain',
      habilitations: [false, false, false],
      mfaMethod: 'Biométrie + PIN',
    ),
  ];

  bool _showCreatePanel = false;
  String _antenna = _antennaOptions.first;
  String _role = _newUserRoleOptions.first;
  String? _mfaMessage;
  int _roleFilter = 0;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _toggleCreatePanel() {
    setState(() => _showCreatePanel = !_showCreatePanel);
  }

  void _createAccount() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      showCgmaMessage(context, 'Veuillez saisir le nom complet du nouvel utilisateur.');
      return;
    }
    setState(() {
      _mfaMessage = _createConfirmation;
      _showCreatePanel = false;
      _nameController.clear();
      _antenna = _antennaOptions.first;
      _role = _newUserRoleOptions.first;
    });
    showCgmaMessage(context, 'Compte de $name créé · enrôlement MFA obligatoire envoyé par courriel.');
  }

  void _onRoleChanged(_Account account, String value) {
    if (value == account.primaryRole) return;
    setState(() {
      account.primaryRole = value;
      account.roleKey = _roleKeyFor(value);
      account.roles.remove(value);
      account.roles.insert(0, value);
    });
    showCgmaMessage(context, '${account.name} : rôle principal mis à jour → $value.');
  }

  void _toggleHabilitation(_Account account, int index) {
    final label = _habilitationLabels[index];
    late final bool enabled;
    setState(() {
      account.habilitations[index] = !account.habilitations[index];
      enabled = account.habilitations[index];
    });
    showCgmaMessage(
      context,
      'Habilitation « $label » ${enabled ? 'activée' : 'retirée'} pour ${account.name}.',
    );
  }

  void _enforceMfa(_Account account) {
    setState(() => _mfaMessage = _enforceMfaConfirmation);
    showCgmaMessage(context, '${account.name} : $_enforceMfaConfirmation');
  }

  void _resetMfa(_Account account) {
    showCgmaMessage(
      context,
      '${account.name} : réinitialisation MFA initiée · nouveau secret TOTP à enrôler.',
    );
  }

  void _selectRoleFilter(int index) {
    setState(() => _roleFilter = _roleFilter == index + 1 ? 0 : index + 1);
  }

  @override
  Widget build(BuildContext context) {
    final compactBrand = MediaQuery.sizeOf(context).width < 680;
    return PortalScaffold(
      portalLabel: compactBrand ? 'Admin' : 'Portail Administrateur Système',
      topBarText: 'CGMA · Administration Système & Sécurité · Gestion des Accès (RBAC & MFA)',
      topBarHotline: 'MFA obligatoire · 8 rôles actifs',
      topBarLocation: 'Libreville (UTC+1)',
      brandRoute: Routes.adminHome,
      navItems: [
        PortalNavItem(label: 'Accueil', route: Routes.adminHome, icon: Icons.dashboard_outlined),
        PortalNavItem(
          label: 'Utilisateurs & rôles',
          route: Routes.adminUsers,
          icon: Icons.group_outlined,
        ),
        PortalNavItem(label: 'Référentiels', route: Routes.adminReferentiels, icon: Icons.tune),
      ],
      activeLabel: 'Utilisateurs & rôles',
      accountName: 'K. Mbourou',
      accountRole: 'Admin Système · NOC Siège',
      onAccountTap: () => Navigator.of(context).pushReplacementNamed(Routes.profileAdmin),
      footerLeft: 'CGMA — Centre Gabonais de Machinisme Agricole · Administration Système',
      footerRight: 'Contrôle des accès RBAC & MFA · Libreville, Gabon',
      banner: PageBanner(
        leading: const BannerEyebrow(
          'Politique MFA active · Séparation des tâches §4.4 vérifiée',
          icon: Icons.security_outlined,
          tone: CgmaBadgeTone.success,
        ),
        title: 'Gestion des utilisateurs, rôles et habilitations',
        subtitle:
            'Administration des comptes de la plateforme CGMA, attribution des 8 rôles métier, gestion des habilitations sensibles (magasin, formateur, comptabilité) et application du MFA.',
        trailing: CgmaButton(
          label: 'Nouvel utilisateur',
          icon: Icons.person_add_outlined,
          onPressed: _toggleCreatePanel,
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildOverview(),
          _buildAccessControl(),
          _buildMfaPolicy(),
        ],
      ),
    );
  }

  Widget _buildOverview() {
    return ContentSection(
      background: CgmaColors.surfaceContainerLow,
      bottomBorder: true,
      vertical: 40,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_showCreatePanel) ...[_buildCreatePanel(), const SizedBox(height: 24)],
          ResponsiveGrid(
            columns: 4,
            tabletColumns: 2,
            mobileColumns: 1,
            spacing: 16,
            runSpacing: 16,
            children: const [
              KpiCard(
                label: 'Comptes actifs',
                footnote: '9 antennes + Siège',
                value: '184',
                badge: 'Actifs',
                badgeTone: CgmaBadgeTone.success,
                icon: Icons.group_outlined,
                compactValue: true,
              ),
              KpiCard(
                label: 'Couverture MFA',
                footnote: '177 / 184 enrôlés',
                value: '96,2 %',
                badge: '7 en attente',
                badgeTone: CgmaBadgeTone.warning,
                icon: Icons.phonelink_lock_outlined,
                compactValue: true,
              ),
              KpiCard(
                label: 'Rôles configurés',
                footnote: 'Matrice RBAC CGMA',
                value: '8 rôles',
                badge: 'Verrouillée',
                badgeTone: CgmaBadgeTone.success,
                icon: Icons.admin_panel_settings_outlined,
                compactValue: true,
              ),
              KpiCard(
                label: 'Habilitations spéciales',
                footnote: 'Magasin, Formateur, Compta',
                value: '47',
                badge: '§4.4 OK',
                badgeTone: CgmaBadgeTone.success,
                icon: Icons.badge_outlined,
                compactValue: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCreatePanel() {
    return CgmaCard(
      borderColor: CgmaColors.primary,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Créer un compte utilisateur CGMA', style: AppText.titleLg),
              ),
              const SizedBox(width: 12),
              Tooltip(
                message: 'Fermer',
                child: Material(
                  color: CgmaColors.surfaceContainerLowest,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(CgmaRadius.base),
                    side: const BorderSide(color: CgmaColors.outlineVariant),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => setState(() => _showCreatePanel = false),
                    child: const SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(Icons.close, size: 20, color: CgmaColors.onSurface),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ResponsiveGrid(
            columns: 4,
            tabletColumns: 2,
            mobileColumns: 1,
            spacing: 16,
            runSpacing: 16,
            children: [
              _labeledField(
                'Nom complet',
                CgmaInput(controller: _nameController, hint: 'Ex. M. Ndong Essono'),
              ),
              _labeledField(
                'Antenne / Affectation',
                CgmaDropdown(
                  value: _antenna,
                  options: _antennaOptions,
                  onChanged: (value) => setState(() => _antenna = value),
                ),
              ),
              _labeledField(
                'Rôle principal (8 rôles)',
                CgmaDropdown(
                  value: _role,
                  options: _newUserRoleOptions,
                  onChanged: (value) => setState(() => _role = value),
                ),
              ),
              Align(
                alignment: Alignment.bottomLeft,
                child: SizedBox(
                  width: double.infinity,
                  child: CgmaButton(
                    label: 'Créer & Exiger MFA',
                    icon: Icons.person_add_alt_1_outlined,
                    expand: true,
                    onPressed: _createAccount,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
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
      runSpacing: 12,
      children: [text, trailing],
    );
  }

  Widget _buildAccessControl() {
    return ContentSection(
      vertical: 48,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildRoleMatrix(),
          const SizedBox(height: 40),
          _buildDirectory(),
        ],
      ),
    );
  }

  Widget _buildRoleMatrix() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionHeading(
          title: 'Référentiel des 8 rôles & Politique MFA',
          subtitle: 'Cliquez sur un rôle pour filtrer la liste des comptes ci-dessous.',
          trailing: CgmaButton(
            label: 'Tous les rôles (184)',
            compact: true,
            variant: _roleFilter == 0 ? CgmaButtonVariant.primary : CgmaButtonVariant.secondary,
            onPressed: () => setState(() => _roleFilter = 0),
          ),
        ),
        const SizedBox(height: 16),
        ResponsiveGrid(
          columns: 4,
          tabletColumns: 2,
          mobileColumns: 1,
          spacing: 16,
          runSpacing: 16,
          children: [
            for (var i = 0; i < _roleDefinitions.length; i++) _roleCard(i, _roleDefinitions[i]),
          ],
        ),
      ],
    );
  }

  Widget _roleCard(int index, _RoleDefinition role) {
    final selected = _roleFilter == index + 1;
    return CgmaCard(
      padding: const EdgeInsets.all(16),
      color: selected ? CgmaColors.surfaceContainerLow : CgmaColors.surfaceContainerLowest,
      borderColor: selected ? CgmaColors.primary : CgmaColors.outlineVariant,
      onTap: () => _selectRoleFilter(index),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  role.label,
                  style: AppText.titleMd.copyWith(
                    color: selected ? CgmaColors.primary : CgmaColors.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              CgmaBadge(
                role.count,
                tone: selected ? CgmaBadgeTone.primary : CgmaBadgeTone.neutral,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            role.policy,
            style: AppText.labelSm.copyWith(
              color: CgmaColors.onSurfaceVariant,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDirectory() {
    final accounts = _roleFilter == 0
        ? _accounts
        : _accounts.where((a) => a.roleKey == _roleFilterKeys[_roleFilter]).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Annuaire des comptes & Habilitations', style: AppText.headlineMd),
        if (_mfaMessage != null) ...[
          const SizedBox(height: 12),
          _toast(_mfaMessage!),
        ],
        const SizedBox(height: 16),
        if (accounts.isEmpty)
          OutlineBox(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const Icon(
                  Icons.filter_alt_off_outlined,
                  size: 20,
                  color: CgmaColors.onSurfaceVariant,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Aucun compte ne correspond à ce rôle pour le moment.',
                    style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
                  ),
                ),
                const SizedBox(width: 12),
                CgmaButton(
                  label: 'Tous les rôles',
                  variant: CgmaButtonVariant.text,
                  compact: true,
                  onPressed: () => setState(() => _roleFilter = 0),
                ),
              ],
            ),
          )
        else
          CgmaTable(
            headers: const [
              'Utilisateur & Antenne',
              'Rôle principal',
              'Habilitations (Magasin · Formateur · Compta)',
              'MFA',
              'Action sécurité',
            ],
            flex: const [3, 3, 4, 2, 3],
            minWidth: 1220,
            rows: [for (final account in accounts) _accountRow(account)],
          ),
      ],
    );
  }

  Widget _toast(String message) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: CgmaColors.successContainer,
        borderRadius: BorderRadius.circular(CgmaRadius.base),
      ),
      child: Row(
        children: [
          const Icon(Icons.task_alt, size: 16, color: CgmaColors.onSuccessContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: AppText.labelSm.copyWith(color: CgmaColors.onSuccessContainer),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _accountRow(_Account account) {
    return [
      cellStack(account.name, secondary: '${account.email} · ${account.antenna}'),
      CgmaDropdown(
        value: account.primaryRole,
        options: account.roles,
        onChanged: (value) => _onRoleChanged(account, value),
      ),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (var i = 0; i < _habilitationLabels.length; i++)
            _habilitationChip(account, i, _habilitationLabels[i]),
        ],
      ),
      if (account.mfaPending)
        const CgmaBadge(
          'Enrôlement requis',
          tone: CgmaBadgeTone.warning,
          icon: Icons.pending_outlined,
        )
      else
        CgmaBadge(
          account.mfaMethod!,
          tone: CgmaBadgeTone.success,
          icon: Icons.verified_user_outlined,
        ),
      if (account.mfaPending)
        CgmaButton(
          label: 'Exiger MFA',
          compact: true,
          onPressed: () => _enforceMfa(account),
        )
      else
        CgmaButton(
          label: 'Réinitialiser MFA',
          variant: CgmaButtonVariant.secondary,
          compact: true,
          onPressed: () => _resetMfa(account),
        ),
    ];
  }

  Widget _habilitationChip(_Account account, int index, String label) {
    final active = account.habilitations[index];
    final background =
        active ? CgmaColors.successContainer : CgmaColors.surfaceContainerLowest;
    final foreground = active ? CgmaColors.onSuccessContainer : CgmaColors.onSurfaceVariant;
    return Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(CgmaRadius.full),
        side: BorderSide(
          color: active ? CgmaColors.successContainer : CgmaColors.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _toggleHabilitation(account, index),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Text(label, style: AppText.labelSm.copyWith(color: foreground)),
        ),
      ),
    );
  }

  Widget _buildMfaPolicy() {
    return ContentSection(
      background: CgmaColors.surfaceContainerLow,
      topBorder: true,
      vertical: 36,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 24,
        runSpacing: 12,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Application stricte de l\'authentification multifacteur (MFA)',
                  style: AppText.titleLg,
                ),
                const SizedBox(height: 4),
                Text(
                  'Les comptes disposant d\'une habilitation Magasin, Comptabilité ou d\'un rôle d\'encadrement doivent valider un second facteur TOTP toutes les 12 heures.',
                  style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const CgmaBadge('Politique activée · Tolérance 0', tone: CgmaBadgeTone.primary),
        ],
      ),
    );
  }
}
