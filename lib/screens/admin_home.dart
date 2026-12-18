import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

class _SyncNode {
  const _SyncNode(this.name, this.lastSync, this.queue, this.rtt);

  final String name;
  final String lastSync;
  final String queue;
  final String rtt;
}

const _syncNodes = <_SyncNode>[
  _SyncNode('Estuaire — Ntoum', 'Il y a 18 s', '0 lot', '24 ms'),
  _SyncNode('Woleu-Ntem — Oyem', 'Il y a 42 s', '0 lot', '58 ms'),
  _SyncNode('Haut-Ogooué — Franceville', 'Il y a 14 min', '38 lots OT', '412 ms'),
  _SyncNode('Ngounié — Mouila', 'Il y a 1 min', '0 lot', '67 ms'),
  _SyncNode('Ogooué-Maritime — Port-Gentil', 'Il y a 29 s', '0 lot', '51 ms'),
  _SyncNode('Moyen-Ogooué — Lambaréné', 'Il y a 35 s', '0 lot', '49 ms'),
];

class _ServerNode {
  const _ServerNode({
    required this.name,
    required this.role,
    required this.status,
    required this.statusTone,
    required this.cpuLabel,
    required this.ramLabel,
    required this.cpu,
    required this.ram,
    this.cpuColor = CgmaColors.primary,
    this.borderColor,
  });

  final String name;
  final String role;
  final String status;
  final CgmaBadgeTone statusTone;
  final String cpuLabel;
  final String ramLabel;
  final double cpu;
  final double ram;
  final Color cpuColor;
  final Color? borderColor;
}

const _serverNodes = <_ServerNode>[
  _ServerNode(
    name: 'srv-core-lbv-01',
    role: 'API Gateway & Auth Keycloak · Libreville',
    status: 'Nominal',
    statusTone: CgmaBadgeTone.success,
    cpuLabel: 'CPU (16 vCPU)',
    cpu: 0.38,
    ramLabel: 'RAM (24,4 / 40 Go)',
    ram: 0.61,
  ),
  _ServerNode(
    name: 'srv-db-pg-01',
    role: 'Cluster PostgreSQL & Audit SHA-256',
    status: 'Nominal',
    statusTone: CgmaBadgeTone.success,
    cpuLabel: 'CPU (32 vCPU)',
    cpu: 0.54,
    ramLabel: 'RAM (48,6 / 64 Go) · 1 840 IOPS',
    ram: 0.76,
  ),
  _ServerNode(
    name: 'srv-sync-hub-02',
    role: 'Passerelle Offline-First Antennes',
    status: 'Pic actif',
    statusTone: CgmaBadgeTone.warning,
    cpuLabel: 'CPU (8 vCPU · Reprise Franceville)',
    cpu: 0.79,
    ramLabel: 'RAM (11,4 / 16 Go)',
    ram: 0.71,
    cpuColor: CgmaColors.warning,
    borderColor: CgmaColors.warning,
  ),
];

class _SecurityAlert {
  const _SecurityAlert({
    required this.timestamp,
    required this.severityKey,
    required this.severityLabel,
    required this.severityTone,
    required this.anomaly,
    required this.origin,
    required this.response,
  });

  final String timestamp;
  final String severityKey;
  final String severityLabel;
  final CgmaBadgeTone severityTone;
  final String anomaly;
  final String origin;
  final String response;
}

const _alertFilters = <String>['Toutes (5)', 'Critiques (2)', 'Avertissements (2)', 'Info (1)'];
const _alertSeverityKeys = <String>['', 'critique', 'avertissement', 'info'];

const _securityAlerts = <_SecurityAlert>[
  _SecurityAlert(
    timestamp: '17/12/2026 12:24:11',
    severityKey: 'critique',
    severityLabel: 'Critique',
    severityTone: CgmaBadgeTone.danger,
    anomaly: '8 échecs d\'authentification consécutifs sur compte admin-api',
    origin: '197.214.88.14',
    response: 'IP bannie (60 min)',
  ),
  _SecurityAlert(
    timestamp: '17/12/2026 11:58:03',
    severityKey: 'critique',
    severityLabel: 'Critique',
    severityTone: CgmaBadgeTone.danger,
    anomaly: 'Tentative d\'écriture directe sur le journal d\'audit (rôle Tutelle)',
    origin: '10.24.12.9 · API',
    response: 'Rejet HTTP 403',
  ),
  _SecurityAlert(
    timestamp: '17/12/2026 11:40:29',
    severityKey: 'avertissement',
    severityLabel: 'Avertissement',
    severityTone: CgmaBadgeTone.warning,
    anomaly: 'File de synchronisation Franceville > 30 lots en attente',
    origin: 'antenne-fcv-01',
    response: 'Alerte NOC ouverte',
  ),
  _SecurityAlert(
    timestamp: '17/12/2026 09:12:50',
    severityKey: 'avertissement',
    severityLabel: 'Avertissement',
    severityTone: CgmaBadgeTone.warning,
    anomaly: 'Dérive horloge NTP (+1,8 s) détectée sur passerelle Oyem',
    origin: 'antenne-oym-01',
    response: 'Resync NTP OK',
  ),
  _SecurityAlert(
    timestamp: '17/12/2026 04:00:02',
    severityKey: 'info',
    severityLabel: 'Info',
    severityTone: CgmaBadgeTone.info,
    anomaly: 'Sauvegarde chiffrée quotidienne + vérification SHA-256 réussie',
    origin: 'srv-db-pg-01',
    response: 'Archivé',
  ),
];

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  String _telemetry = '17/12/2026 12:30:45';
  bool _francevilleSynced = false;
  int _alertFilter = 0;

  void _refreshTelemetry() {
    final now = DateTime.now();
    String two(int value) => value.toString().padLeft(2, '0');
    final stamp =
        '${two(now.day)}/${two(now.month)}/${now.year} ${two(now.hour)}:${two(now.minute)}:${two(now.second)}';
    setState(() => _telemetry = stamp);
    showCgmaMessage(context, 'Télémétrie actualisée · 9/9 nœuds supervisés.');
  }

  void _forceSync() {
    setState(() => _francevilleSynced = true);
    showCgmaMessage(context, 'Franceville resynchronisée · 38 lots OT acquittés, file d\'attente vide.');
  }

  @override
  Widget build(BuildContext context) {
    final compactBrand = MediaQuery.sizeOf(context).width < 680;
    return PortalScaffold(
      portalLabel: compactBrand ? 'Admin' : 'Portail Administrateur Système',
      topBarText: 'CGMA · Administration Système & Infrastructure · Centre de Supervision (NOC)',
      topBarHotline: '9/9 nœuds actifs · Uptime 99,97 %',
      topBarLocation: 'Libreville (UTC+1)',
      brandRoute: Routes.adminHome,
      navItems: [
        PortalNavItem(label: 'Accueil', route: Routes.adminHome, icon: Icons.dashboard_outlined),
        PortalNavItem(label: 'Utilisateurs & rôles', route: Routes.adminUsers, icon: Icons.group_outlined),
        PortalNavItem(label: 'Référentiels', route: Routes.adminReferentiels, icon: Icons.tune),
      ],
      activeLabel: 'Accueil',
      accountName: 'K. Mbourou',
      accountRole: 'Admin Système · NOC Siège',
      onAccountTap: () => Navigator.of(context).pushReplacementNamed(Routes.profileAdmin),
      footerLeft: 'CGMA — Centre Gabonais de Machinisme Agricole · Portail Administrateur Système',
      footerRight: 'Supervision Infrastructure & Sécurité · Libreville, Gabon',
      banner: PageBanner(
        leading: const BannerEyebrow(
          '1 antenne en latence dégradée (Franceville) · 2 anomalies sécurité bloquées',
          icon: Icons.shield_outlined,
          tone: CgmaBadgeTone.warning,
        ),
        title: 'Supervision technique & Diagnostics système',
        subtitle:
            'Surveillance en temps réel de l\'infrastructure CGMA : disponibilité applicative, synchronisation des bases provinciales, charge des serveurs et alertes de sécurité.',
        trailing: Wrap(
          spacing: 12,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Télémétrie : $_telemetry',
              style: AppText.monoMd.copyWith(color: CgmaColors.onSurfaceVariant),
            ),
            CgmaButton(
              label: 'Actualiser',
              icon: Icons.refresh,
              variant: CgmaButtonVariant.secondary,
              compact: true,
              onPressed: _refreshTelemetry,
            ),
          ],
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildKpis(),
          ContentSection(vertical: 48, child: _buildInfrastructure()),
          _buildBackoffices(),
          _buildSecurityAlerts(),
        ],
      ),
    );
  }

  Widget _buildKpis() {
    return ContentSection(
      background: CgmaColors.surfaceContainerLow,
      bottomBorder: true,
      vertical: 40,
      child: ResponsiveGrid(
        columns: 4,
        tabletColumns: 2,
        mobileColumns: 1,
        spacing: 16,
        runSpacing: 16,
        children: const [
          KpiCard(
            label: 'Disponibilité plateforme',
            footnote: 'SLA : 99,90 %',
            value: '99,97 %',
            badge: 'Nominal',
            badgeTone: CgmaBadgeTone.success,
            compactValue: true,
          ),
          KpiCard(
            label: 'Latence API médiane',
            footnote: 'Pic 24h : 118 ms',
            value: '42 ms',
            badge: 'Optimal',
            badgeTone: CgmaBadgeTone.success,
            compactValue: true,
          ),
          KpiCard(
            label: 'Antennes synchronisées',
            footnote: 'Franceville : +14 min',
            value: '8 / 9',
            badge: '1 dégradée',
            badgeTone: CgmaBadgeTone.warning,
            compactValue: true,
          ),
          KpiCard(
            label: 'Alertes sécurité (24h)',
            footnote: 'Accès bloqués auto',
            value: '2 critiques',
            badge: 'Vérifier',
            badgeTone: CgmaBadgeTone.danger,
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

  Widget _buildInfrastructure() {
    final syncColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionHeading(
          title: 'Synchronisation inter-provinces',
          subtitle: 'Réplication offline-first des ordres de travail, paiements et stocks vers le nœud central.',
          trailing: Text(
            'Hub : srv-sync-hub-02',
            style: AppText.monoMd.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
        ),
        const SizedBox(height: 16),
        _buildSyncTable(),
      ],
    );
    final serversColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionHeading(
          title: 'Charge des serveurs',
          subtitle: 'Utilisation CPU, mémoire vive et débit I/O des nœuds centraux.',
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < _serverNodes.length; i++) ...[
          if (i > 0) const SizedBox(height: 14),
          _serverCard(_serverNodes[i]),
        ],
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 960) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [syncColumn, const SizedBox(height: 36), serversColumn],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 7, child: syncColumn),
            const SizedBox(width: 32),
            Expanded(flex: 5, child: serversColumn),
          ],
        );
      },
    );
  }

  Widget _buildSyncTable() {
    const francevilleIndex = 2;
    return CgmaTable(
      headers: const ['Antenne provinciale', 'Dernier sync', 'File d\'attente', 'RTT', 'État'],
      flex: const [4, 2, 2, 2, 3],
      minWidth: 780,
      rowBackgrounds: [
        null,
        null,
        _francevilleSynced ? null : CgmaColors.warningContainer,
        null,
        null,
        null,
      ],
      rows: [
        for (var i = 0; i < _syncNodes.length; i++) _syncRow(i, i == francevilleIndex),
      ],
    );
  }

  List<Widget> _syncRow(int index, bool isFranceville) {
    final node = _syncNodes[index];
    final pending = isFranceville && !_francevilleSynced;
    final valueColor = pending ? CgmaColors.onWarningContainer : CgmaColors.onSurface;
    return [
      if (isFranceville)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(node.name, style: AppText.labelLg),
            const SizedBox(height: 4),
            CgmaButton(
              label: 'Forcer resynchronisation',
              icon: Icons.sync,
              variant: CgmaButtonVariant.text,
              compact: true,
              onPressed: _francevilleSynced ? null : _forceSync,
            ),
          ],
        )
      else
        Text(node.name, style: AppText.labelLg),
      Text(
        isFranceville && _francevilleSynced ? 'À l\'instant' : node.lastSync,
        style: AppText.monoMd.copyWith(color: pending ? CgmaColors.onWarningContainer : CgmaColors.onSurface),
      ),
      Text(
        isFranceville && _francevilleSynced ? '0 lot' : node.queue,
        style: AppText.monoMd.copyWith(color: pending ? CgmaColors.onWarningContainer : CgmaColors.onSurface),
      ),
      Text(node.rtt, style: AppText.monoMd.copyWith(color: valueColor)),
      if (pending)
        const CgmaBadge(
          'Latence élevée',
          tone: CgmaBadgeTone.warning,
          icon: Icons.warning_amber_rounded,
        )
      else
        const CgmaBadge('Synchronisé', tone: CgmaBadgeTone.success, icon: Icons.cloud_done),
    ];
  }

  Widget _serverCard(_ServerNode server) {
    return CgmaCard(
      padding: const EdgeInsets.all(18),
      borderColor: server.borderColor ?? CgmaColors.outlineVariant,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      server.name,
                      style: AppText.monoMd.copyWith(
                        color: CgmaColors.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      server.role,
                      style: AppText.bodySm.copyWith(color: CgmaColors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              CgmaBadge(server.status, tone: server.statusTone),
            ],
          ),
          const SizedBox(height: 16),
          _metricBar(server.cpuLabel, server.cpu, server.cpuColor),
          const SizedBox(height: 12),
          _metricBar(server.ramLabel, server.ram, CgmaColors.primary),
        ],
      ),
    );
  }

  Widget _metricBar(String label, double value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${(value * 100).round()} %',
              style: AppText.labelSm.copyWith(
                color: color == CgmaColors.warning ? CgmaColors.onWarningContainer : CgmaColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        CgmaProgressBar(value: value, color: color, height: 8),
      ],
    );
  }

  Widget _buildBackoffices() {
    const modules = [
      (
        title: 'Parc & catalogue',
        description: 'Machines, statuts de disponibilité, tarifs et fiches QR du parc national.',
        route: Routes.adminParc,
        icon: Icons.agriculture_outlined,
      ),
      (
        title: 'Formations',
        description: 'Catalogue, sessions par antenne, inscriptions et attestations certifiées.',
        route: Routes.adminFormations,
        icon: Icons.school_outlined,
      ),
      (
        title: 'Notifications',
        description: 'Modèles de messages, audiences et diffusion FCM / SMS / e-mail.',
        route: Routes.adminNotifications,
        icon: Icons.campaign_outlined,
      ),
      (
        title: 'Parcelles & membres',
        description: 'Validation GPS des parcelles et annuaire des membres de coopératives.',
        route: Routes.adminParcelles,
        icon: Icons.map_outlined,
      ),
      (
        title: 'Subventions',
        description: 'Enveloppe nationale T4, dotations par province et validation DG.',
        route: Routes.adminSubventions,
        icon: Icons.account_balance_outlined,
      ),
      (
        title: 'Fournisseurs & pièces',
        description: 'Fournisseurs agréés, références pièces et seuils de réapprovisionnement.',
        route: Routes.adminFournisseurs,
        icon: Icons.local_shipping_outlined,
      ),
    ];
    return ContentSection(
      vertical: 48,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Backoffices métier', style: AppText.headlineMd),
          const SizedBox(height: 4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Text(
              'Gestion des données de référence du parc, des formations, des notifications, des coopératives, des subventions et des approvisionnements.',
              style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
            ),
          ),
          const SizedBox(height: 20),
          ResponsiveGrid(
            columns: 3,
            tabletColumns: 2,
            spacing: 16,
            runSpacing: 16,
            children: [
              for (final module in modules)
                CgmaCard(
                  padding: const EdgeInsets.all(20),
                  onTap: () => Navigator.of(context).pushNamed(module.route),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconTile(module.icon, size: 40),
                          const Spacer(),
                          const CgmaBadge('Actif', tone: CgmaBadgeTone.success),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(module.title, style: AppText.titleLg),
                      const SizedBox(height: 6),
                      Text(
                        module.description,
                        style: AppText.bodySm.copyWith(color: CgmaColors.onSurfaceVariant),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Text(
                            'Ouvrir le backoffice',
                            style: AppText.labelSm.copyWith(color: CgmaColors.primary, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.arrow_forward, size: 14, color: CgmaColors.primary),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityAlerts() {
    final alerts = _alertFilter == 0
        ? _securityAlerts
        : _securityAlerts.where((a) => a.severityKey == _alertSeverityKeys[_alertFilter]).toList();
    final intro = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Alertes de sécurité & Anomalies système', style: AppText.headlineMd),
          const SizedBox(height: 4),
          Text(
            'Détection instantanée des tentatives d\'accès non autorisés, violations §4.4 et dérives d\'infrastructure.',
            style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
        ],
      ),
    );
    return ContentSection(
      background: CgmaColors.surfaceContainerLow,
      topBorder: true,
      vertical: 48,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 16,
            runSpacing: 12,
            children: [
              intro,
              FilterPills(
                labels: _alertFilters,
                initialIndex: _alertFilter,
                onChanged: (index) => setState(() => _alertFilter = index),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (alerts.isEmpty)
            const OutlineBox(child: Text('Aucune alerte ne correspond à ce filtre.'))
          else
            CgmaTable(
              headers: const [
                'Horodatage (UTC+1)',
                'Sévérité',
                'Anomalie détectée',
                'Origine / IP',
                'Réponse automatique',
              ],
              flex: const [3, 2, 5, 2, 3],
              minWidth: 980,
              rowBackgrounds: [
                for (final alert in alerts)
                  if (alert.severityKey == 'critique')
                    CgmaColors.errorContainer.withValues(alpha: 0.35)
                  else
                    null,
              ],
              rows: [
                for (final alert in alerts)
                  [
                    Text(alert.timestamp, style: AppText.monoMd),
                    CgmaBadge(alert.severityLabel, tone: alert.severityTone),
                    Text(alert.anomaly, style: AppText.bodyMd),
                    Text(
                      alert.origin,
                      style: AppText.monoMd.copyWith(color: CgmaColors.onSurfaceVariant),
                    ),
                    Text(alert.response, style: AppText.bodyMd),
                  ],
              ],
            ),
        ],
      ),
    );
  }
}
