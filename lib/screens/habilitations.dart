import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

const _portalLabel = "Portail Responsable d'antenne";
const _topBarText = "CGMA · Portail Responsable d'antenne · Antenne de l'Estuaire (Libreville / Ntoum)";
const _accountName = 'Sylvain Ondo';
const _accountRole = 'Responsable · Estuaire';

const _agentOptions = <String>[
  'Kévin Mintsa (MAT-EST-019) — Terrain',
  'Patrick Obiang (MAT-EST-014) — Caisse',
  'Brice Nzoghe (MAT-EST-021) — Maintenance',
];

const _roleOptions = <String>[
  'Magasin (Gestion pièces & stock)',
  'Formateur (Centre de formation)',
];

class _AgentRow {
  const _AgentRow({required this.name, required this.matricule, required this.role});

  final String name;
  final String matricule;
  final String role;
}

const _agents = <_AgentRow>[
  _AgentRow(name: 'Patrick Obiang', matricule: 'MAT-EST-014', role: 'Agent guichet & Caisse'),
  _AgentRow(name: 'Kévin Mintsa', matricule: 'MAT-EST-019', role: 'Agent technique terrain'),
  _AgentRow(name: 'Brice Nzoghe', matricule: 'MAT-EST-021', role: 'Technicien maintenance'),
  _AgentRow(name: 'Mireille Ndong', matricule: 'MAT-EST-008', role: 'Agent senior · Co-valideur'),
  _AgentRow(name: 'Lucie Mboumba', matricule: 'MAT-EST-027', role: 'Magasinière titulaire'),
];

class _HistoryEntry {
  const _HistoryEntry({required this.title, required this.detail, required this.time});

  final String title;
  final String detail;
  final String time;
}

const _historySeed = <_HistoryEntry>[
  _HistoryEntry(
    title: 'Suspension Magasin — Patrick Obiang',
    detail: 'Motif : séparation stricte Caisse / Magasin (§4.4) · Validé par Sylvain Ondo',
    time: '17/12/2026 · 09:14',
  ),
  _HistoryEntry(
    title: 'Attribution Formateur — Mireille Ndong',
    detail: 'Module Sécurité & Attelage · Certificat vérifié par Sylvain Ondo',
    time: '14/12/2026 · 16:40',
  ),
  _HistoryEntry(
    title: 'Vérification profil — Kévin Mintsa',
    detail: "Agrément formateur conduite 90 CV renouvelé jusqu'au 12/12/2027",
    time: '12/12/2026 · 11:05',
  ),
  _HistoryEntry(
    title: 'Révocation Magasin — Jean Emane',
    detail: "Motif : mutation vers l'antenne du Woleu-Ntem · Clôture accès stock",
    time: '02/12/2026 · 08:30',
  ),
];

String _newStamp() {
  final now = DateTime.now();
  String two(int v) => v.toString().padLeft(2, '0');
  return '17/12/2026 · ${two(now.hour)}:${two(now.minute)}';
}

class HabilitationsScreen extends StatefulWidget {
  const HabilitationsScreen({super.key});

  @override
  State<HabilitationsScreen> createState() => _HabilitationsScreenState();
}

class _HabilitationsScreenState extends State<HabilitationsScreen> {
  int _filter = 0;
  String _assignAgent = _agentOptions.first;
  String _assignRole = _roleOptions.first;

  final Map<String, String> _magasin = {
    'Patrick Obiang': 'Suspendu (§4.4)',
    'Kévin Mintsa': 'Non attribué',
    'Brice Nzoghe': 'Actif (Pièces)',
    'Mireille Ndong': 'Bloqué (§4.4)',
    'Lucie Mboumba': 'Actif (Complet)',
  };

  final Map<String, String> _formateur = {
    'Patrick Obiang': 'Non attribué',
    'Kévin Mintsa': 'Actif (Conduite)',
    'Brice Nzoghe': 'Non attribué',
    'Mireille Ndong': 'Actif (Sécurité)',
    'Lucie Mboumba': 'Non attribué',
  };

  final Map<String, String> _verification = {
    'Patrick Obiang': 'Vérifié · 10/12/2026',
    'Kévin Mintsa': 'Vérifié · 12/12/2026',
    'Brice Nzoghe': 'Vérifié · 05/12/2026',
    'Mireille Ndong': 'Vérifié · 14/12/2026',
    'Lucie Mboumba': 'À renouveler (22 j)',
  };

  late final List<_HistoryEntry> _history = List.of(_historySeed);

  bool get _conflict => _assignAgent.startsWith('Patrick Obiang') && _assignRole.startsWith('Magasin');

  void _prependHistory(String title, String detail) {
    _history.insert(0, _HistoryEntry(title: title, detail: detail, time: _newStamp()));
  }

  bool _matchesFilter(_AgentRow agent) {
    switch (_filter) {
      case 1:
        final value = _magasin[agent.name] ?? '';
        return value != 'Non attribué' && !value.startsWith('Bloqué');
      case 2:
        return (_formateur[agent.name] ?? 'Non attribué') != 'Non attribué';
      case 3:
        return (_verification[agent.name] ?? '').startsWith('À renouveler');
      default:
        return true;
    }
  }

  void _assign() {
    final agentName = _assignAgent.split(' (').first;
    if (_conflict) {
      showCgmaMessage(context, 'Attribution bloquée : cumul Caisse / Magasin interdit (§4.4).');
      return;
    }
    final isMagasin = _assignRole.startsWith('Magasin');
    final right = isMagasin ? 'Magasin' : 'Formateur';
    setState(() {
      _prependHistory(
        'Attribution $right — $agentName',
        isMagasin
            ? 'Gestion pièces & stock · Validé par Sylvain Ondo'
            : 'Centre de formation · Certificat vérifié par Sylvain Ondo',
      );
      if (isMagasin) {
        final current = _magasin[agentName] ?? '';
        if (current.isEmpty || !current.startsWith('Actif')) {
          _magasin[agentName] = 'Actif (Pièces)';
        }
      } else {
        final current = _formateur[agentName] ?? '';
        if (current.isEmpty || !current.startsWith('Actif')) {
          _formateur[agentName] = 'Actif (Sécurité)';
        }
      }
    });
    showCgmaMessage(context, "Habilitation enregistrée et journalisée dans l'historique d'audit.");
  }

  void _suspend(_AgentRow agent) {
    final name = agent.name;
    final magasinActive = (_magasin[name] ?? '').startsWith('Actif');
    final formateurActive = (_formateur[name] ?? '').startsWith('Actif');
    if (magasinActive) {
      setState(() {
        _magasin[name] = 'Suspendu';
        _prependHistory(
          'Suspension Magasin — $name',
          'Motif : contrôle de la séparation des tâches (§4.4) · Validé par Sylvain Ondo',
        );
      });
      showCgmaMessage(context, 'Habilitation Magasin suspendue pour $name.');
    } else if (formateurActive) {
      setState(() {
        _formateur[name] = 'Suspendu';
        _prependHistory(
          'Suspension Formateur — $name',
          'Motif : contrôle des habilitations terrain · Validé par Sylvain Ondo',
        );
      });
      showCgmaMessage(context, 'Habilitation Formateur suspendue pour $name.');
    } else {
      showCgmaMessage(context, 'Aucune habilitation active à suspendre pour $name.');
    }
  }

  void _revoke(_AgentRow agent) {
    final name = agent.name;
    final magasinActive = (_magasin[name] ?? '').startsWith('Actif');
    final formateurActive = (_formateur[name] ?? '').startsWith('Actif');
    if (magasinActive) {
      setState(() {
        _magasin[name] = 'Révoqué';
        _prependHistory(
          'Révocation Magasin — $name',
          'Motif : retrait des droits Magasin · Validé par Sylvain Ondo',
        );
      });
      showCgmaMessage(context, 'Habilitation Magasin révoquée pour $name.');
    } else if (formateurActive) {
      setState(() {
        _formateur[name] = 'Révoqué';
        _prependHistory(
          'Révocation Formateur — $name',
          'Motif : retrait des droits Formateur · Validé par Sylvain Ondo',
        );
      });
      showCgmaMessage(context, 'Habilitation Formateur révoquée pour $name.');
    } else {
      showCgmaMessage(context, 'Aucune habilitation active à révoquer pour $name.');
    }
  }

  void _verifyLucie() {
    setState(() {
      _verification['Lucie Mboumba'] = 'Vérifié · 17/12/2026';
      _prependHistory(
        'Vérification profil — Lucie Mboumba',
        "Certification magasinage renouvelée jusqu'au 17/12/2027",
      );
    });
    showCgmaMessage(context, 'Profil de Lucie Mboumba vérifié · certification renouvelée.');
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
      activeLabel: 'Habilitations',
      accountName: _accountName,
      accountRole: _accountRole,
      onAccountTap: () => Navigator.of(context).pushReplacementNamed(Routes.profileManager),
      footerLeft: "Centre Gabonais de Machines Agricoles (CGMA) · Portail Responsable d'antenne",
      footerRight: 'Gouvernance antenne & séparation des tâches · +241 01 76 42 10',
      banner: banner,
      body: body,
    );
  }

  Widget _buildBanner(bool mobile) {
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CgmaBadge(
          'Conformité §4.4 · Aucun cumul bloquant actif',
          tone: CgmaBadgeTone.success,
          icon: Icons.verified_user_outlined,
        ),
        const SizedBox(height: 14),
        Text(
          "Gestion des habilitations — Antenne de l'Estuaire",
          style: mobile ? AppText.headlineLgMobile : AppText.headlineLg,
        ),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Text(
            'Attribuez, suspendez ou révoquez les habilitations Magasin et Formateur tout en garantissant la séparation stricte des tâches.',
            style: AppText.bodyLg.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
        ),
      ],
    );
    final audit = Text(
      'Dernier audit : 17/12/2026',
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
            if (mobile) ...[header, const SizedBox(height: 10), audit] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: header),
                  const SizedBox(width: 24),
                  audit,
                ],
              ),
            const SizedBox(height: 24),
            const ResponsiveGrid(
              columns: 4,
              tabletColumns: 2,
              mobileColumns: 1,
              children: [
                KpiCard(
                  label: "Personnel de l'antenne",
                  value: '12 agents',
                  footnote: 'Profils vérifiés : 11 / 12',
                  icon: Icons.groups_outlined,
                ),
                KpiCard(
                  label: 'Habilitations Magasin',
                  value: '2 actifs',
                  footnote: '1 suspendu (règle caisse §4.4)',
                  icon: Icons.inventory_2_outlined,
                ),
                KpiCard(
                  label: 'Habilitations Formateur',
                  value: '2 actifs',
                  footnote: 'Conduite & sécurité terrain',
                  icon: Icons.school_outlined,
                ),
                KpiCard(
                  label: 'Revue des profils',
                  value: '1 à vérifier',
                  footnote: 'Échéance certification < 30 j',
                  icon: Icons.policy_outlined,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _badge(String label) => statusBadge(
        label,
        tone: label.startsWith('Vérifié') ? CgmaBadgeTone.success : null,
      );

  Widget _actionsCell(_AgentRow agent) {
    if (agent.name == 'Patrick Obiang') {
      return Text(
        'Cumul caisse bloqué',
        style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w500),
      );
    }
    if (agent.name == 'Lucie Mboumba') {
      final verified = (_verification[agent.name] ?? '').startsWith('Vérifié');
      if (verified) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle_outline, size: 16, color: CgmaColors.success),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                'Profil vérifié',
                style: AppText.labelSm.copyWith(color: CgmaColors.success, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      }
      return CgmaButton(
        label: 'Vérifier profil',
        variant: CgmaButtonVariant.secondary,
        compact: true,
        onPressed: _verifyLucie,
      );
    }
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        CgmaButton(
          label: 'Suspendre',
          variant: CgmaButtonVariant.secondary,
          compact: true,
          onPressed: () => _suspend(agent),
        ),
        CgmaButton(
          label: 'Révoquer',
          variant: CgmaButtonVariant.danger,
          compact: true,
          onPressed: () => _revoke(agent),
        ),
      ],
    );
  }

  Widget _matrixSection() {
    final list = _agents.where(_matchesFilter).toList();
    return ContentSection(
      vertical: 40,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Matrice des habilitations & vérification des profils',
            subtitle:
                'Tout agent affecté à la caisse ou à la co-validation ne peut détenir d\'habilitation Magasin active (séparation des tâches §4.4).',
            trailing: FilterPills(
              labels: const ['Tous (5)', 'Magasin', 'Formateur', 'À vérifier'],
              initialIndex: _filter,
              onChanged: (i) => setState(() => _filter = i),
            ),
          ),
          const SizedBox(height: 20),
          if (list.isEmpty)
            const OutlineBox(child: Text('Aucun agent ne correspond à ce filtre.'))
          else
            CgmaTable(
              headers: const [
                'Agent & Matricule',
                'Rôle principal',
                'Magasin',
                'Formateur',
                'Vérification profil',
                'Actions',
              ],
              flex: const [3, 3, 2, 2, 3, 3],
              minWidth: 1120,
              rows: [
                for (final agent in list)
                  [
                    cellStack(agent.name, secondary: agent.matricule),
                    Text(agent.role, style: AppText.bodyMd),
                    _badge(_magasin[agent.name] ?? 'Non attribué'),
                    _badge(_formateur[agent.name] ?? 'Non attribué'),
                    _badge(_verification[agent.name] ?? ''),
                    _actionsCell(agent),
                  ],
              ],
            ),
        ],
      ),
    );
  }

  Widget _assignCard() {
    final conflict = _conflict;
    final agent = _assignAgent.split(' (').first;
    return CgmaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Attribuer une habilitation', style: AppText.titleLg),
          const SizedBox(height: 6),
          Text(
            'Le système vérifie automatiquement les incompatibilités avant toute activation.',
            style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
          const SizedBox(height: 18),
          const FieldLabel("Agent de l'antenne"),
          const SizedBox(height: 6),
          CgmaDropdown(
            value: _assignAgent,
            options: _agentOptions,
            onChanged: (v) => setState(() => _assignAgent = v),
          ),
          const SizedBox(height: 14),
          const FieldLabel('Habilitation demandée'),
          const SizedBox(height: 6),
          CgmaDropdown(
            value: _assignRole,
            options: _roleOptions,
            onChanged: (v) => setState(() => _assignRole = v),
          ),
          const SizedBox(height: 16),
          CgmaCallout(
            tone: conflict ? CgmaBadgeTone.danger : CgmaBadgeTone.success,
            icon: conflict ? Icons.error_outline : Icons.check_circle_outline,
            child: Text(
              conflict
                  ? 'Incompatible §4.4 : cumul Caisse / Magasin interdit pour $agent.'
                  : 'Compatible §4.4 : aucune incompatibilité détectée avec le profil sélectionné.',
            ),
          ),
          const SizedBox(height: 16),
          CgmaButton(
            label: "Attribuer l'habilitation",
            icon: Icons.admin_panel_settings_outlined,
            expand: true,
            onPressed: _assign,
          ),
        ],
      ),
    );
  }

  Widget _historyCard() {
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
              Text('Historique des attributions & révocations', style: AppText.titleLg),
              const CgmaBadge('Journal immuable (§4.4)', tone: CgmaBadgeTone.outline),
            ],
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < _history.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_history[i].title, style: AppText.labelLg),
                        const SizedBox(height: 3),
                        Text(
                          _history[i].detail,
                          style: AppText.labelSm.copyWith(
                            color: CgmaColors.onSurfaceVariant,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _history[i].time,
                    style: AppText.monoMd.copyWith(fontSize: 11.5, color: CgmaColors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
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
          _matrixSection(),
          ContentSection(
            background: CgmaColors.surfaceContainerLow,
            topBorder: true,
            vertical: 40,
            child: desktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 5, child: _assignCard()),
                      const SizedBox(width: 24),
                      Expanded(flex: 7, child: _historyCard()),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _assignCard(),
                      const SizedBox(height: 24),
                      _historyCard(),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
