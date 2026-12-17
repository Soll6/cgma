import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

class _Parcel {
  const _Parcel({
    required this.code,
    required this.name,
    required this.crop,
    required this.area,
    required this.gps,
  });

  final String code;
  final String name;
  final String crop;
  final String area;
  final String gps;
}

const _parcels = <_Parcel>[
  _Parcel(
    code: 'PAR-EST-018',
    name: 'Ntoum Nord',
    crop: 'Maïs & Manioc',
    area: '4,5 ha',
    gps: '0.3842° N, 9.7614° E',
  ),
  _Parcel(
    code: 'PAR-EST-024',
    name: 'Kango Est',
    crop: 'Banane plantain',
    area: '6,0 ha',
    gps: '0.1931° N, 10.1045° E',
  ),
  _Parcel(
    code: 'PAR-EST-031',
    name: 'Ntoum Sud',
    crop: 'Maraîchage diversifié',
    area: '3,2 ha',
    gps: '0.3510° N, 9.7492° E',
  ),
];

class _Member {
  const _Member({
    required this.name,
    required this.role,
    required this.phone,
    required this.certification,
    required this.certRef,
    required this.validity,
    required this.statusKey,
  });

  final String name;
  final String role;
  final String phone;
  final String certification;
  final String certRef;
  final String validity;
  final String statusKey;
}

const _members = <_Member>[
  _Member(
    name: 'Jean-Baptiste Ndong',
    role: 'Président coopérative',
    phone: '+241 07 44 18 92',
    certification: 'Conduite Tracteur & Sécurité',
    certRef: '#CGMA-FOR-2026-0418',
    validity: '15/11/2027',
    statusKey: 'valide',
  ),
  _Member(
    name: 'Marie-Claire Obame',
    role: 'Trésorière',
    phone: '+241 06 21 55 09',
    certification: 'Sécurité & Attelages portés',
    certRef: '#CGMA-FOR-2026-0392',
    validity: '02/09/2027',
    statusKey: 'valide',
  ),
  _Member(
    name: 'Sylvain Ella',
    role: "Chef d'équipe parcelle",
    phone: '+241 07 88 12 34',
    certification: 'Conduite Tracteur agricole',
    certRef: '#CGMA-FOR-2025-0114',
    validity: '10/01/2027',
    statusKey: 'renouveler',
  ),
  _Member(
    name: 'Rodrigue Mintsa',
    role: 'Membre exploitant',
    phone: '+241 06 54 90 11',
    certification: 'Moissonneuse & Récolte',
    certRef: '#CGMA-FOR-2026-0501',
    validity: '20/12/2027',
    statusKey: 'valide',
  ),
  _Member(
    name: 'Nadège Mboumba',
    role: 'Membre exploitante',
    phone: '+241 07 19 63 45',
    certification: 'Aucune certification enregistrée',
    certRef: 'Location avec agent technique uniquement',
    validity: '—',
    statusKey: 'non',
  ),
];

const _certFilters = <String>[
  'Tous (5)',
  'Certifiés valides (3)',
  'À renouveler (1)',
  'Non certifiés (1)',
];

/// Draws the OSM delimitation polygon over the satellite view.
class _ParcelPolygonPainter extends CustomPainter {
  const _ParcelPolygonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final points = <Offset>[
      Offset(size.width * 0.24, size.height * 0.30),
      Offset(size.width * 0.62, size.height * 0.16),
      Offset(size.width * 0.80, size.height * 0.44),
      Offset(size.width * 0.64, size.height * 0.78),
      Offset(size.width * 0.30, size.height * 0.72),
      Offset(size.width * 0.16, size.height * 0.52),
    ];
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    path.close();
    canvas.drawPath(
      path,
      Paint()
        ..color = CgmaColors.primary.withValues(alpha: 0.24)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = CgmaColors.inversePrimary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeJoin = StrokeJoin.round,
    );
    final fill = Paint()
      ..color = CgmaColors.surfaceContainerLowest
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = CgmaColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final p in points) {
      canvas.drawCircle(p, 4.5, fill);
      canvas.drawCircle(p, 4.5, stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _ParcelPolygonPainter oldDelegate) => false;
}

class ParcellesScreen extends StatefulWidget {
  const ParcellesScreen({super.key});

  @override
  State<ParcellesScreen> createState() => _ParcellesScreenState();
}

class _ParcellesScreenState extends State<ParcellesScreen> {
  int _selectedParcel = 0;
  int _certFilter = 0;
  int _pillsEpoch = 0;

  List<_Member> get _visibleMembers {
    if (_certFilter == 0) return _members;
    const keys = ['', 'valide', 'renouveler', 'non'];
    final key = keys[_certFilter];
    return _members.where((m) => m.statusKey == key).toList();
  }

  @override
  Widget build(BuildContext context) {
    final mobile = isMobileWidth(context);
    final parcel = _parcels[_selectedParcel];
    final members = _visibleMembers;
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
      activeLabel: 'Parcelles & membres',
      accountName: 'Coopérative Ntoum Vivriers',
      accountRole: 'Producteur · CLI-06',
      onAccountTap: () => Navigator.of(context).pushReplacementNamed(Routes.profileProducer),
      actions: [
        CgmaButton(
          label: 'Délimiter une parcelle',
          icon: Icons.add_location_alt_outlined,
          compact: true,
          onPressed: () => showCgmaMessage(
            context,
            'Nouvelle parcelle : dessinez le contour sur fond OpenStreetMap pour lancer la vérification OSM (CAR-01).',
          ),
        ),
        CgmaButton(
          label: 'Quitter',
          icon: Icons.logout,
          variant: CgmaButtonVariant.secondary,
          compact: true,
          onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(Routes.accessPortal, (route) => false),
        ),
      ],
      banner: _buildBanner(mobile),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ContentSection(
            vertical: 40,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionHeader(
                  title: 'Parcelles agricoles délimitées',
                  subtitle:
                      'Règle §11 : toute mission de mécanisation est rattachée à une parcelle agricole identifiée sur fond OpenStreetMap.',
                ),
                const SizedBox(height: 20),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final list = Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < _parcels.length; i++) ...[
                          if (i > 0) const SizedBox(height: 12),
                          _parcelCard(i),
                        ],
                      ],
                    );
                    final map = _mapCard(parcel);
                    if (constraints.maxWidth < 1024) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [list, const SizedBox(height: 16), map],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 7, child: list),
                        const SizedBox(width: 24),
                        Expanded(flex: 5, child: map),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          ContentSection(
            background: CgmaColors.surfaceContainerLow,
            topBorder: true,
            vertical: 40,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  title: 'Annuaire des membres & certifications (M07)',
                  subtitle:
                      'Règle RES-08 : la location sans agent technique exige un certificat CGMA valide vérifiable par QR code.',
                  trailing: FilterPills(
                    key: ValueKey(_pillsEpoch),
                    labels: _certFilters,
                    initialIndex: _certFilter,
                    onChanged: (i) => setState(() => _certFilter = i),
                  ),
                ),
                const SizedBox(height: 20),
                if (members.isEmpty)
                  _emptyMembers()
                else
                  CgmaTable(
                    headers: const [
                      'Membre & fonction',
                      'Téléphone (+241)',
                      'Certification centre de formation',
                      'Validité',
                      'Statut & QR',
                    ],
                    flex: const [3, 2, 3, 2, 2],
                    minWidth: 940,
                    rows: [
                      for (final m in members)
                        [
                          cellStack(m.name, secondary: m.role),
                          Text(
                            m.phone,
                            style: AppText.monoMd.copyWith(fontSize: 12.5),
                          ),
                          cellStack(m.certification, secondary: m.certRef),
                          Text(
                            m.validity,
                            style: AppText.labelLg.copyWith(
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                          _memberStatus(context, m),
                        ],
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
      footerLeft: 'Centre Gabonais de Machines Agricoles (CGMA) · Parcelles & Membres',
      footerRight: 'Cartographie OSM (CAR-01) · Certifications QR (FOR-03) · Hotline +241 01 76 42 10',
    );
  }

  Widget _buildBanner(bool mobile) {
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BannerEyebrow(
          'Modules M02 (CLI-06) · M09 (CAR-01) · M07 (FOR-03)',
          icon: Icons.landscape_outlined,
          tone: CgmaBadgeTone.success,
        ),
        const SizedBox(height: 12),
        Text(
          'Parcelles agricoles et membres',
          style: mobile ? AppText.headlineLgMobile : AppText.headlineLg,
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Text(
            'Gérez les parcelles rattachées à la coopérative (délimitation OSM, superficie et cultures) ainsi que l\'annuaire des membres et leurs certifications de sécurité CGMA.',
            style: AppText.bodyLg.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
        ),
      ],
    );
    const stats = Wrap(
      spacing: 28,
      runSpacing: 12,
      children: [
        _BannerStat(value: '13,7 ha', label: '3 parcelles vérifiées'),
        _BannerStat(value: '4 / 5', label: 'Membres certifiés'),
      ],
    );
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: CgmaColors.surfaceContainerLow,
        border: Border(bottom: BorderSide(color: CgmaColors.outlineVariant)),
      ),
      child: PageWidth(
        vertical: mobile ? 24 : 32,
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 760) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [header, const SizedBox(height: 20), stats],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: header),
                const SizedBox(width: 24),
                stats,
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _parcelCard(int index) {
    final p = _parcels[index];
    final selected = _selectedParcel == index;
    void select() => setState(() => _selectedParcel = index);
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              p.code,
              style: AppText.monoMd.copyWith(fontSize: 12.5, color: CgmaColors.onSurfaceVariant),
            ),
            const CgmaBadge('Vérifiée OSM', tone: CgmaBadgeTone.success),
          ],
        ),
        const SizedBox(height: 6),
        Text(p.name, style: AppText.titleLg),
        const SizedBox(height: 4),
        Text(
          'Culture : ${p.crop} · Bassin Estuaire · ${p.gps}',
          style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
        ),
      ],
    );
    final button = CgmaButton(
      label: 'Afficher',
      icon: Icons.map_outlined,
      variant: CgmaButtonVariant.secondary,
      compact: true,
      onPressed: select,
    );
    final area = Text(
      p.area,
      style: AppText.titleLg.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
    );
    return CgmaCard(
      borderColor: selected ? CgmaColors.primary : CgmaColors.outlineVariant,
      padding: const EdgeInsets.all(20),
      onTap: select,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 420) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                info,
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [area, button],
                ),
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: info),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [area, const SizedBox(height: 8), button],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _mapCard(_Parcel parcel) {
    return CgmaCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 230,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const StitchImage('node_7047222687936783955__img1.jpg', fit: BoxFit.cover),
                CustomPaint(painter: const _ParcelPolygonPainter()),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text(parcel.name, style: AppText.titleLg),
                    Text(
                      parcel.code,
                      style: AppText.monoMd.copyWith(color: CgmaColors.primary),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.only(top: 14),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: CgmaColors.outlineVariant)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Superficie calculée',
                              style: AppText.labelSm.copyWith(
                                color: CgmaColors.onSurfaceVariant,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(parcel.area, style: AppText.titleLg),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Culture déclarée',
                              style: AppText.labelSm.copyWith(
                                color: CgmaColors.onSurfaceVariant,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(parcel.crop, style: AppText.titleMd),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Centroïde GPS : ${parcel.gps}',
                  style: AppText.monoMd.copyWith(fontSize: 12, color: CgmaColors.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _memberStatus(BuildContext context, _Member m) {
    switch (m.statusKey) {
      case 'valide':
        return const Align(
          alignment: Alignment.centerLeft,
          child: CgmaBadge('Valide', tone: CgmaBadgeTone.success, icon: Icons.qr_code_2),
        );
      case 'renouveler':
        return const Align(
          alignment: Alignment.centerLeft,
          child: CgmaBadge('À renouveler', tone: CgmaBadgeTone.warning),
        );
      default:
        return Align(
          alignment: Alignment.centerLeft,
          child: CgmaButton(
            label: 'Inscrire formation',
            icon: Icons.school_outlined,
            variant: CgmaButtonVariant.secondary,
            compact: true,
            onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.formations),
          ),
        );
    }
  }

  Widget _emptyMembers() {
    return CgmaCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: Column(
        children: [
          const IconTile(
            Icons.group_off_outlined,
            size: 48,
            background: CgmaColors.surfaceContainer,
            color: CgmaColors.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          Text(
            'Aucun membre ne correspond à ce statut de certification',
            style: AppText.titleMd,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          CgmaButton(
            label: 'Afficher tous les membres',
            variant: CgmaButtonVariant.secondary,
            compact: true,
            onPressed: () => setState(() {
              _certFilter = 0;
              _pillsEpoch++;
            }),
          ),
        ],
      ),
    );
  }
}

class _BannerStat extends StatelessWidget {
  const _BannerStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: AppText.headlineMd.copyWith(
            color: CgmaColors.primary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w400),
        ),
      ],
    );
  }
}
