import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

const _agentNavItems = <PortalNavItem>[
  PortalNavItem(label: 'Accueil', route: Routes.agentHome, icon: Icons.home_outlined),
  PortalNavItem(label: 'Demandes & interventions', route: Routes.agentDemandes, icon: Icons.assignment_outlined),
  PortalNavItem(label: 'Planning & affectations', route: Routes.agentPlanning, icon: Icons.calendar_month_outlined),
  PortalNavItem(label: 'Caisse & paiements', route: Routes.agentCaisse, icon: Icons.payments_outlined),
];

class _ScheduleEntry {
  const _ScheduleEntry({
    required this.time,
    required this.status,
    required this.tone,
    required this.title,
    required this.detail,
    required this.ref,
  });

  final String time;
  final String status;
  final CgmaBadgeTone tone;
  final String title;
  final String detail;
  final String ref;
}

const _todaySchedule = <_ScheduleEntry>[
  _ScheduleEntry(
    time: '07:30 – 16:00',
    status: 'En mission',
    tone: CgmaBadgeTone.success,
    title: 'MF 4709 (CGMA-EST-014) · Coop. Ntoum Vivriers',
    detail: 'Parcelle Ntoum Nord (4,5 ha) · Agent terrain : P. Mba',
    ref: 'RES-2026-0142',
  ),
  _ScheduleEntry(
    time: '08:00 – 17:00',
    status: 'Retour prévu 17h',
    tone: CgmaBadgeTone.warning,
    title: 'Charrue 3 socs (CGMA-EST-041) · Ferme Kango',
    detail: 'Parcelle Kango Sud (3,0 ha) · Location autonome (QR OK)',
    ref: 'RES-2026-0139',
  ),
  _ScheduleEntry(
    time: '07:30 – 15:30',
    status: 'Départ J-1',
    tone: CgmaBadgeTone.secondary,
    title: 'Gyrobroyeur 1,80 m (CGMA-EST-022) · Coop. Ntoum Vivriers',
    detail: 'Parcelle Kango Est (6,0 ha) · Agent terrain : P. Mba',
    ref: 'RES-2026-0136',
  ),
];

const _tomorrowSchedule = <_ScheduleEntry>[
  _ScheduleEntry(
    time: '07:30 – 15:30',
    status: 'Départ J-1',
    tone: CgmaBadgeTone.secondary,
    title: 'Gyrobroyeur 1,80 m (CGMA-EST-022) · Coop. Ntoum Vivriers',
    detail: 'Parcelle Kango Est (6,0 ha) · Agent terrain : P. Mba',
    ref: 'RES-2026-0136',
  ),
];

class _CashEntry {
  const _CashEntry(this.icon, this.background, this.foreground, this.title, this.subtitle, this.amount);

  final IconData icon;
  final Color background;
  final Color foreground;
  final String title;
  final String subtitle;
  final String amount;
}

const _cashEntries = <_CashEntry>[
  _CashEntry(
    Icons.payments_outlined,
    CgmaColors.primaryContainer,
    CgmaColors.onPrimaryContainer,
    'Espèces guichet · Reçu #REC-088',
    'Ferme Kango · Caution + acompte',
    '195 000 FCFA',
  ),
  _CashEntry(
    Icons.smartphone_outlined,
    CgmaColors.infoContainer,
    CgmaColors.info,
    'Airtel Money · Webhook OK',
    'Coop. Ntoum Vivriers · RES-0142',
    '151 200 FCFA',
  ),
  _CashEntry(
    Icons.phone_iphone_outlined,
    CgmaColors.tealContainer,
    CgmaColors.teal,
    'Moov Money · Webhook OK',
    'M. Emane · RES-0135',
    '138 800 FCFA',
  ),
];

class AgentHomeScreen extends StatefulWidget {
  const AgentHomeScreen({super.key});

  @override
  State<AgentHomeScreen> createState() => _AgentHomeScreenState();
}

class _AgentHomeScreenState extends State<AgentHomeScreen> {
  final _phoneController = TextEditingController();
  int _day = 0;
  String _canal = 'Hotline (+241)';
  String _operation = 'Labour lourd';
  bool _requestSaved = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _submitRequest() {
    if (_phoneController.text.trim().isEmpty) {
      showCgmaMessage(context, 'Renseignez le téléphone producteur (+241) pour enregistrer la demande.');
      return;
    }
    setState(() {
      _requestSaved = true;
      _phoneController.clear();
    });
    showCgmaMessage(context, "Demande #RES-2026-0149 enregistrée et transmise au Responsable d'antenne.");
  }

  @override
  Widget build(BuildContext context) {
    return PortalScaffold(
      portalLabel: "Portail Agent d'antenne",
      navItems: _agentNavItems,
      activeLabel: 'Accueil',
      accountName: 'Patrick Obiang',
      accountRole: 'Agent · Estuaire',
      onAccountTap: () => Navigator.of(context).pushReplacementNamed(Routes.profileAgent),
      banner: PageBanner(
        title: "Tableau de bord Agent d'antenne",
        subtitle: 'Enregistrez les demandes guichet et hotline, encaissez les règlements et suivez les affectations et checklists du jour.',
        leading: const BannerEyebrow(
          "Antenne de l'Estuaire · 37 / 42 machines disponibles",
          icon: Icons.agriculture_outlined,
          tone: CgmaBadgeTone.success,
        ),
        trailing: const CgmaBadge('Jeudi 17 déc. 2026', tone: CgmaBadgeTone.outline, icon: Icons.calendar_today_outlined),
      ),
      footerLeft: "Centre Gabonais de Machines Agricoles (CGMA) · Portail Agent d'antenne",
      footerRight: 'Séparation des tâches §4.4 · Traçabilité hotline (NOT-03) · +241 01 76 42 10',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ContentSection(
            vertical: 32,
            child: ResponsiveGrid(
              columns: 4,
              tabletColumns: 2,
              mobileColumns: 1,
              spacing: 16,
              children: [
                _QuickAccessCard(
                  icon: Icons.support_agent_outlined,
                  title: 'Nouvelle demande',
                  subtitle: 'Guichet / Hotline',
                  onTap: () => Navigator.of(context).pushReplacementNamed(Routes.agentDemandes),
                ),
                _QuickAccessCard(
                  icon: Icons.agriculture_outlined,
                  title: 'Catalogue machines',
                  subtitle: '37 / 42 disponibles',
                  onTap: () => Navigator.of(context).pushReplacementNamed(Routes.catalogue, arguments: Routes.agentHome),
                ),
                _QuickAccessCard(
                  icon: Icons.payments_outlined,
                  title: 'Encaissements',
                  subtitle: '485 000 FCFA (jour)',
                  onTap: () => Navigator.of(context).pushReplacementNamed(Routes.agentCaisse),
                ),
                _QuickAccessCard(
                  icon: Icons.fact_check_outlined,
                  title: 'Checklists',
                  subtitle: '2 contrôles en attente',
                  onTap: () => showCgmaMessage(context, '2 contrôles de checklist en attente (départ / retour RES-07).'),
                ),
              ],
            ),
          ),
          _buildWorkspace(context),
        ],
      ),
    );
  }

  Widget _buildWorkspace(BuildContext context) {
    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildScheduleCard(),
        const SizedBox(height: 20),
        _buildChecklistsCard(context),
      ],
    );
    final right = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildRequestCard(context),
        const SizedBox(height: 20),
        _buildCashCard(context),
      ],
    );
    return ContentSection(
      vertical: 32,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 960) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 7, child: left),
                const SizedBox(width: 24),
                Expanded(flex: 5, child: right),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [left, const SizedBox(height: 20), right],
          );
        },
      ),
    );
  }

  Widget _buildScheduleCard() {
    final items = _day == 0 ? _todaySchedule : _tomorrowSchedule;
    return CgmaCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: _PanelHeader(
              title: "Calendrier des affectations de l'antenne",
              subtitle: 'Planning machine + agent technique (RES-04)',
              trailing: FilterPills(
                labels: const ["Aujourd'hui", 'Demain'],
                onChanged: (i) => setState(() => _day = i),
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  _ScheduleRow(item: items[i]),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChecklistsCard(BuildContext context) {
    return CgmaCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.all(20),
            child: _PanelHeader(
              title: 'Suivi des checklists départ / retour',
              subtitle: 'Photos horodatées, compteur horaire et carburant (RES-07)',
              trailing: Icon(Icons.fact_check_outlined, color: CgmaColors.primary, size: 24),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(20),
            child: CgmaTable(
              headers: const ['Dossier', 'Relevé compteur / état', 'Action'],
              flex: const [2, 4, 2],
              minWidth: 460,
              rows: [
                [
                  Text('RES-2026-0139', style: AppText.monoMd),
                  Text('Checklist retour attendue (17:00)', style: AppText.bodyMd),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: CgmaButton(
                      label: 'Contrôler',
                      variant: CgmaButtonVariant.secondary,
                      compact: true,
                      onPressed: () => showCgmaMessage(
                        context,
                        'Checklist retour RES-2026-0139 ouverte : photos horodatées, compteur et carburant à confirmer.',
                      ),
                    ),
                  ),
                ],
                [
                  Text('RES-2026-0142', style: AppText.monoMd),
                  Text('Départ validé · 1 420 h · 100 % carburant', style: AppText.bodyMd),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: CgmaBadge('Conforme', tone: CgmaBadgeTone.success),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestCard(BuildContext context) {
    return CgmaCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.all(20),
            child: _PanelHeader(
              title: 'Saisie demande client',
              subtitle: 'Guichet ou appel hotline tracé (NOT-03)',
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const FieldLabel('Téléphone producteur (+241)'),
                const SizedBox(height: 6),
                CgmaInput(
                  controller: _phoneController,
                  hint: '+241 07 XX XX XX',
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final canal = Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const FieldLabel('Canal'),
                        const SizedBox(height: 6),
                        CgmaDropdown(
                          value: _canal,
                          options: const ['Hotline (+241)', 'Guichet antenne'],
                          onChanged: (v) => setState(() => _canal = v),
                        ),
                      ],
                    );
                    final operation = Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const FieldLabel('Opération'),
                        const SizedBox(height: 6),
                        CgmaDropdown(
                          value: _operation,
                          options: const ['Labour lourd', 'Gyrobroyage', 'Semis maïs', 'Transport 6 T'],
                          onChanged: (v) => setState(() => _operation = v),
                        ),
                      ],
                    );
                    if (constraints.maxWidth < 400) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [canal, const SizedBox(height: 14), operation],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: canal),
                        const SizedBox(width: 12),
                        Expanded(child: operation),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                CgmaButton(
                  label: 'Enregistrer la demande',
                  icon: Icons.save_outlined,
                  expand: true,
                  onPressed: _submitRequest,
                ),
                if (_requestSaved) ...[
                  const SizedBox(height: 12),
                  _SuccessBox(
                    "Demande #RES-2026-0149 enregistrée et transmise au Responsable d'antenne.",
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCashCard(BuildContext context) {
    return CgmaCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.all(20),
            child: _PanelHeader(
              title: 'Caisse & Mobile Money',
              subtitle: 'Encaissements du jour (PAI-01)',
              trailing: Text(
                '485 000 FCFA',
                style: TextStyle(
                  fontFamily: CgmaFonts.display,
                  fontSize: 20,
                  height: 28 / 20,
                  fontWeight: FontWeight.w700,
                  color: CgmaColors.primary,
                ),
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < _cashEntries.length; i++) ...[
                  if (i > 0) const Divider(height: 21),
                  _CashRow(entry: _cashEntries[i]),
                ],
                const SizedBox(height: 18),
                CgmaButton(
                  label: 'Émettre un reçu / Clôturer caisse',
                  variant: CgmaButtonVariant.secondary,
                  icon: Icons.receipt_long_outlined,
                  expand: true,
                  onPressed: () => showCgmaMessage(
                    context,
                    "Journal de caisse du jour : 485 000 FCFA encaissés. Reçu / clôture transmis au Responsable d'antenne.",
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAccessCard extends StatelessWidget {
  const _QuickAccessCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CgmaCard(
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Row(
        children: [
          IconTile(icon, size: 44, background: CgmaColors.primaryContainer, color: CgmaColors.onPrimaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: AppText.titleMd),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: CgmaColors.outline),
        ],
      ),
    );
  }
}

class _ScheduleRow extends StatelessWidget {
  const _ScheduleRow({required this.item});

  final _ScheduleEntry item;

  @override
  Widget build(BuildContext context) {
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(item.time, style: AppText.monoMd.copyWith(color: CgmaColors.primary)),
            CgmaBadge(item.status, tone: item.tone),
          ],
        ),
        const SizedBox(height: 6),
        Text(item.title, style: AppText.labelLg),
        const SizedBox(height: 2),
        Text(
          item.detail,
          style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w400),
        ),
      ],
    );
    final ref = Text(item.ref, style: AppText.monoMd.copyWith(color: CgmaColors.onSurfaceVariant));
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: CgmaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(CgmaRadius.base),
        border: Border.all(color: CgmaColors.outlineVariant),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 420) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [info, const SizedBox(height: 8), ref],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: info),
              const SizedBox(width: 12),
              ref,
            ],
          );
        },
      ),
    );
  }
}

class _CashRow extends StatelessWidget {
  const _CashRow({required this.entry});

  final _CashEntry entry;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        IconTile(entry.icon, size: 38, background: entry.background, color: entry.foreground),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(entry.title, style: AppText.labelLg),
              const SizedBox(height: 2),
              Text(
                entry.subtitle,
                style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w400),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(entry.amount, style: AppText.monoMd.copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _PanelHeader extends StatelessWidget {
  const _PanelHeader({required this.title, this.subtitle, this.trailing});

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final textBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: AppText.titleLg),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
        ],
      ],
    );
    if (trailing == null) return textBlock;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 400) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [textBlock, const SizedBox(height: 12), trailing!],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: textBlock),
            const SizedBox(width: 12),
            trailing!,
          ],
        );
      },
    );
  }
}

class _SuccessBox extends StatelessWidget {
  const _SuccessBox(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: CgmaColors.successContainer,
        borderRadius: BorderRadius.circular(CgmaRadius.base),
      ),
      child: Text(
        message,
        style: AppText.labelSm.copyWith(color: CgmaColors.onSuccessContainer),
      ),
    );
  }
}
