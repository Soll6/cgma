import 'package:flutter/material.dart';

import '../routes.dart';
import '../screen_directory.dart';
import '../theme/tokens.dart';
import '../widgets/cgma_logo.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

class _AccessRole {
  const _AccessRole({
    required this.name,
    required this.icon,
    required this.tag,
    required this.description,
    required this.actionLabel,
    required this.route,
    required this.profileRoute,
    this.featured = false,
    this.tagTone = CgmaBadgeTone.neutral,
    this.primaryButton = true,
  });

  final String name;
  final IconData icon;
  final String tag;
  final String description;
  final String actionLabel;
  final String route;
  final String profileRoute;
  final bool featured;
  final CgmaBadgeTone tagTone;
  final bool primaryButton;
}

const _roles = <_AccessRole>[
  _AccessRole(
    name: 'Public',
    icon: Icons.public,
    tag: 'Accès libre',
    tagTone: CgmaBadgeTone.success,
    description: 'Catalogue national des machines, grille tarifaire subventionnée et carte des 9 antennes.',
    actionLabel: 'Ouvrir le portail Public',
    route: Routes.publicHome,
    profileRoute: Routes.profileVisitor,
    primaryButton: false,
  ),
  _AccessRole(
    name: 'Producteur / Coopérative',
    icon: Icons.agriculture,
    tag: 'OTP SMS',
    description: 'Demandes de devis, suivi des réservations, parcelles membres et formations certifiées.',
    actionLabel: 'Connexion Producteur',
    route: Routes.producerHome,
    profileRoute: Routes.profileProducer,
    featured: true,
  ),
  _AccessRole(
    name: "Agent d'antenne",
    icon: Icons.support_agent,
    tag: 'MFA TOTP',
    description: 'Instruction des demandes, planning des affectations provinciales et encaissement caisse.',
    actionLabel: 'Connexion Agent',
    route: Routes.agentHome,
    profileRoute: Routes.profileAgent,
  ),
  _AccessRole(
    name: "Responsable d'antenne",
    icon: Icons.manage_accounts,
    tag: 'MFA TOTP',
    description: "Pilotage provincial, validation des achats sous seuil et gestion des habilitations §4.4.",
    actionLabel: 'Connexion Responsable',
    route: Routes.managerHome,
    profileRoute: Routes.profileManager,
  ),
  _AccessRole(
    name: 'Agent technique de terrain',
    icon: Icons.engineering,
    tag: 'Offline-First',
    tagTone: CgmaBadgeTone.warning,
    description: 'Missions terrain, checklists départ/retour, ordres de travail et suivi des pannes.',
    actionLabel: 'Connexion Technicien',
    route: Routes.fieldHome,
    profileRoute: Routes.profileField,
  ),
  _AccessRole(
    name: 'Direction générale',
    icon: Icons.insights,
    tag: 'MFA TOTP',
    description: 'Tableau exécutif national, alertes SLA critiques et visa des achats > 500 000 FCFA.',
    actionLabel: 'Connexion Direction',
    route: Routes.dgHome,
    profileRoute: Routes.profileDg,
  ),
  _AccessRole(
    name: 'Tutelle / Auditeur',
    icon: Icons.assured_workload,
    tag: 'Lecture seule',
    description: "Journal d'audit SHA-256 immuable, suivi des subventions et rapports trimestriels certifiés.",
    actionLabel: 'Accès Auditeur',
    route: Routes.tutelleHome,
    profileRoute: Routes.profileTutelle,
  ),
  _AccessRole(
    name: 'Administrateur SI',
    icon: Icons.admin_panel_settings,
    tag: 'NOC · MFA',
    description: 'Santé infrastructure, synchronisation inter-provinces, rôles RBAC et référentiels système.',
    actionLabel: 'Connexion Admin SI',
    route: Routes.adminHome,
    profileRoute: Routes.profileAdmin,
  ),
];

const _antennas = [
  'Estuaire — Ntoum',
  'Woleu-Ntem — Oyem',
  'Haut-Ogooué — Franceville',
  'Ngounié — Mouila',
  'Moyen-Ogooué — Lambaréné',
];

class AccessPortalScreen extends StatefulWidget {
  const AccessPortalScreen({super.key});

  @override
  State<AccessPortalScreen> createState() => _AccessPortalScreenState();
}

class _AccessPortalScreenState extends State<AccessPortalScreen> {
  _AccessRole _selected = _roles[1];
  bool _registerMode = false;
  bool _obscure = true;
  bool _stayConnected = true;
  final _idController = TextEditingController();
  final _passwordController = TextEditingController();
  final _mfaController = TextEditingController();
  final _confirmController = TextEditingController();
  final _nameController = TextEditingController();
  String _antenne = _antennas.first;

  @override
  void dispose() {
    _idController.dispose();
    _passwordController.dispose();
    _mfaController.dispose();
    _confirmController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  /// Accès démo : chaque rôle ouvre directement son portail métier.
  void _openRole(_AccessRole role) {
    setState(() => _selected = role);
    showCgmaMessage(context, 'Accès démo · ${role.name}');
    Navigator.of(context).pushNamed(role.route);
  }

  void _openSession() {
    if (_idController.text.trim().isEmpty) {
      showCgmaMessage(
        context,
        'Renseignez votre identifiant ou numéro de téléphone.',
      );
      return;
    }
    if (_passwordController.text.isEmpty) {
      showCgmaMessage(context, 'Renseignez votre mot de passe.');
      return;
    }
    if (_registerMode && _passwordController.text != _confirmController.text) {
      showCgmaMessage(context, 'Les mots de passe ne correspondent pas.');
      return;
    }
    showCgmaMessage(
      context,
      _registerMode
          ? 'Compte ${_selected.name} créé. Vérifiez votre OTP pour finaliser.'
          : 'Session ${_selected.name} ouverte avec succès.',
    );
    Navigator.of(context).pushNamed(_selected.route);
  }

  @override
  Widget build(BuildContext context) {
    final mobile = isMobileWidth(context);
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          color: CgmaColors.surfaceContainerLow,
          child: PageWidth(
            vertical: mobile ? 24 : 36,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CgmaBadge(
                  'Guichet unique d\'authentification · SSO & MFA CGMA',
                  tone: CgmaBadgeTone.success,
                  icon: Icons.lock_outline,
                ),
                const SizedBox(height: 14),
                Text(
                  'Portail d\'accès global — CGMA',
                  style: mobile ? AppText.headlineLgMobile : AppText.headlineLg,
                ),
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Text(
                    'Choisissez votre profil pour accéder directement au portail métier correspondant ou consulter les services publics de mécanisation agricole.',
                    style: AppText.bodyLg.copyWith(
                      color: CgmaColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        ContentSection(
          vertical: 32,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Sélection du portail par rôle',
                style: AppText.labelSm.copyWith(
                  color: CgmaColors.onSurfaceVariant,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 12),
              ResponsiveGrid(
                columns: 4,
                tabletColumns: 2,
                spacing: 14,
                runSpacing: 14,
                children: [for (final role in _roles) _roleCard(role)],
              ),
              const SizedBox(height: 20),
              _authPanel(context, mobile),
            ],
          ),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: CgmaColors.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const InstitutionalTopBar(
              text: 'République Gabonaise · Ministère de l\'Agriculture · CGMA',
              hotline: 'Plateforme unifiée · 9 antennes',
              location: 'Libreville (UTC+1)',
            ),
            Container(
              decoration: const BoxDecoration(
                color: CgmaColors.surfaceContainerLowest,
                border: Border(
                  bottom: BorderSide(color: CgmaColors.outlineVariant),
                ),
              ),
              child: PageWidth(
                vertical: 14,
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () =>
                            Navigator.of(context)
                                .pushReplacementNamed(Routes.publicHome),
                        borderRadius: BorderRadius.circular(6),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CgmaLogo(size: 42),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'CGMA',
                                    style: AppText.titleLg.copyWith(
                                      color: CgmaColors.primary,
                                      fontWeight: FontWeight.w800,
                                      height: 1.05,
                                    ),
                                  ),
                                  Text(
                                    'Centre Gabonais de Machinisme Agricole',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppText.labelSm.copyWith(
                                      color: CgmaColors.onSurfaceVariant,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (!mobile) ...[
                      if (MediaQuery.sizeOf(context).width >= 1024) ...[
                        Text(
                          'Hotline : +241 01 76 42 00',
                          style: AppText.monoMd.copyWith(
                            fontSize: 12,
                            color: CgmaColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 16),
                      ],
                      const CgmaBadge(
                        'Système opérationnel · 99,97 %',
                        tone: CgmaBadgeTone.success,
                        icon: Icons.check_circle_outline,
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: 'Tous les écrans ($screenCount)',
                        onPressed: () => showScreenIndex(context),
                        icon: const Icon(
                          Icons.grid_view_rounded,
                          size: 18,
                          color: CgmaColors.onSurfaceVariant,
                        ),
                      ),
                    ] else
                      IconButton(
                        tooltip: 'Tous les écrans ($screenCount)',
                        onPressed: () => showScreenIndex(context),
                        icon: const Icon(
                          Icons.grid_view_rounded,
                          size: 18,
                          color: CgmaColors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Scrollbar(
                child: SingleChildScrollView(
                  primary: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      content,
                      Container(
                        decoration: const BoxDecoration(
                          color: CgmaColors.surfaceContainerLowest,
                          border: Border(
                            top: BorderSide(color: CgmaColors.outlineVariant),
                          ),
                        ),
                        child: PageWidth(
                          vertical: 20,
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            spacing: 24,
                            runSpacing: 8,
                            children: [
                              Text(
                                'CGMA — Centre Gabonais de Machinisme Agricole · Portail d\'accès global',
                                style: AppText.labelSm.copyWith(
                                  color: CgmaColors.onSurfaceVariant,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                'Ministère de l\'Agriculture · Libreville, Gabon',
                                style: AppText.labelSm.copyWith(
                                  color: CgmaColors.outline,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _roleCard(_AccessRole role) {
    final selected = identical(role, _selected);
    return Material(
      color: CgmaColors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(CgmaRadius.md),
        side: BorderSide(
          color: selected
              ? CgmaColors.primary
              : (role.featured
                    ? CgmaColors.outlineVariant
                    : CgmaColors.outlineVariant),
          width: selected ? 2 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => setState(() => _selected = role),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: role.featured
                          ? CgmaColors.primary
                          : CgmaColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(CgmaRadius.base),
                    ),
                    child: Icon(
                      role.icon,
                      size: 20,
                      color: role.featured
                          ? CgmaColors.onPrimary
                          : CgmaColors.primary,
                    ),
                  ),
                  const Spacer(),
                  CgmaBadge(role.tag, tone: role.tagTone),
                ],
              ),
              const SizedBox(height: 12),
              Text(role.name, style: AppText.titleLg),
              const SizedBox(height: 6),
              Text(
                role.description,
                style: AppText.bodySm.copyWith(
                  color: CgmaColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: role.primaryButton
                        ? CgmaButton(
                            label: role.actionLabel,
                            icon: Icons.login,
                            compact: true,
                            onPressed: () => _openRole(role),
                          )
                        : CgmaButton(
                            label: role.actionLabel,
                            trailingIcon: Icons.arrow_forward,
                            compact: true,
                            variant: CgmaButtonVariant.secondary,
                            onPressed: () => _openRole(role),
                          ),
                  ),
                  const SizedBox(width: 8),
                  Tooltip(
                    message: 'Profil du rôle',
                    child: Material(
                      color: CgmaColors.surfaceContainerLowest,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(CgmaRadius.base),
                        side: const BorderSide(
                          color: CgmaColors.outlineVariant,
                        ),
                      ),
                      child: InkWell(
                        onTap: () =>
                            Navigator.of(context).pushNamed(role.profileRoute),
                        borderRadius: BorderRadius.circular(CgmaRadius.base),
                        child: const SizedBox(
                          width: 36,
                          height: 36,
                          child: Icon(
                            Icons.badge_outlined,
                            size: 18,
                            color: CgmaColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _authPanel(BuildContext context, bool mobile) {
    final loginTab = _modeTab(
      'Connexion',
      !_registerMode,
      () => setState(() => _registerMode = false),
    );
    final registerTab = _modeTab(
      'Inscription',
      _registerMode,
      () => setState(() => _registerMode = true),
    );
    return CgmaCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Espace sélectionné',
                      style: AppText.labelSm.copyWith(
                        color: CgmaColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(_selected.name, style: AppText.titleLg),
                  ],
                ),
              ),
              if (!mobile)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: CgmaColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(CgmaRadius.base),
                        border: Border.all(color: CgmaColors.outlineVariant),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [loginTab, registerTab],
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: 'Fermer le panneau',
                      onPressed: () => setState(() => _selected = _roles[1]),
                      icon: const Icon(Icons.close, size: 18),
                    ),
                  ],
                ),
            ],
          ),
          if (mobile) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: CgmaColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(CgmaRadius.base),
                    border: Border.all(color: CgmaColors.outlineVariant),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [loginTab, registerTab],
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Fermer le panneau',
                  onPressed: () => setState(() => _selected = _roles[1]),
                  icon: const Icon(Icons.close, size: 18),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          if (_registerMode) ...[
            if (mobile) ...[
              _fieldLabel('Nom complet ou Coopérative'),
              CgmaInput(
                controller: _nameController,
                hint: 'Ex. Coopérative Ntoum Vivriers',
                prefixIcon: Icons.badge_outlined,
              ),
              const SizedBox(height: 14),
              _fieldLabel('Antenne provinciale'),
              CgmaDropdown(
                value: _antenne,
                options: _antennas,
                onChanged: (v) => setState(() => _antenne = v),
              ),
            ] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldLabel('Nom complet ou Coopérative'),
                        CgmaInput(
                          controller: _nameController,
                          hint: 'Ex. Coopérative Ntoum Vivriers',
                          prefixIcon: Icons.badge_outlined,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldLabel('Antenne provinciale'),
                        CgmaDropdown(
                          value: _antenne,
                          options: _antennas,
                          onChanged: (v) => setState(() => _antenne = v),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 14),
          ],
          if (mobile) ...[
            _fieldLabel('Identifiant / Téléphone'),
            CgmaInput(
              controller: _idController,
              hint: 'Ex. coop.ntoum@cgma.ga ou +241 06 00 00 00',
              prefixIcon: Icons.person_outline,
            ),
            const SizedBox(height: 14),
            _fieldLabel('Mot de passe'),
            _passwordField(),
            if (!_registerMode) ...[
              const SizedBox(height: 14),
              _fieldLabel('Code MFA / OTP', hint: 'optionnel pour le Public'),
              CgmaInput(
                controller: _mfaController,
                hint: '6 chiffres',
                prefixIcon: Icons.shield_outlined,
                keyboardType: TextInputType.number,
              ),
            ],
            if (_registerMode) ...[
              const SizedBox(height: 14),
              _fieldLabel('Confirmer le mot de passe'),
              CgmaInput(
                controller: _confirmController,
                hint: 'Retapez le mot de passe',
                obscureText: true,
                prefixIcon: Icons.lock_outline,
              ),
            ],
            const SizedBox(height: 16),
            CgmaButton(
              label: _registerMode ? 'Ouvrir la session' : 'Ouvrir la session',
              trailingIcon: Icons.arrow_forward,
              expand: true,
              onPressed: _openSession,
            ),
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _fieldLabel('Identifiant / Téléphone'),
                      CgmaInput(
                        controller: _idController,
                        hint: 'Ex. coop.ntoum@cgma.ga ou +241 06 00 00 00',
                        prefixIcon: Icons.person_outline,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [_fieldLabel('Mot de passe'), _passwordField()],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: _registerMode ? 3 : 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: _registerMode
                        ? [
                            _fieldLabel('Confirmer le mot de passe'),
                            CgmaInput(
                              controller: _confirmController,
                              hint: 'Retapez le mot de passe',
                              obscureText: true,
                              prefixIcon: Icons.lock_outline,
                            ),
                          ]
                        : [
                            _fieldLabel('Code MFA / OTP', hint: 'optionnel'),
                            CgmaInput(
                              controller: _mfaController,
                              hint: '6 chiffres',
                              prefixIcon: Icons.shield_outlined,
                              keyboardType: TextInputType.number,
                            ),
                          ],
                  ),
                ),
                const SizedBox(width: 16),
                CgmaButton(
                  label: 'Ouvrir la session',
                  trailingIcon: Icons.arrow_forward,
                  onPressed: _openSession,
                ),
              ],
            ),
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 8,
            children: [
              CgmaCheckRow(
                value: _stayConnected,
                onChanged: (v) => setState(() => _stayConnected = v),
                label: 'Maintenir la session active sur cet appareil',
                padding: EdgeInsets.zero,
              ),
              InkWell(
                onTap: () =>
                    Navigator.of(context).pushNamed(Routes.securityMfa),
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.lock_reset,
                        size: 16,
                        color: CgmaColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Mot de passe oublié / Enrôlement MFA',
                        style: AppText.labelSm.copyWith(
                          color: CgmaColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _modeTab(String label, bool selected, VoidCallback onTap) {
    return Material(
      color: selected ? CgmaColors.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            label,
            style: AppText.labelSm.copyWith(
              color: selected
                  ? CgmaColors.onPrimary
                  : CgmaColors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  Widget _passwordField() {
    return CgmaInput(
      controller: _passwordController,
      hint: '••••••••',
      obscureText: _obscure,
      prefixIcon: Icons.lock_outline,
      suffixIcon: IconButton(
        tooltip: _obscure ? 'Afficher' : 'Masquer',
        icon: Icon(
          _obscure ? Icons.visibility : Icons.visibility_off,
          size: 18,
        ),
        onPressed: () => setState(() => _obscure = !_obscure),
      ),
    );
  }

  Widget _fieldLabel(String text, {String? hint}) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: FieldLabel(text, hint: hint),
  );
}
