import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

class _Formation {
  _Formation({
    required this.title,
    required this.category,
    required this.level,
    required this.duration,
    required this.capacity,
    required this.published,
  });

  String title;
  String category;
  final String level;
  String duration;
  int capacity;
  bool published;
}

class _SessionRow {
  _SessionRow({
    required this.reference,
    required this.formation,
    required this.date,
    required this.antenne,
    required this.trainer,
    required this.enrolled,
    required this.seats,
    required this.open,
  });

  final String reference;
  final String formation;
  final String date;
  final String antenne;
  final String trainer;
  final int enrolled;
  final int seats;
  bool open;
}

class _Inscription {
  _Inscription({
    required this.member,
    required this.cooperative,
    required this.session,
    required this.date,
    required this.status,
  });

  final String member;
  final String cooperative;
  final String session;
  final String date;
  String status;
}

class _Attestation {
  _Attestation({
    required this.reference,
    required this.member,
    required this.formation,
    required this.date,
    this.revoked = false,
  });

  final String reference;
  final String member;
  final String formation;
  final String date;
  bool revoked;
}

class _FormationDraft {
  const _FormationDraft({
    required this.title,
    required this.category,
    required this.duration,
    required this.capacity,
    required this.published,
  });

  final String title;
  final String category;
  final String duration;
  final int capacity;
  final bool published;
}

class _InscriptionDraft {
  const _InscriptionDraft({required this.member, required this.session});

  final String member;
  final String session;
}

const _categoryOptions = <String>['Conduite', 'Sécurité', 'Maintenance'];
const _publicationOptions = <String>['Publiée', 'Brouillon'];

class AdminFormationsScreen extends StatefulWidget {
  const AdminFormationsScreen({super.key});

  @override
  State<AdminFormationsScreen> createState() => _AdminFormationsScreenState();
}

class _AdminFormationsScreenState extends State<AdminFormationsScreen> {
  final List<_Formation> _formations = [
    _Formation(
      title: 'Conduite Tracteur & Sécurité',
      category: 'Conduite',
      level: 'Intermédiaire',
      duration: '3 jours',
      capacity: 24,
      published: true,
    ),
    _Formation(
      title: 'Sécurité & Attelages portés',
      category: 'Sécurité',
      level: 'Débutant',
      duration: '2 jours',
      capacity: 18,
      published: true,
    ),
    _Formation(
      title: 'Maintenance préventive GMAO',
      category: 'Maintenance',
      level: 'Avancé',
      duration: '2 jours',
      capacity: 16,
      published: false,
    ),
  ];

  final List<_SessionRow> _sessions = [
    _SessionRow(
      reference: 'SES-2026-031',
      formation: 'Conduite Tracteur & Sécurité',
      date: '19/01/2027',
      antenne: 'Estuaire (Ntoum)',
      trainer: 'M. Bekale',
      enrolled: 18,
      seats: 24,
      open: true,
    ),
    _SessionRow(
      reference: 'SES-2026-032',
      formation: 'Sécurité & Attelages portés',
      date: '26/01/2027',
      antenne: 'Woleu-Ntem (Oyem)',
      trainer: 'S. Nguema',
      enrolled: 12,
      seats: 18,
      open: true,
    ),
    _SessionRow(
      reference: 'SES-2026-029',
      formation: 'Conduite Tracteur & Sécurité',
      date: '08/12/2026',
      antenne: 'Ngounié (Mouila)',
      trainer: 'M. Bekale',
      enrolled: 24,
      seats: 24,
      open: false,
    ),
    _SessionRow(
      reference: 'SES-2026-030',
      formation: 'Sécurité & Attelages portés',
      date: '15/12/2026',
      antenne: 'Haut-Ogooué (Franceville)',
      trainer: 'S. Nguema',
      enrolled: 9,
      seats: 18,
      open: false,
    ),
  ];

  final List<_Inscription> _inscriptions = [
    _Inscription(
      member: 'J.-B. Ndong',
      cooperative: 'Coopérative Ntoum Vivriers',
      session: 'SES-2026-031',
      date: '05/01/2027',
      status: 'En attente',
    ),
    _Inscription(
      member: 'M.-C. Obame',
      cooperative: 'Coopérative Ntoum Vivriers',
      session: 'SES-2026-031',
      date: '06/01/2027',
      status: 'Validée',
    ),
    _Inscription(
      member: 'S. Ella',
      cooperative: 'Coopérative Kang Nord',
      session: 'SES-2026-032',
      date: '07/01/2027',
      status: 'En attente',
    ),
    _Inscription(
      member: 'P. Mba',
      cooperative: 'Coopérative Oyem Agricole',
      session: 'SES-2026-032',
      date: '08/01/2027',
      status: 'Refusée',
    ),
    _Inscription(
      member: 'A. Biyogho',
      cooperative: 'Coopérative Mouila Sud',
      session: 'SES-2026-029',
      date: '01/12/2026',
      status: 'Validée',
    ),
    _Inscription(
      member: 'L. Ondo',
      cooperative: 'Coopérative Franceville Est',
      session: 'SES-2026-030',
      date: '02/12/2026',
      status: 'En attente',
    ),
  ];

  final List<_Attestation> _attestations = [
    _Attestation(
      reference: 'CGMA-FOR-2026-0418',
      member: 'J.-B. Ndong',
      formation: 'Conduite Tracteur & Sécurité',
      date: '15/11/2026',
    ),
    _Attestation(
      reference: 'CGMA-FOR-2026-0392',
      member: 'M.-C. Obame',
      formation: 'Sécurité & Attelages portés',
      date: '02/12/2026',
    ),
    _Attestation(
      reference: 'CGMA-FOR-2025-0114',
      member: 'S. Ella',
      formation: 'Conduite Tracteur & Sécurité',
      date: '10/11/2026',
      revoked: true,
    ),
  ];

  int _section = 0;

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
        PortalNavItem(label: 'Formations', route: Routes.adminFormations, icon: Icons.school_outlined),
      ],
      activeLabel: 'Formations',
      accountName: 'K. Mbourou',
      accountRole: 'Admin Système · NOC Siège',
      onAccountTap: () => Navigator.of(context).pushReplacementNamed(Routes.profileAdmin),
      footerLeft: 'CGMA — Centre Gabonais de Machinisme Agricole · Administration Système',
      footerRight: 'Formations · Backoffice métier · Libreville, Gabon',
      banner: PageBanner(
        leading: const BannerEyebrow(
          'Catalogue & sessions · Certifications QR',
          icon: Icons.school_outlined,
          tone: CgmaBadgeTone.success,
        ),
        title: 'Formations & certifications',
        subtitle:
            'Gestion du catalogue de formations, des sessions par antenne, des inscriptions des membres et des attestations certifiées.',
        trailing: CgmaButton(
          label: 'Nouvelle formation',
          icon: Icons.add,
          onPressed: () => _openFormationDialog(),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildKpis(),
          ContentSection(
            vertical: 40,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilterPills(
                  key: ValueKey(_section),
                  labels: const [
                    'Catalogue (3)',
                    'Sessions (4)',
                    'Inscriptions (37)',
                    'Attestations (12)',
                  ],
                  initialIndex: _section,
                  onChanged: (index) => setState(() => _section = index),
                ),
                const SizedBox(height: 24),
                switch (_section) {
                  0 => _buildCatalogue(),
                  1 => _buildSessions(),
                  2 => _buildInscriptions(),
                  _ => _buildAttestations(),
                },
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
            label: 'Formations au catalogue',
            footnote: '2 publiées · 1 brouillon',
            value: '3',
            icon: Icons.menu_book_outlined,
            compactValue: true,
          ),
          KpiCard(
            label: 'Sessions ouvertes',
            footnote: 'Estuaire & Woleu-Ntem',
            value: '4',
            icon: Icons.event_available_outlined,
            compactValue: true,
          ),
          KpiCard(
            label: 'Inscrits (toutes sessions)',
            footnote: '37 membres · 63 places pourvues',
            value: '37',
            icon: Icons.groups_outlined,
            compactValue: true,
          ),
          KpiCard(
            label: 'Attestations émises',
            footnote: 'QR vérifiable · 1 révoquée',
            value: '12',
            icon: Icons.workspace_premium_outlined,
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
      runSpacing: 12,
      children: [text, trailing],
    );
  }

  CgmaBadgeTone _categoryTone(String category) => switch (category) {
    'Conduite' => CgmaBadgeTone.info,
    'Sécurité' => CgmaBadgeTone.teal,
    'Maintenance' => CgmaBadgeTone.plum,
    _ => CgmaBadgeTone.neutral,
  };

  Widget _buildCatalogue() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionHeading(
          title: 'Catalogue des formations',
          subtitle:
              'Modules homologués dispensés par les formateurs habilités des fermes-écoles et antennes provinciales.',
          trailing: CgmaButton(
            label: 'Nouvelle formation',
            icon: Icons.add,
            compact: true,
            onPressed: () => _openFormationDialog(),
          ),
        ),
        const SizedBox(height: 16),
        CgmaTable(
          headers: const ['Formation', 'Catégorie', 'Durée', 'Niveau', 'Capacité', 'Statut', 'Actions'],
          flex: const [4, 2, 1, 2, 1, 2, 3],
          minWidth: 1080,
          rows: [for (var i = 0; i < _formations.length; i++) _formationRow(i)],
        ),
      ],
    );
  }

  List<Widget> _formationRow(int index) {
    final formation = _formations[index];
    return [
      cellStack(formation.title, secondary: 'Ferme-école · formateur habilité'),
      CgmaBadge(formation.category, tone: _categoryTone(formation.category)),
      Text(formation.duration, style: AppText.bodyMd),
      Text(formation.level, style: AppText.bodyMd),
      Text('${formation.capacity} places', style: AppText.monoMd),
      CgmaBadge(
        formation.published ? 'Publiée' : 'Brouillon',
        tone: formation.published ? CgmaBadgeTone.success : CgmaBadgeTone.neutral,
      ),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          CgmaButton(
            label: 'Modifier',
            variant: CgmaButtonVariant.secondary,
            compact: true,
            onPressed: () => _openFormationDialog(index: index),
          ),
          CgmaButton(
            label: formation.published ? 'Dépublier' : 'Publier',
            variant: formation.published ? CgmaButtonVariant.danger : CgmaButtonVariant.primary,
            compact: true,
            onPressed: () => _toggleFormation(index),
          ),
        ],
      ),
    ];
  }

  Widget _buildSessions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionHeading(
          title: 'Sessions par antenne',
          subtitle:
              'Planification des sessions dans les antennes provinciales et suivi des places pourvues par formateur.',
        ),
        const SizedBox(height: 16),
        CgmaTable(
          headers: const [
            'Référence',
            'Formation',
            'Date',
            'Antenne',
            'Formateur',
            'Inscrits / Places',
            'Statut',
            'Actions',
          ],
          flex: const [2, 3, 2, 3, 2, 2, 2, 2],
          minWidth: 1240,
          rows: [for (var i = 0; i < _sessions.length; i++) _sessionRow(i)],
        ),
      ],
    );
  }

  List<Widget> _sessionRow(int index) {
    final session = _sessions[index];
    final ratio = session.enrolled / session.seats;
    return [
      Text(
        session.reference,
        style: AppText.monoMd.copyWith(fontWeight: FontWeight.w600),
      ),
      Text(session.formation, style: AppText.labelLg),
      Text(session.date, style: AppText.monoMd),
      Text(session.antenne, style: AppText.bodyMd),
      Text(session.trainer, style: AppText.bodyMd),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('${session.enrolled}/${session.seats}', style: AppText.monoMd),
          const SizedBox(height: 5),
          SizedBox(
            width: 92,
            child: CgmaProgressBar(
              value: ratio,
              height: 6,
              color: ratio >= 1 ? CgmaColors.warning : CgmaColors.primary,
            ),
          ),
        ],
      ),
      CgmaBadge(
        session.open ? 'Ouverte' : 'Clôturée',
        tone: session.open ? CgmaBadgeTone.success : CgmaBadgeTone.neutral,
        icon: session.open ? Icons.lock_open_outlined : Icons.lock_outline,
      ),
      CgmaButton(
        label: session.open ? 'Clôturer' : 'Ouvrir',
        variant: session.open ? CgmaButtonVariant.secondary : CgmaButtonVariant.primary,
        compact: true,
        onPressed: () => _toggleSession(index),
      ),
    ];
  }

  Widget _buildInscriptions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionHeading(
          title: 'Inscriptions des membres',
          subtitle: 'Demandes déposées par les coopératives, à valider ou refuser par l\'administration.',
          trailing: CgmaButton(
            label: 'Nouvelle inscription',
            icon: Icons.person_add_alt_1_outlined,
            compact: true,
            onPressed: () => _openInscriptionDialog(),
          ),
        ),
        const SizedBox(height: 16),
        CgmaTable(
          headers: const ['Membre', 'Coopérative', 'Session', 'Date', 'Statut', 'Actions'],
          flex: const [3, 3, 2, 2, 2, 3],
          minWidth: 1040,
          rows: [for (var i = 0; i < _inscriptions.length; i++) _inscriptionRow(i)],
        ),
      ],
    );
  }

  List<Widget> _inscriptionRow(int index) {
    final inscription = _inscriptions[index];
    return [
      Text(inscription.member, style: AppText.labelLg),
      Text(inscription.cooperative, style: AppText.bodyMd),
      Text(inscription.session, style: AppText.monoMd),
      Text(inscription.date, style: AppText.monoMd),
      statusBadge(inscription.status),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          CgmaButton(
            label: 'Valider',
            compact: true,
            onPressed: inscription.status == 'Validée'
                ? null
                : () => _decideInscription(index, 'Validée'),
          ),
          CgmaButton(
            label: 'Refuser',
            variant: CgmaButtonVariant.danger,
            compact: true,
            onPressed: inscription.status == 'Refusée'
                ? null
                : () => _decideInscription(index, 'Refusée'),
          ),
        ],
      ),
    ];
  }

  Widget _buildAttestations() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionHeading(
          title: 'Attestations certifiées',
          subtitle:
              'Attestations émises à l\'issue des formations, vérifiables par QR code et révocables en cas d\'incident.',
        ),
        const SizedBox(height: 16),
        CgmaTable(
          headers: const ['Membre', 'Formation', 'Émise le', 'QR', 'Statut', 'Actions'],
          flex: const [3, 4, 2, 2, 2, 3],
          minWidth: 1040,
          rows: [for (var i = 0; i < _attestations.length; i++) _attestationRow(i)],
        ),
      ],
    );
  }

  List<Widget> _attestationRow(int index) {
    final attestation = _attestations[index];
    return [
      cellStack(attestation.member, secondary: attestation.reference),
      Text(attestation.formation, style: AppText.bodyMd),
      Text(attestation.date, style: AppText.monoMd),
      const CgmaBadge('QR vérifiable', tone: CgmaBadgeTone.teal, icon: Icons.qr_code_2),
      CgmaBadge(
        attestation.revoked ? 'Révoquée' : 'Valide',
        tone: attestation.revoked ? CgmaBadgeTone.danger : CgmaBadgeTone.success,
      ),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          CgmaButton(
            label: 'Télécharger QR',
            variant: CgmaButtonVariant.secondary,
            compact: true,
            onPressed: () => _downloadQr(attestation),
          ),
          CgmaButton(
            label: 'Révoquer',
            variant: CgmaButtonVariant.danger,
            compact: true,
            onPressed: attestation.revoked ? null : () => _revokeAttestation(index),
          ),
        ],
      ),
    ];
  }

  void _toggleFormation(int index) {
    final formation = _formations[index];
    setState(() => formation.published = !formation.published);
    showCgmaMessage(
      context,
      formation.published
          ? '« ${formation.title} » publiée au catalogue.'
          : '« ${formation.title} » dépubliée · visible uniquement en backoffice.',
    );
  }

  void _toggleSession(int index) {
    final session = _sessions[index];
    setState(() => session.open = !session.open);
    showCgmaMessage(
      context,
      '${session.reference} : session ${session.open ? 'ouverte aux inscriptions' : 'clôturée'}.',
    );
  }

  void _decideInscription(int index, String decision) {
    final inscription = _inscriptions[index];
    setState(() => inscription.status = decision);
    showCgmaMessage(
      context,
      '${inscription.member} · décision « $decision » enregistrée pour ${inscription.session}.',
    );
  }

  void _downloadQr(_Attestation attestation) {
    showCgmaMessage(
      context,
      'QR ${attestation.reference} généré · téléchargement simulé pour ${attestation.member}.',
    );
  }

  void _revokeAttestation(int index) {
    final attestation = _attestations[index];
    setState(() => attestation.revoked = true);
    showCgmaMessage(context, 'Attestation ${attestation.reference} révoquée · QR invalidé.');
  }

  Future<void> _openFormationDialog({int? index}) async {
    final draft = await showDialog<_FormationDraft>(
      context: context,
      builder: (context) => _FormationDialog(
        initial: index == null ? null : _formations[index],
      ),
    );
    if (draft == null || !mounted) return;
    setState(() {
      if (index == null) {
        _formations.add(
          _Formation(
            title: draft.title,
            category: draft.category,
            level: 'Débutant',
            duration: draft.duration,
            capacity: draft.capacity,
            published: draft.published,
          ),
        );
      } else {
        final formation = _formations[index];
        formation
          ..title = draft.title
          ..category = draft.category
          ..duration = draft.duration
          ..capacity = draft.capacity
          ..published = draft.published;
      }
      _section = 0;
    });
    showCgmaMessage(
      context,
      index == null
          ? 'Formation « ${draft.title} » créée au catalogue.'
          : 'Formation « ${draft.title} » mise à jour.',
    );
  }

  Future<void> _openInscriptionDialog() async {
    final openSessions = _sessions.where((session) => session.open).toList();
    final source = openSessions.isEmpty ? _sessions : openSessions;
    final options = [
      for (final session in source) '${session.reference} · ${session.formation}',
    ];
    final draft = await showDialog<_InscriptionDraft>(
      context: context,
      builder: (context) => _InscriptionDialog(sessionOptions: options),
    );
    if (draft == null || !mounted) return;
    setState(() {
      _inscriptions.insert(
        0,
        _Inscription(
          member: draft.member,
          cooperative: 'À rattacher',
          session: draft.session.split(' · ').first,
          date: '18/12/2026',
          status: 'En attente',
        ),
      );
      _section = 2;
    });
    showCgmaMessage(context, 'Inscription de ${draft.member} enregistrée · statut En attente.');
  }
}

class _FormationDialog extends StatefulWidget {
  const _FormationDialog({this.initial});

  final _Formation? initial;

  @override
  State<_FormationDialog> createState() => _FormationDialogState();
}

class _FormationDialogState extends State<_FormationDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _durationController;
  late final TextEditingController _capacityController;
  late String _category;
  late String _status;
  String? _error;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _titleController = TextEditingController(text: initial?.title ?? '');
    _durationController = TextEditingController(text: initial?.duration ?? '2 jours');
    _capacityController = TextEditingController(text: initial?.capacity.toString() ?? '20');
    _category = initial?.category ?? _categoryOptions.first;
    _status = initial == null
        ? _publicationOptions.first
        : (initial.published ? 'Publiée' : 'Brouillon');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _durationController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _titleController.text.trim();
    final duration = _durationController.text.trim();
    final capacity = int.tryParse(_capacityController.text.trim());
    if (title.isEmpty || duration.isEmpty || capacity == null || capacity <= 0) {
      setState(() => _error = 'Renseignez un intitulé, une durée et une capacité valide (> 0).');
      return;
    }
    Navigator.of(context).pop(
      _FormationDraft(
        title: title,
        category: _category,
        duration: duration,
        capacity: capacity,
        published: _status == 'Publiée',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: CgmaColors.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(CgmaRadius.md)),
      title: Text(
        widget.initial == null ? 'Nouvelle formation' : 'Modifier la formation',
        style: AppText.titleLg,
      ),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              _field(
                'Intitulé de la formation',
                CgmaInput(
                  controller: _titleController,
                  hint: 'Ex. Conduite Tracteur & Sécurité',
                ),
              ),
              _field(
                'Catégorie',
                CgmaDropdown(
                  value: _category,
                  options: _categoryOptions,
                  icon: Icons.category_outlined,
                  onChanged: (value) => setState(() => _category = value),
                ),
              ),
              _field(
                'Durée',
                CgmaInput(controller: _durationController, hint: 'Ex. 3 jours'),
              ),
              _field(
                'Capacité (places)',
                CgmaInput(
                  controller: _capacityController,
                  keyboardType: TextInputType.number,
                  hint: 'Ex. 24',
                ),
              ),
              _field(
                'Statut de publication',
                CgmaDropdown(
                  value: _status,
                  options: _publicationOptions,
                  icon: Icons.visibility_outlined,
                  onChanged: (value) => setState(() => _status = value),
                ),
              ),
              if (_error != null)
                Text(
                  _error!,
                  style: AppText.labelSm.copyWith(color: CgmaColors.error),
                ),
            ],
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      actions: [
        CgmaButton(
          label: 'Annuler',
          variant: CgmaButtonVariant.text,
          onPressed: () => Navigator.of(context).pop(),
        ),
        CgmaButton(
          label: widget.initial == null ? 'Créer la formation' : 'Enregistrer',
          icon: Icons.save_outlined,
          onPressed: _submit,
        ),
      ],
    );
  }

  Widget _field(String label, Widget field) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: AppText.labelSm),
          const SizedBox(height: 6),
          field,
        ],
      ),
    );
  }
}

class _InscriptionDialog extends StatefulWidget {
  const _InscriptionDialog({required this.sessionOptions});

  final List<String> sessionOptions;

  @override
  State<_InscriptionDialog> createState() => _InscriptionDialogState();
}

class _InscriptionDialogState extends State<_InscriptionDialog> {
  final TextEditingController _memberController = TextEditingController();
  late String _session = widget.sessionOptions.isEmpty
      ? 'Aucune session ouverte'
      : widget.sessionOptions.first;
  String? _error;

  @override
  void dispose() {
    _memberController.dispose();
    super.dispose();
  }

  void _submit() {
    final member = _memberController.text.trim();
    if (member.isEmpty) {
      setState(() => _error = 'Renseignez le nom du membre à inscrire.');
      return;
    }
    Navigator.of(context).pop(_InscriptionDraft(member: member, session: _session));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: CgmaColors.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(CgmaRadius.md)),
      title: Text('Nouvelle inscription', style: AppText.titleLg),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Membre', style: AppText.labelSm),
              const SizedBox(height: 6),
              CgmaInput(
                controller: _memberController,
                hint: 'Ex. J.-B. Ndong',
                prefixIcon: Icons.person_outline,
              ),
              const SizedBox(height: 14),
              Text('Session', style: AppText.labelSm),
              const SizedBox(height: 6),
              CgmaDropdown(
                value: _session,
                options: widget.sessionOptions,
                icon: Icons.event_outlined,
                onChanged: (value) => setState(() => _session = value),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(
                  _error!,
                  style: AppText.labelSm.copyWith(color: CgmaColors.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      actions: [
        CgmaButton(
          label: 'Annuler',
          variant: CgmaButtonVariant.text,
          onPressed: () => Navigator.of(context).pop(),
        ),
        CgmaButton(label: 'Inscrire', icon: Icons.person_add_alt_1_outlined, onPressed: _submit),
      ],
    );
  }
}
