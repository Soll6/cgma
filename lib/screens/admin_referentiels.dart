import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

class _Province {
  const _Province(this.code, this.name);

  final String code;
  final String name;
}

const _provinces = <_Province>[
  _Province('EST-01', 'Estuaire (Ntoum)'),
  _Province('HOG-02', 'Haut-Ogooué'),
  _Province('MOG-03', 'Moyen-Ogooué'),
  _Province('NGO-04', 'Ngounié (Mouila)'),
  _Province('NYA-05', 'Nyanga (Tchibanga)'),
  _Province('OIV-06', 'Ogooué-Ivindo'),
  _Province('OLO-07', 'Ogooué-Lolo'),
  _Province('OMA-08', 'Ogooué-Maritime'),
  _Province('WNT-09', 'Woleu-Ntem (Oyem)'),
];

class _Sector {
  const _Sector(this.name, this.subsidy, this.tone);

  final String name;
  final String subsidy;
  final CgmaBadgeTone tone;
}

class _TariffLine {
  const _TariffLine({
    required this.service,
    required this.unit,
    required this.social,
    required this.intermediate,
    required this.commercial,
  });

  final String service;
  final String unit;
  final String social;
  final String intermediate;
  final String commercial;
}

const _tariffLines = <_TariffLine>[
  _TariffLine(
    service: 'Labour lourd — Tracteur 90 CV',
    unit: 'Hectare',
    social: '35 000 FCFA',
    intermediate: '50 000 FCFA',
    commercial: '65 000 FCFA',
  ),
  _TariffLine(
    service: 'Hersage / Préparation de lit de semence',
    unit: 'Hectare',
    social: '22 500 FCFA',
    intermediate: '33 750 FCFA',
    commercial: '45 000 FCFA',
  ),
  _TariffLine(
    service: 'Transport agricole — Remorque 6T',
    unit: 'Heure',
    social: '12 000 FCFA',
    intermediate: '18 000 FCFA',
    commercial: '24 000 FCFA',
  ),
];

const _publishConfirmation =
    'Paramètres v2026.5 enregistrés et propagés aux 9 antennes provinciales.';

class AdminReferentielsScreen extends StatefulWidget {
  const AdminReferentielsScreen({super.key});

  @override
  State<AdminReferentielsScreen> createState() => _AdminReferentielsScreenState();
}

class _AdminReferentielsScreenState extends State<AdminReferentielsScreen> {
  final TextEditingController _criticalController = TextEditingController(text: '4');
  final TextEditingController _level1Controller = TextEditingController(text: '24');
  final TextEditingController _majorController = TextEditingController(text: '72');
  final TextEditingController _preventiveController = TextEditingController(text: '50');
  final TextEditingController _dgThresholdController = TextEditingController(text: '500000');
  final TextEditingController _depositController = TextEditingController(text: '20');
  final TextEditingController _sectorController = TextEditingController();

  final List<_Sector> _sectors = const [
    _Sector('Manioc & Tubercules', 'Social 50 %', CgmaBadgeTone.success),
    _Sector('Banane plantain', 'Social 50 %', CgmaBadgeTone.success),
    _Sector('Maraîchage périurbain', 'Social 50 %', CgmaBadgeTone.success),
    _Sector('Cacao & Café', 'Interm. 25 %', CgmaBadgeTone.warning),
    _Sector('Palmier à huile industriel', 'Commercial', CgmaBadgeTone.neutral),
  ].toList();

  bool _published = false;

  @override
  void dispose() {
    _criticalController.dispose();
    _level1Controller.dispose();
    _majorController.dispose();
    _preventiveController.dispose();
    _dgThresholdController.dispose();
    _depositController.dispose();
    _sectorController.dispose();
    super.dispose();
  }

  void _publish() {
    setState(() => _published = true);
    showCgmaMessage(context, _publishConfirmation);
  }

  void _addSector() {
    final value = _sectorController.text.trim();
    if (value.isEmpty) {
      showCgmaMessage(context, 'Saisissez le nom de la nouvelle filière avant de l\'ajouter.');
      return;
    }
    setState(() {
      _sectors.add(_Sector(value, 'Social 50 %', CgmaBadgeTone.success));
      _sectorController.clear();
    });
    showCgmaMessage(context, 'Filière « $value » ajoutée au référentiel (Social 50 %).');
  }

  @override
  Widget build(BuildContext context) {
    final compactBrand = MediaQuery.sizeOf(context).width < 680;
    return PortalScaffold(
      portalLabel: compactBrand ? 'Admin' : 'Portail Administrateur Système',
      topBarText: 'CGMA · Administration Système · Paramétrage Central & Référentiels',
      topBarHotline: 'Config v2026.4 · Sync 9/9 antennes',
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
      activeLabel: 'Référentiels',
      accountName: 'K. Mbourou',
      accountRole: 'Admin Système · NOC Siège',
      onAccountTap: () => Navigator.of(context).pushReplacementNamed(Routes.profileAdmin),
      footerLeft: 'CGMA — Centre Gabonais de Machinisme Agricole · Administration Système',
      footerRight: 'Référentiels & Paramètres v2026.4 · Libreville, Gabon',
      banner: PageBanner(
        leading: const BannerEyebrow(
          'Référentiel actif v2026.4 · Propagé aux 9 antennes',
          icon: Icons.cloud_done_outlined,
          tone: CgmaBadgeTone.success,
        ),
        title: 'Référentiels et paramètres système',
        subtitle:
            'Paramétrage global de la plateforme CGMA : découpage provincial, filières agricoles éligibles, grilles tarifaires subventionnées, seuils SLA et plafond d\'approbation des achats.',
        trailing: CgmaButton(
          label: 'Publier les paramètres',
          icon: Icons.publish_outlined,
          onPressed: _publish,
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildThresholds(),
          _buildTariffs(),
          _buildProvincesAndSectors(),
        ],
      ),
    );
  }

  Widget _sectionHeading({required String title, required String subtitle}) {
    return ConstrainedBox(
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
  }

  Widget _cardHeader({
    required String title,
    required String description,
    required IconData icon,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.titleLg),
              const SizedBox(height: 4),
              Text(
                description,
                style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Icon(icon, size: 24, color: CgmaColors.primary),
      ],
    );
  }

  Widget _numberField(String label, TextEditingController controller, String unit) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: AppText.labelSm),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: CgmaInput(
                controller: controller,
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 8),
            Text(unit, style: AppText.monoMd.copyWith(color: CgmaColors.onSurfaceVariant)),
          ],
        ),
      ],
    );
  }

  Widget _buildThresholds() {
    final slas = CgmaCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _cardHeader(
            title: 'Seuils SLA & Maintenance',
            description:
                'Délais contractuels déclenchant les alertes sur les portails Technicien, Responsable et DG.',
            icon: Icons.timer_outlined,
          ),
          const SizedBox(height: 20),
          _TwoColumnFields(
            children: [
              _numberField('Prise en charge panne critique', _criticalController, 'heures'),
              _numberField('Résolution OT (Niveau 1)', _level1Controller, 'heures'),
              _numberField('Immobilisation majeure (Niv. 2)', _majorController, 'heures'),
              _numberField('Alerte révision préventive', _preventiveController, 'h moteur'),
            ],
          ),
        ],
      ),
    );

    final approvals = CgmaCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _cardHeader(
            title: 'Seuil d\'approbation des achats',
            description:
                'Plafond financier séparant la délégation du Responsable d\'antenne du visa obligatoire Direction Générale.',
            icon: Icons.payments_outlined,
          ),
          const SizedBox(height: 20),
          _TwoColumnFields(
            children: [
              _numberField('Seuil visa Direction Générale', _dgThresholdController, 'FCFA'),
              _numberField('Taux de caution contrat', _depositController, '%'),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: CgmaColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(CgmaRadius.base),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                Text(
                  'Règle §4.4 : demandeur ≠ approbateur ≠ réceptionnaire magasin',
                  style: AppText.labelSm,
                ),
                const CgmaBadge('Verrouillée', tone: CgmaBadgeTone.success),
              ],
            ),
          ),
        ],
      ),
    );

    return ContentSection(
      vertical: 48,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_published) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: CgmaColors.successContainer,
                borderRadius: BorderRadius.circular(CgmaRadius.md),
                border: Border.all(color: CgmaColors.primary),
              ),
              child: Row(
                children: [
                  const Icon(Icons.task_alt, size: 22, color: CgmaColors.onSuccessContainer),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _publishConfirmation,
                      style: AppText.labelLg.copyWith(color: CgmaColors.onSuccessContainer),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 960) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [slas, const SizedBox(height: 24), approvals],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: slas),
                  const SizedBox(width: 32),
                  Expanded(child: approvals),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTariffs() {
    return ContentSection(
      background: CgmaColors.surfaceContainerLow,
      topBorder: true,
      bottomBorder: true,
      vertical: 48,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 16,
            runSpacing: 10,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Grilles tarifaires officielles (FCFA)', style: AppText.headlineMd),
                    const SizedBox(height: 4),
                    Text(
                      'Barèmes nationaux appliqués aux devis et factures selon le statut du producteur.',
                      style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Text(
                'Barème T4 2026 · FCFA HT',
                style: AppText.monoMd.copyWith(color: CgmaColors.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 16),
          CgmaTable(
            headers: const [
              'Prestation / Équipement',
              'Unité',
              'Tarif Social (-50 %)',
              'Intermédiaire (-25 %)',
              'Commercial (100 %)',
            ],
            flex: const [4, 2, 2, 2, 2],
            minWidth: 820,
            rows: [
              for (final line in _tariffLines)
                [
                  Text(line.service, style: AppText.labelLg),
                  Text(
                    line.unit,
                    style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
                  ),
                  Text(
                    line.social,
                    style: AppText.monoMd.copyWith(
                      color: CgmaColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(line.intermediate, style: AppText.monoMd),
                  Text(line.commercial, style: AppText.monoMd),
                ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _provinceTile(_Province province) {
    return CgmaCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  province.code,
                  style: AppText.monoMd.copyWith(
                    color: CgmaColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              const CgmaBadge('Active', tone: CgmaBadgeTone.success),
            ],
          ),
          const SizedBox(height: 8),
          Text(province.name, style: AppText.labelLg),
        ],
      ),
    );
  }

  Widget _buildProvincesAndSectors() {
    final provinces = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionHeading(
          title: 'Provinces & Antennes CGMA (9)',
          subtitle:
              'Codes d\'identification des antennes provinciales pour le routage des demandes et la synchronisation.',
        ),
        const SizedBox(height: 16),
        ResponsiveGrid(
          columns: 3,
          tabletColumns: 3,
          mobileColumns: 1,
          spacing: 12,
          runSpacing: 12,
          children: [for (final province in _provinces) _provinceTile(province)],
        ),
      ],
    );

    final sectors = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionHeading(
          title: 'Filières agricoles éligibles',
          subtitle: 'Cultures reconnues pour l\'attribution des paliers tarifaires subventionnés.',
        ),
        const SizedBox(height: 16),
        CgmaCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < _sectors.length; i++) ...[
                if (i > 0) const Divider(height: 1, color: CgmaColors.outlineVariant),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Expanded(child: Text(_sectors[i].name, style: AppText.labelLg)),
                      const SizedBox(width: 10),
                      CgmaBadge(_sectors[i].subsidy, tone: _sectors[i].tone),
                    ],
                  ),
                ),
              ],
              const Divider(height: 1, color: CgmaColors.outlineVariant),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final input = CgmaInput(
                    controller: _sectorController,
                    hint: 'Nouvelle filière (ex. Riziculture)',
                    onSubmitted: (_) => _addSector(),
                  );
                  final button = CgmaButton(
                    label: 'Ajouter',
                    icon: Icons.add,
                    onPressed: _addSector,
                  );
                  if (constraints.maxWidth < 400) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [input, const SizedBox(height: 10), button],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: input),
                      const SizedBox(width: 12),
                      button,
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );

    return ContentSection(
      vertical: 48,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 960) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [provinces, const SizedBox(height: 32), sectors],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 7, child: provinces),
              const SizedBox(width: 32),
              Expanded(flex: 5, child: sectors),
            ],
          );
        },
      ),
    );
  }
}

/// Two-column field layout that stacks below 400px.
class _TwoColumnFields extends StatelessWidget {
  const _TwoColumnFields({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 400) {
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
          runSpacing: 16,
          children: [
            for (final child in children) SizedBox(width: itemWidth, child: child),
          ],
        );
      },
    );
  }
}
