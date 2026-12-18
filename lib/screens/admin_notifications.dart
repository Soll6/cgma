import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

class _NotificationModel {
  _NotificationModel({
    required this.name,
    required this.channel,
    required this.audience,
    required this.updated,
    required this.active,
  });

  String name;
  String channel;
  String audience;
  final String updated;
  bool active;
}

class _HistoryEntry {
  const _HistoryEntry({
    required this.date,
    required this.model,
    required this.channel,
    required this.audience,
    required this.sent,
    required this.delivered,
    required this.status,
  });

  final String date;
  final String model;
  final String channel;
  final String audience;
  final String sent;
  final String delivered;
  final String status;
}

class _ModelDraft {
  const _ModelDraft({required this.name, required this.channel, required this.audience});

  final String name;
  final String channel;
  final String audience;
}

const _audienceOptions = <String>[
  'Tous les producteurs',
  'Coopératives Estuaire',
  'Agents d\'antenne',
  'Responsables d\'antenne',
  'Direction Générale',
];

const _channelOptions = <String>['Push FCM', 'SMS', 'E-mail'];

class AdminNotificationsScreen extends StatefulWidget {
  const AdminNotificationsScreen({super.key});

  @override
  State<AdminNotificationsScreen> createState() => _AdminNotificationsScreenState();
}

class _AdminNotificationsScreenState extends State<AdminNotificationsScreen> {
  final TextEditingController _objetController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  final List<_NotificationModel> _models = [
    _NotificationModel(
      name: 'Devis disponible',
      channel: 'Push FCM',
      audience: 'Tous les producteurs',
      updated: '17/12/2026',
      active: true,
    ),
    _NotificationModel(
      name: 'Intervention planifiée',
      channel: 'SMS',
      audience: 'Coopératives Estuaire',
      updated: '16/12/2026',
      active: true,
    ),
    _NotificationModel(
      name: 'Reçu de paiement',
      channel: 'E-mail',
      audience: 'Tous les producteurs',
      updated: '15/12/2026',
      active: true,
    ),
    _NotificationModel(
      name: 'Maintenance machine',
      channel: 'Push FCM',
      audience: 'Agents d\'antenne',
      updated: '14/12/2026',
      active: true,
    ),
    _NotificationModel(
      name: 'Pré-inscription formation',
      channel: 'E-mail',
      audience: 'Responsables d\'antenne',
      updated: '12/12/2026',
      active: true,
    ),
    _NotificationModel(
      name: 'Alerte SLA critique',
      channel: 'SMS',
      audience: 'Direction Générale',
      updated: '11/12/2026',
      active: true,
    ),
  ];

  final List<_HistoryEntry> _history = const [
    _HistoryEntry(
      date: '17/12/2026 09:12',
      model: 'Devis disponible',
      channel: 'Push FCM',
      audience: 'Tous les producteurs',
      sent: '1 842',
      delivered: '1 831',
      status: 'Délivré',
    ),
    _HistoryEntry(
      date: '16/12/2026 16:40',
      model: 'Intervention planifiée',
      channel: 'SMS',
      audience: 'Coopératives Estuaire',
      sent: '312',
      delivered: '306',
      status: 'Délivré',
    ),
    _HistoryEntry(
      date: '16/12/2026 08:05',
      model: 'Reçu de paiement',
      channel: 'E-mail',
      audience: 'Tous les producteurs',
      sent: '1 207',
      delivered: '1 194',
      status: 'Délivré',
    ),
    _HistoryEntry(
      date: '15/12/2026 14:22',
      model: 'Maintenance machine',
      channel: 'Push FCM',
      audience: 'Agents d\'antenne',
      sent: '84',
      delivered: '79',
      status: 'Partiel',
    ),
    _HistoryEntry(
      date: '14/12/2026 11:03',
      model: 'Alerte SLA critique',
      channel: 'SMS',
      audience: 'Direction Générale',
      sent: '12',
      delivered: '12',
      status: 'Délivré',
    ),
  ];

  final List<bool> _historyRead = [false, false, true, true, true];

  int _section = 0;
  String _audience = _audienceOptions.first;
  String _channel = _channelOptions.first;
  String? _lastDiffusion;
  String? _diffusionError;

  @override
  void dispose() {
    _objetController.dispose();
    _messageController.dispose();
    super.dispose();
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
        PortalNavItem(label: 'Notifications', route: Routes.adminNotifications, icon: Icons.notifications_outlined),
      ],
      activeLabel: 'Notifications',
      accountName: 'K. Mbourou',
      accountRole: 'Admin Système · NOC Siège',
      onAccountTap: () => Navigator.of(context).pushReplacementNamed(Routes.profileAdmin),
      footerLeft: 'CGMA — Centre Gabonais de Machinisme Agricole · Administration Système',
      footerRight: 'Notifications · Backoffice métier · Libreville, Gabon',
      banner: const PageBanner(
        leading: BannerEyebrow(
          'Diffusion multicanal · FCM / SMS / E-mail',
          icon: Icons.campaign_outlined,
          tone: CgmaBadgeTone.info,
        ),
        title: 'Modèles & diffusion des notifications',
        subtitle:
            'Administration des modèles de messages, des audiences et de l’historique des envois vers les portails CGMA.',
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
                  labels: const ['Modèles (6)', 'Diffusion', 'Historique'],
                  initialIndex: _section,
                  onChanged: (index) => setState(() => _section = index),
                ),
                const SizedBox(height: 24),
                switch (_section) {
                  0 => _buildModeles(),
                  1 => _buildDiffusion(),
                  _ => _buildHistorique(),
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
            label: 'Modèles actifs',
            footnote: 'Push, SMS & e-mail',
            value: '6',
            icon: Icons.tune,
            compactValue: true,
          ),
          KpiCard(
            label: 'Canaux connectés',
            footnote: 'FCM · Passerelle SMS · SMTP',
            value: '3',
            icon: Icons.alt_route,
            compactValue: true,
          ),
          KpiCard(
            label: 'Envois T4 2026',
            footnote: 'Octobre – décembre',
            value: '12 480',
            icon: Icons.outbox_outlined,
            compactValue: true,
          ),
          KpiCard(
            label: 'Taux de délivrabilité',
            footnote: '98 échecs rejoués',
            value: '99,2 %',
            icon: Icons.check_circle_outline,
            badge: 'Conforme',
            badgeTone: CgmaBadgeTone.success,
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

  Widget _field(String label, Widget field) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: AppText.labelSm),
        const SizedBox(height: 6),
        field,
      ],
    );
  }

  CgmaBadgeTone _channelTone(String channel) => switch (channel) {
    'Push FCM' => CgmaBadgeTone.info,
    'SMS' => CgmaBadgeTone.teal,
    _ => CgmaBadgeTone.plum,
  };

  IconData _channelIcon(String channel) => switch (channel) {
    'Push FCM' => Icons.notifications_active_outlined,
    'SMS' => Icons.sms_outlined,
    _ => Icons.mail_outline,
  };

  Widget _buildModeles() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionHeading(
          title: 'Modèles de messages',
          subtitle:
              'Modèles couvrant les parcours devis, intervention, paiement, maintenance, formation et SLA critique.',
          trailing: const CgmaBadge('FCM · SMS · E-mail', tone: CgmaBadgeTone.neutral),
        ),
        const SizedBox(height: 16),
        CgmaTable(
          headers: const ['Nom', 'Canal', 'Audience', 'Dernière modification', 'Statut', 'Actions'],
          flex: const [3, 2, 3, 2, 3, 3],
          minWidth: 1100,
          rows: [for (var i = 0; i < _models.length; i++) _modelRow(i)],
        ),
      ],
    );
  }

  List<Widget> _modelRow(int index) {
    final model = _models[index];
    return [
      Text(model.name, style: AppText.labelLg),
      CgmaBadge(
        model.channel,
        tone: _channelTone(model.channel),
        icon: _channelIcon(model.channel),
      ),
      Text(model.audience, style: AppText.bodyMd),
      Text(model.updated, style: AppText.monoMd),
      Wrap(
        spacing: 8,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Switch(
            value: model.active,
            onChanged: (value) => _toggleModel(index, value),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          CgmaBadge(
            model.active ? 'Actif' : 'Inactif',
            tone: model.active ? CgmaBadgeTone.success : CgmaBadgeTone.neutral,
          ),
        ],
      ),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          CgmaButton(
            label: 'Modifier',
            variant: CgmaButtonVariant.secondary,
            compact: true,
            onPressed: () => _openModelDialog(index),
          ),
          CgmaButton(
            label: model.active ? 'Désactiver' : 'Activer',
            variant: model.active ? CgmaButtonVariant.danger : CgmaButtonVariant.primary,
            compact: true,
            onPressed: () => _toggleModel(index, !model.active),
          ),
        ],
      ),
    ];
  }

  Widget _buildDiffusion() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionHeading(
          title: 'Diffusion ponctuelle',
          subtitle:
              'Envoi ciblé d\'un message à une audience CGMA via un canal unique (FCM, SMS ou e-mail).',
        ),
        const SizedBox(height: 16),
        CgmaCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ResponsiveGrid(
                columns: 2,
                tabletColumns: 2,
                mobileColumns: 1,
                spacing: 16,
                runSpacing: 16,
                children: [
                  _field(
                    'Audience',
                    CgmaDropdown(
                      value: _audience,
                      options: _audienceOptions,
                      icon: Icons.group_outlined,
                      onChanged: (value) => setState(() => _audience = value),
                    ),
                  ),
                  _field(
                    'Canal de diffusion',
                    CgmaDropdown(
                      value: _channel,
                      options: _channelOptions,
                      icon: Icons.send_outlined,
                      onChanged: (value) => setState(() => _channel = value),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _field(
                'Objet',
                CgmaInput(
                  controller: _objetController,
                  hint: 'Ex. Maintenance planifiée sur tracteur 90 CV',
                ),
              ),
              const SizedBox(height: 16),
              _field(
                'Message',
                CgmaInput(
                  controller: _messageController,
                  hint: 'Rédigez le contenu de la notification…',
                  maxLines: 5,
                ),
              ),
              if (_diffusionError != null) ...[
                const SizedBox(height: 8),
                Text(
                  _diffusionError!,
                  style: AppText.labelSm.copyWith(color: CgmaColors.error),
                ),
              ],
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  CgmaButton(
                    label: 'Envoyer la diffusion',
                    icon: Icons.send_outlined,
                    onPressed: _sendDiffusion,
                  ),
                  Text(
                    '$_channel · $_audience',
                    style: AppText.labelSm.copyWith(
                      color: CgmaColors.onSurfaceVariant,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (_lastDiffusion != null) ...[
          const SizedBox(height: 16),
          CgmaCallout(
            tone: CgmaBadgeTone.success,
            icon: Icons.campaign_outlined,
            title: 'Diffusion transmise',
            child: Text(
              'Le message a été envoyé (${_lastDiffusion!}). Les accusés de réception seront consolidés dans l\'historique.',
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildHistorique() {
    final unread = _historyRead.where((read) => !read).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionHeading(
          title: 'Historique des envois',
          subtitle: 'Journal des diffusions multicanal du trimestre avec délivrabilité constatée.',
          trailing: Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              CgmaBadge(
                '$unread non lus',
                tone: unread == 0 ? CgmaBadgeTone.success : CgmaBadgeTone.warning,
              ),
              CgmaButton(
                label: 'Tout marquer comme lu',
                variant: CgmaButtonVariant.secondary,
                compact: true,
                onPressed: unread == 0 ? null : _markHistoryRead,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        CgmaTable(
          headers: const ['Date', 'Modèle / Canal', 'Audience', 'Envoyés', 'Délivrés', 'Statut'],
          flex: const [2, 4, 3, 1, 1, 2],
          minWidth: 920,
          rows: [for (var i = 0; i < _history.length; i++) _historyRow(i)],
        ),
      ],
    );
  }

  List<Widget> _historyRow(int index) {
    final entry = _history[index];
    final unread = !_historyRead[index];
    return [
      cellStack(
        entry.date,
        secondary: unread ? 'Non lu' : null,
        secondaryColor: CgmaColors.primary,
      ),
      cellStack(entry.model, secondary: entry.channel),
      Text(entry.audience, style: AppText.bodyMd),
      Text(entry.sent, style: AppText.monoMd),
      Text(entry.delivered, style: AppText.monoMd),
      statusBadge(
        entry.status,
        tone: entry.status == 'Délivré' ? CgmaBadgeTone.success : CgmaBadgeTone.warning,
      ),
    ];
  }

  void _toggleModel(int index, bool value) {
    final model = _models[index];
    setState(() => model.active = value);
    showCgmaMessage(
      context,
      'Modèle « ${model.name} » ${value ? 'activé' : 'désactivé'}.',
    );
  }

  void _markHistoryRead() {
    setState(() {
      for (var i = 0; i < _historyRead.length; i++) {
        _historyRead[i] = true;
      }
    });
    showCgmaMessage(context, 'Historique des envois marqué comme lu.');
  }

  void _sendDiffusion() {
    final message = _messageController.text.trim();
    if (message.isEmpty) {
      setState(() => _diffusionError = 'Le contenu du message est obligatoire avant l\'envoi.');
      showCgmaMessage(context, 'Renseignez le message de la diffusion avant de l\'envoyer.');
      return;
    }
    setState(() {
      _diffusionError = null;
      _lastDiffusion = '$_channel · $_audience';
    });
    showCgmaMessage(context, 'Diffusion envoyée à « $_audience » via $_channel.');
    _objetController.clear();
    _messageController.clear();
  }

  Future<void> _openModelDialog(int index) async {
    final draft = await showDialog<_ModelDraft>(
      context: context,
      builder: (context) => _ModelDialog(initial: _models[index]),
    );
    if (draft == null || !mounted) return;
    setState(() {
      final model = _models[index];
      model
        ..name = draft.name
        ..channel = draft.channel
        ..audience = draft.audience;
    });
    showCgmaMessage(context, 'Modèle « ${draft.name} » mis à jour.');
  }
}

class _ModelDialog extends StatefulWidget {
  const _ModelDialog({required this.initial});

  final _NotificationModel initial;

  @override
  State<_ModelDialog> createState() => _ModelDialogState();
}

class _ModelDialogState extends State<_ModelDialog> {
  late final TextEditingController _nameController;
  late String _channel;
  late String _audience;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initial.name);
    _channel = widget.initial.channel;
    _audience = widget.initial.audience;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Le nom du modèle est obligatoire.');
      return;
    }
    Navigator.of(context).pop(
      _ModelDraft(name: name, channel: _channel, audience: _audience),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: CgmaColors.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(CgmaRadius.md)),
      title: Text('Modifier le modèle', style: AppText.titleLg),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Nom du modèle', style: AppText.labelSm),
              const SizedBox(height: 6),
              CgmaInput(
                controller: _nameController,
                hint: 'Ex. Devis disponible',
                prefixIcon: Icons.notifications_outlined,
              ),
              const SizedBox(height: 14),
              Text('Canal', style: AppText.labelSm),
              const SizedBox(height: 6),
              CgmaDropdown(
                value: _channel,
                options: _channelOptions,
                icon: Icons.send_outlined,
                onChanged: (value) => setState(() => _channel = value),
              ),
              const SizedBox(height: 14),
              Text('Audience', style: AppText.labelSm),
              const SizedBox(height: 6),
              CgmaDropdown(
                value: _audience,
                options: _audienceOptions,
                icon: Icons.group_outlined,
                onChanged: (value) => setState(() => _audience = value),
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
        CgmaButton(label: 'Enregistrer', icon: Icons.save_outlined, onPressed: _submit),
      ],
    );
  }
}
