import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

class _NotificationItem {
  const _NotificationItem({
    required this.type,
    required this.tag,
    required this.tagTone,
    required this.channel,
    required this.time,
    required this.icon,
    required this.title,
    required this.message,
    required this.footer,
    this.actionLabel,
    this.actionRoute,
    this.initiallyRead = false,
  });

  final String type;
  final String tag;
  final CgmaBadgeTone tagTone;
  final String channel;
  final String time;
  final IconData icon;
  final String title;
  final String message;
  final String footer;
  final String? actionLabel;
  final String? actionRoute;
  final bool initiallyRead;
}

const _notifications = <_NotificationItem>[
  _NotificationItem(
    type: 'devis',
    tag: 'Confirmation de devis',
    tagTone: CgmaBadgeTone.warning,
    channel: 'Push + SMS',
    time: "Aujourd'hui, 09:42",
    icon: Icons.receipt_long_outlined,
    title: 'Devis RES-2026-0142 disponible pour validation',
    message:
        'Votre demande pour le tracteur Massey Ferguson 4709 (parcelle Ntoum Nord · 4,5 ha) a été chiffrée : reste à charge 255 000 FCFA après subvention (-76 500 FCFA).',
    footer: '',
    actionLabel: 'Consulter et accepter le devis',
    actionRoute: Routes.reservations,
  ),
  _NotificationItem(
    type: 'mission',
    tag: 'Rappel mission J-1',
    tagTone: CgmaBadgeTone.success,
    channel: 'SMS · +241',
    time: "Aujourd'hui, 08:00",
    icon: Icons.event_available_outlined,
    title: 'Intervention demain sur Kango Est (RES-2026-0136)',
    message:
        "Le gyrobroyeur lourd 1,80 m et l'agent technique P. Mba arriveront demain entre 07:30 et 08:30. Merci d'assurer la présence d'un représentant pour la checklist départ.",
    footer: '',
    actionLabel: 'Voir la fiche de mission',
    actionRoute: Routes.reservations,
  ),
  _NotificationItem(
    type: 'alerte',
    tag: 'Alerte météo bassin',
    tagTone: CgmaBadgeTone.warning,
    channel: 'Push FCM',
    time: 'Hier, 18:10',
    icon: Icons.cloud_outlined,
    title: "Fortes pluies annoncées sur le bassin de l'Estuaire",
    message:
        'Précipitations intenses prévues le 20 déc. entre 14:00 et 20:00. Les opérations de labour lourd peuvent être décalées sans pénalité sur demande à votre antenne.',
    footer: 'Antenne Estuaire · Prévention terrain',
  ),
  _NotificationItem(
    type: 'paiement',
    tag: 'Échéance paiement',
    tagTone: CgmaBadgeTone.neutral,
    channel: 'SMS · +241',
    time: '14 déc. 2026',
    icon: Icons.payments_outlined,
    title: 'Reçu de paiement confirmé — Airtel Money (80 000 FCFA)',
    message:
        'Votre règlement pour la mission RES-2026-0104 (Semis mécanisé maïs) a été lettré. La caution de 25 000 FCFA a été libérée intégralement.',
    footer: 'Lu · Facture soldée',
    initiallyRead: true,
  ),
  _NotificationItem(
    type: 'alerte',
    tag: 'Disponibilité parc',
    tagTone: CgmaBadgeTone.neutral,
    channel: 'Push FCM',
    time: '12 déc. 2026',
    icon: Icons.agriculture_outlined,
    title: 'Tracteur 90 CV (CGMA-EST-014) à nouveau disponible à Ntoum',
    message:
        "Suite à sa révision préventive, l'équipement est disponible à la réservation pour la fenêtre du 22 au 30 décembre 2026.",
    footer: 'Lu',
    initiallyRead: true,
  ),
  _NotificationItem(
    type: 'devis',
    tag: 'Contrat archivé',
    tagTone: CgmaBadgeTone.neutral,
    channel: 'Push + SMS',
    time: '10 déc. 2026',
    icon: Icons.description_outlined,
    title: 'Contrat PDF CTR-2026-0129 signé et archivé',
    message:
        'Votre bon de commande pour la moissonneuse Yanmar YH850 est archivé dans votre espace Réservations & Contrats.',
    footer: 'Lu',
    initiallyRead: true,
  ),
];

const _filterTypes = <String>['all', 'devis', 'mission', 'paiement', 'alerte'];

const _notifFilters = <String>[
  'Toutes (6)',
  'Devis & contrats (2)',
  'Missions J-1 (1)',
  'Paiements (1)',
  'Météo & parc (2)',
];

class _PrefChannel {
  const _PrefChannel(this.title, this.subtitle);

  final String title;
  final String subtitle;
}

const _prefChannels = <_PrefChannel>[
  _PrefChannel('Alertes SMS (+241)', '07 44 18 92 · Zone rurale'),
  _PrefChannel('Notifications Push (FCM)', 'App mobile Android'),
  _PrefChannel('Rappels de mission J-1', "Veille d'intervention à 08:00"),
  _PrefChannel('Météo & disponibilité parc', "Bassin de l'Estuaire"),
];

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<bool> _read = [for (final n in _notifications) n.initiallyRead];
  final List<bool> _prefValues = [true, true, true, true];
  int _typeFilter = 0;
  int _pillsEpoch = 0;
  bool _onlyUnread = false;

  int get _unreadCount {
    var count = 0;
    for (final read in _read) {
      if (!read) count++;
    }
    return count;
  }

  List<int> get _visibleIndexes {
    final out = <int>[];
    for (var i = 0; i < _notifications.length; i++) {
      final n = _notifications[i];
      if (_typeFilter != 0 && n.type != _filterTypes[_typeFilter]) continue;
      if (_onlyUnread && _read[i]) continue;
      out.add(i);
    }
    return out;
  }

  void _resetFilters() {
    setState(() {
      _typeFilter = 0;
      _onlyUnread = false;
      _pillsEpoch++;
    });
  }

  void _markAllRead() {
    setState(() {
      for (var i = 0; i < _read.length; i++) {
        _read[i] = true;
      }
    });
    showCgmaMessage(context, 'Toutes les notifications sont marquées comme lues.');
  }

  void _toggleRead(int index) {
    setState(() => _read[index] = !_read[index]);
  }

  @override
  Widget build(BuildContext context) {
    final unread = _unreadCount;
    final visible = _visibleIndexes;
    final list = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildFilters(),
        const SizedBox(height: 16),
        if (visible.isEmpty)
          _buildEmptyState()
        else
          for (var k = 0; k < visible.length; k++) ...[
            if (k > 0) const SizedBox(height: 12),
            _notificationCard(context, visible[k]),
          ],
      ],
    );
    final aside = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildPreferencesCard(context),
        const SizedBox(height: 16),
        _buildHotlineCard(),
      ],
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
      activeLabel: 'Notifications',
      accountName: 'Coopérative Ntoum Vivriers',
      accountRole: 'Producteur · CLI-06',
      onAccountTap: () => Navigator.of(context).pushReplacementNamed(Routes.profileProducer),
      actions: [
        CgmaButton(
          label: 'Tout marquer lu',
          icon: Icons.done_all,
          variant: CgmaButtonVariant.secondary,
          compact: true,
          onPressed: _markAllRead,
        ),
        CgmaButton(
          label: 'Quitter',
          icon: Icons.logout,
          variant: CgmaButtonVariant.secondary,
          compact: true,
          onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(Routes.accessPortal, (route) => false),
        ),
      ],
      banner: PageBanner(
        leading: Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const BannerEyebrow(
              'Module M12 · Push (FCM) & SMS (+241)',
              icon: Icons.notifications_active_outlined,
              tone: CgmaBadgeTone.success,
            ),
            CgmaBadge(
              '$unread ${unread > 1 ? 'non lues' : 'non lue'}',
              tone: CgmaBadgeTone.warning,
            ),
          ],
        ),
        title: 'Notifications et alertes',
        subtitle:
            'Historique de vos notifications automatiques : confirmations de devis, rappels de mission J-1, échéances de paiement et alertes météo ou disponibilité du parc.',
      ),
      body: ContentSection(
        vertical: 40,
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 1024) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [list, const SizedBox(height: 24), aside],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 8, child: list),
                const SizedBox(width: 24),
                Expanded(flex: 4, child: aside),
              ],
            );
          },
        ),
      ),
      footerLeft: 'Centre Gabonais de Machines Agricoles (CGMA) · Notifications M12',
      footerRight: 'Push FCM & Passerelle SMS Gabon · Hotline +241 01 76 42 10',
    );
  }

  Widget _buildFilters() {
    final pills = FilterPills(
      key: ValueKey(_pillsEpoch),
      labels: _notifFilters,
      initialIndex: _typeFilter,
      onChanged: (i) => setState(() => _typeFilter = i),
    );
    final unreadToggle = CgmaCheckRow(
      value: _onlyUnread,
      onChanged: (v) => setState(() => _onlyUnread = v),
      label: 'Non lues uniquement',
      padding: EdgeInsets.zero,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 800) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [pills, const SizedBox(height: 8), unreadToggle],
          );
        }
        return Row(
          children: [
            Expanded(child: pills),
            const SizedBox(width: 16),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 200),
              child: unreadToggle,
            ),
          ],
        );
      },
    );
  }

  Widget _notificationCard(BuildContext context, int index) {
    final n = _notifications[index];
    final read = _read[index];
    return CgmaCard(
      color: read ? CgmaColors.surfaceContainerLow : CgmaColors.surfaceContainerLowest,
      borderColor: read ? CgmaColors.outlineVariant : CgmaColors.primary,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _cardHeader(n, read),
          const SizedBox(height: 12),
          Text(
            n.title,
            style: AppText.titleMd.copyWith(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            n.message,
            style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.only(top: 12),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: CgmaColors.outlineVariant)),
            ),
            child: _cardFooter(context, index, n, read),
          ),
        ],
      ),
    );
  }

  Widget _cardHeader(_NotificationItem n, bool read) {
    final leading = Row(
      children: [
        if (!read) ...[
          Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(color: CgmaColors.primary, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
        ],
        Icon(n.icon, size: 22, color: read ? CgmaColors.onSurfaceVariant : CgmaColors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              CgmaBadge(n.tag, tone: n.tagTone),
              Text(
                n.channel,
                style: AppText.labelSm.copyWith(
                  color: CgmaColors.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
    final time = Text(
      n.time,
      style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w400),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 440) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [leading, const SizedBox(height: 6), time],
          );
        }
        return Row(
          children: [
            Expanded(child: leading),
            const SizedBox(width: 12),
            time,
          ],
        );
      },
    );
  }

  Widget _cardFooter(BuildContext context, int index, _NotificationItem n, bool read) {
    final toggle = CgmaButton(
      label: read ? 'Marquer non lu' : 'Marquer comme lu',
      icon: read ? Icons.mark_email_unread_outlined : Icons.done_outlined,
      variant: CgmaButtonVariant.text,
      compact: true,
      onPressed: () => _toggleRead(index),
    );
    if (n.actionLabel != null) {
      return Wrap(
        spacing: 8,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          CgmaButton(
            label: n.actionLabel!,
            trailingIcon: Icons.arrow_forward,
            compact: true,
            onPressed: () => Navigator.of(context).pushReplacementNamed(n.actionRoute ?? Routes.reservations),
          ),
          toggle,
        ],
      );
    }
    final status = Text(
      n.footer,
      style: AppText.labelSm.copyWith(
        color: n.footer.startsWith('Lu') ? CgmaColors.success : CgmaColors.onSurfaceVariant,
        fontWeight: FontWeight.w600,
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 400) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [status, const SizedBox(height: 4), toggle],
          );
        }
        return Row(
          children: [
            Expanded(child: status),
            const SizedBox(width: 8),
            toggle,
          ],
        );
      },
    );
  }

  Widget _buildPreferencesCard(BuildContext context) {
    return CgmaCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Canaux de réception', style: AppText.titleLg),
                const SizedBox(height: 2),
                Text(
                  'Paramètres NOT-01 / NOT-04',
                  style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: Column(
              children: [
                for (var i = 0; i < _prefChannels.length; i++) _prefRow(i),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _prefRow(int index) {
    final channel = _prefChannels[index];
    return CgmaCheckRow(
      value: _prefValues[index],
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      onChanged: (v) {
        setState(() => _prefValues[index] = v);
        showCgmaMessage(
          context,
          '${channel.title} : ${v ? 'canal activé' : 'canal désactivé'}.',
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(channel.title, style: AppText.labelLg),
          const SizedBox(height: 2),
          Text(
            channel.subtitle,
            style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w400),
          ),
        ],
      ),
    );
  }

  Widget _buildHotlineCard() {
    return CgmaCard(
      color: CgmaColors.surfaceContainerLow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconTile(Icons.support_agent_outlined, size: 40),
              const SizedBox(width: 12),
              Expanded(child: Text('Hotline tracée (NOT-03)', style: AppText.titleLg)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'En zone sans couverture internet, chaque appel au centre est enregistré dans votre dossier par l\'agent d\'antenne.',
            style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          Text(
            '+241 01 76 42 10',
            style: AppText.titleLg.copyWith(
              color: CgmaColors.primary,
              fontFamily: CgmaFonts.mono,
              fontWeight: FontWeight.w600,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return CgmaCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      child: Column(
        children: [
          const IconTile(
            Icons.notifications_off_outlined,
            size: 52,
            background: CgmaColors.surfaceContainer,
            color: CgmaColors.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            'Aucune notification ne correspond aux filtres',
            style: AppText.headlineMd,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Text(
              'Affichez toutes les alertes ou désactivez le filtre « Non lues uniquement ».',
              style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 20),
          CgmaButton(label: 'Réinitialiser les filtres', onPressed: _resetFilters),
        ],
      ),
    );
  }
}
