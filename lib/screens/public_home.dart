import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

class _Province {
  const _Province(this.name, this.antennas, this.percent, this.detail, this.phone, {this.tense = false});

  final String name;
  final String antennas;
  final double percent;
  final String detail;
  final String phone;
  final bool tense;

  String get badge => '${percent.toStringAsFixed(1).replaceAll('.', ',')} %';
  String get status => tense ? 'Forte demande' : 'Parc opérationnel';
}

const _provinces = <_Province>[
  _Province('Estuaire', 'Siège Libreville · Bassin Ntoum', 88.1, '37 équipements disponibles sur 42 actifs (tracteurs, gyrobroyeurs, semoirs).', '+241 01 76 42 10'),
  _Province('Woleu-Ntem', "Antenne d'Oyem · Bitam", 91.7, '22 équipements disponibles sur 24 actifs (cacao, vivriers, défrichement).', '+241 01 98 11 04'),
  _Province('Ngounié', 'Antenne de Mouila · Ndendé', 86.4, '19 équipements disponibles sur 22 actifs (manioc, riziculture, labour).', '+241 01 86 24 18'),
  _Province('Haut-Ogooué', 'Antenne de Franceville · Léconi', 89.5, '17 équipements disponibles sur 19 actifs (maïs, soja, préparation savane).', '+241 01 67 30 52'),
  _Province('Moyen-Ogooué', 'Antenne de Lambaréné', 81.3, '13 équipements disponibles sur 16 actifs (3 unités en maintenance préventive).', '+241 01 58 19 40', tense: true),
  _Province('Nyanga', 'Antenne de Tchibanga', 87.5, '14 équipements disponibles sur 16 actifs (arachide, maïs, hersage).', '+241 01 82 07 33'),
  _Province('Ogooué-Ivindo', 'Antenne de Makokou', 86.7, '13 équipements disponibles sur 15 actifs (banane plantain, vivriers).', '+241 01 90 14 27'),
  _Province('Ogooué-Lolo', 'Antenne de Koulamoutou', 92.9, '13 équipements disponibles sur 14 actifs (préparation des sols, transport).', '+241 01 65 21 09'),
  _Province('Ogooué-Maritime', 'Antenne de Port-Gentil', 81.3, '13 équipements disponibles sur 16 actifs (maraîchage périurbain, drainage).', '+241 01 55 48 12', tense: true),
];

class PublicHomeScreen extends StatefulWidget {
  const PublicHomeScreen({super.key, this.initialSection});

  /// Optional anchor to open directly: `disponibilite`, `tarifs` or `parcours`.
  final String? initialSection;

  @override
  State<PublicHomeScreen> createState() => _PublicHomeScreenState();
}

class _PublicHomeScreenState extends State<PublicHomeScreen> {
  final _scrollController = ScrollController();
  final _topKey = GlobalKey();
  final _dispoKey = GlobalKey();
  final _tarifsKey = GlobalKey();
  final _parcoursKey = GlobalKey();
  String _active = 'Accueil';
  String _filter = 'Toutes les provinces (9)';

  @override
  void initState() {
    super.initState();
    final section = widget.initialSection;
    if (section != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openSection(section));
    }
  }

  void _openSection(String id) {
    switch (id) {
      case 'disponibilite':
        _scrollTo(_dispoKey, 'Disponibilité du parc');
      case 'tarifs':
        _scrollTo(_tarifsKey, 'Tarifs & Subventions');
      case 'parcours':
        _scrollTo(_parcoursKey, 'Comment louer');
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollTo(GlobalKey key, String label) {
    setState(() => _active = label);
    final ctx = key.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOutCubic,
      alignment: 0.02,
    );
  }

  List<_Province> get _visibleProvinces {
    switch (_filter) {
      case 'Disponibilité ≥ 85 %':
        return _provinces.where((p) => p.percent >= 85).toList();
      case 'Sous tension (< 85 %)':
        return _provinces.where((p) => p.percent < 85).toList();
      default:
        return _provinces;
    }
  }

  @override
  Widget build(BuildContext context) {
    final mobile = isMobileWidth(context);
    final nav = [
      PortalNavItem(label: 'Accueil', onTap: () => _scrollTo(_topKey, 'Accueil')),
      PortalNavItem(label: 'Disponibilité du parc', onTap: () => _scrollTo(_dispoKey, 'Disponibilité du parc')),
      PortalNavItem(label: 'Tarifs & Subventions', onTap: () => _scrollTo(_tarifsKey, 'Tarifs & Subventions')),
      PortalNavItem(label: 'Antennes (9 provinces)', route: Routes.publicHome, onTap: () => _scrollTo(_dispoKey, 'Antennes (9 provinces)')),
      PortalNavItem(label: 'Comment louer', onTap: () => _scrollTo(_parcoursKey, 'Comment louer')),
    ];
    return PortalScaffold(
      portalLabel: 'Portail Public de Transparence',
      navItems: nav,
      activeLabel: _active,
      showLogout: false,
      scrollController: _scrollController,
      actions: [
        CgmaButton(
          label: 'Profil Visiteur',
          icon: Icons.person_outline,
          variant: CgmaButtonVariant.secondary,
          compact: true,
          onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.profileVisitor),
        ),
        CgmaButton(
          label: 'Espace Pro',
          icon: Icons.login,
          compact: true,
          onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.accessPortal),
        ),
      ],
      drawerItems: [
        PortalNavItem(label: 'Espace Pro (connexion)', route: Routes.accessPortal, icon: Icons.login),
        PortalNavItem(label: 'Profil Visiteur', route: Routes.profileVisitor, icon: Icons.person_outline),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHero(context, mobile),
          _buildKpis(mobile),
          _buildDisponibilite(context, mobile),
          _buildTarifs(context, mobile),
          _buildParcours(context, mobile),
        ],
      ),
      footer: PublicFooter(onNavigate: (id) {
        switch (id) {
          case 'disponibilite':
            _scrollTo(_dispoKey, 'Disponibilité du parc');
          case 'tarifs':
            _scrollTo(_tarifsKey, 'Tarifs & Subventions');
          case 'parcours':
            _scrollTo(_parcoursKey, 'Comment louer');
        }
      }),
    );
  }

  Widget _buildHero(BuildContext context, bool mobile) {
    final textCol = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CgmaBadge('Portail transparence · Lecture seule (§12)', tone: CgmaBadgeTone.success, icon: Icons.public),
        const SizedBox(height: 20),
        Text(
          'La mécanisation agricole publique au service des producteurs du Gabon',
          style: mobile ? AppText.displayLgMobile : AppText.displayLg,
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Text(
            'Suivez en toute transparence la disponibilité du parc dans les 9 provinces, les tarifs officiels avec part subventionnée et les performances opérationnelles du CGMA.',
            style: AppText.bodyLg.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            CgmaButton(
              label: 'Voir la disponibilité',
              icon: Icons.agriculture_outlined,
              onPressed: () => _scrollTo(_dispoKey, 'Disponibilité du parc'),
            ),
            CgmaButton(
              label: 'Consulter les tarifs',
              variant: CgmaButtonVariant.secondary,
              onPressed: () => _scrollTo(_tarifsKey, 'Tarifs & Subventions'),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 20,
          runSpacing: 8,
          children: const [
            MetaPill(icon: Icons.location_on_outlined, label: '9 antennes provinciales'),
            MetaPill(icon: Icons.schedule_outlined, label: 'Réponse sous 48 h ouvrées'),
            MetaPill(icon: Icons.payments_outlined, label: 'Subventions tracées en FCFA'),
          ],
        ),
      ],
    );
    final visual = CgmaCard(
      padding: EdgeInsets.zero,
      radius: CgmaRadius.lg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StitchImage(
            'node_2402597386583775153__img1.jpg',
            height: mobile ? 220 : 330,
            width: double.infinity,
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Parc actif national', style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant)),
                      const SizedBox(height: 2),
                      Text('161 / 184 machines disponibles', style: AppText.titleMd),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const CgmaBadge('87,5 %', tone: CgmaBadgeTone.success),
              ],
            ),
          ),
        ],
      ),
    );
    return Container(
      key: _topKey,
      decoration: const BoxDecoration(
        color: CgmaColors.surfaceContainerLow,
        border: Border(bottom: BorderSide(color: CgmaColors.outlineVariant)),
      ),
      child: PageWidth(
        vertical: mobile ? 32 : 48,
        child: mobile
            ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [textCol, const SizedBox(height: 28), visual])
            : Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(flex: 7, child: textCol),
                  const SizedBox(width: 40),
                  Expanded(flex: 5, child: visual),
                ],
              ),
      ),
    );
  }

  Widget _buildKpis(bool mobile) {
    return ContentSection(
      vertical: 44,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 16,
            runSpacing: 12,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Indicateurs de performance nationale', style: mobile ? AppText.headlineLgMobile : AppText.headlineLg),
                    const SizedBox(height: 8),
                    Text(
                      'Données consolidées et anonymisées des 5 unités fonctionnelles du CGMA · Mise à jour quotidienne.',
                      style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              CgmaBadge('Campagne 2026 · Budget 4,95 Md FCFA', tone: CgmaBadgeTone.neutral),
            ],
          ),
          const SizedBox(height: 24),
          ResponsiveGrid(
            columns: 4,
            tabletColumns: 2,
            spacing: 16,
            children: const [
              KpiCard(label: 'Disponibilité du parc', footnote: 'Cible cadrage : ≥ 85 %', value: '87,5 %', badge: 'Conforme'),
              KpiCard(label: 'Délai de réponse devis', footnote: 'Engagement : ≤ 48 h ouvrées', value: '31 h', badge: 'Dans les délais'),
              KpiCard(label: 'Plan préventif (GMAO)', footnote: 'Cible cadrage : ≥ 95 %', value: '96,2 %', badge: 'Conforme'),
              KpiCard(label: 'Surfaces mécanisées', footnote: 'Bassins PTSA cumulés', value: '14 820 ha', badge: '9 provinces', badgeTone: CgmaBadgeTone.neutral),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDisponibilite(BuildContext context, bool mobile) {
    final list = _visibleProvinces;
    return ContentSection(
      key: _dispoKey,
      background: CgmaColors.surfaceContainerLow,
      topBorder: true,
      bottomBorder: true,
      vertical: 44,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!mobile)
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Disponibilité du parc par antenne provinciale', style: AppText.headlineLg),
                      const SizedBox(height: 8),
                      Text(
                        'Parc actif (hors machines réformées ou immobilisées définitivement) dans les 9 provinces du Gabon.',
                        style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                _provinceFilter(),
              ],
            )
          else ...[
            Text('Disponibilité du parc par antenne provinciale', style: AppText.headlineLgMobile),
            const SizedBox(height: 8),
            Text(
              'Parc actif (hors machines réformées ou immobilisées définitivement) dans les 9 provinces du Gabon.',
              style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            _provinceFilter(),
          ],
          const SizedBox(height: 24),
          if (list.isEmpty)
            const OutlineBox(child: Text('Aucune antenne ne correspond à ce filtre.'))
          else
            ResponsiveGrid(
              columns: 3,
              tabletColumns: 2,
              spacing: 16,
              children: [for (final p in list) _provinceCard(p)],
            ),
        ],
      ),
    );
  }

  Widget _provinceFilter() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Filtrer :', style: AppText.labelLg.copyWith(color: CgmaColors.onSurfaceVariant)),
        const SizedBox(width: 10),
        SizedBox(
          width: 250,
          child: CgmaDropdown(
            value: _filter,
            options: const ['Toutes les provinces (9)', 'Disponibilité ≥ 85 %', 'Sous tension (< 85 %)'],
            onChanged: (v) => setState(() => _filter = v),
          ),
        ),
      ],
    );
  }

  Widget _provinceCard(_Province p) {
    return CgmaCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name, style: AppText.titleLg),
                    const SizedBox(height: 2),
                    Text(p.antennas, style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w400)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              CgmaBadge(p.badge, tone: p.tense ? CgmaBadgeTone.warning : CgmaBadgeTone.success),
            ],
          ),
          const SizedBox(height: 12),
          Text(p.detail, style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant)),
          const SizedBox(height: 8),
          const CgmaProgressBar(value: 0.9, height: 6, color: CgmaColors.primaryContainer),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.call_outlined, size: 14, color: CgmaColors.onSurfaceVariant),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  p.phone,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.monoMd.copyWith(fontSize: 12, color: CgmaColors.onSurfaceVariant),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  p.status,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.labelSm.copyWith(
                    color: p.tense ? CgmaColors.onWarningContainer : CgmaColors.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTarifs(BuildContext context, bool mobile) {
    const rows = [
      ['Labour lourd — Tracteur 90 CV + charrue', 'Hectare (ha)', '35 000 FCFA', '48 000 FCFA', '65 000 FCFA', '-30 000 FCFA (46 %)'],
      ['Gyrobroyage / Préparation parcelle', 'Hectare (ha)', '24 000 FCFA', '32 000 FCFA', '42 000 FCFA', '-18 000 FCFA (43 %)'],
      ['Semis mécanisé de précision (maïs / soja)', 'Hectare (ha)', '18 500 FCFA', '25 000 FCFA', '34 000 FCFA', '-15 500 FCFA (46 %)'],
      ['Transport agricole (remorque 6 tonnes)', 'Heure (h)', '12 000 FCFA', '16 500 FCFA', '22 000 FCFA', '-10 000 FCFA (45 %)'],
    ];
    return ContentSection(
      key: _tarifsKey,
      vertical: 44,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 16,
            runSpacing: 12,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Grille tarifaire officielle & subventions', style: mobile ? AppText.headlineLgMobile : AppText.headlineLg),
                    const SizedBox(height: 8),
                    Text(
                      'Les 3 paliers tarifaires (Social, Intermédiaire, Commercial) sont validés par antenne. Chaque devis et facture détaille explicitement le montant de la subvention publique en FCFA.',
                      style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const CgmaBadge('Subvention État visible sur facture', tone: CgmaBadgeTone.secondary),
            ],
          ),
          const SizedBox(height: 24),
          CgmaTable(
            headers: const ['Opération & catégorie machine', 'Unité', 'Tarif Social (Producteur)', 'Intermédiaire (Coopérative)', 'Tarif Commercial', 'Subvention (Social)'],
            flex: const [3, 1, 2, 2, 2, 2],
            minWidth: 860,
            rows: [
              for (final r in rows)
                [
                  Text(r[0], style: AppText.labelLg),
                  Text(r[1], style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant)),
                  Text(r[2], style: AppText.monoMd.copyWith(fontWeight: FontWeight.w600)),
                  Text(r[3], style: AppText.monoMd.copyWith(fontWeight: FontWeight.w600)),
                  Text(r[4], style: AppText.monoMd.copyWith(fontWeight: FontWeight.w600, color: CgmaColors.onSurfaceVariant)),
                  Text(r[5], style: AppText.monoMd.copyWith(fontWeight: FontWeight.w600, color: CgmaColors.onSuccessContainer)),
                ],
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.verified_outlined, size: 16, color: CgmaColors.onSurfaceVariant),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Référentiel TAR-01 & SUB-01 · Tarifs contrôlés par la Direction Générale et publiés chaque trimestre.',
                  style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w400),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildParcours(BuildContext context, bool mobile) {
    const steps = [
      ('1. Demande multicanal', Icons.call_outlined, "Déposez votre besoin en antenne provinciale, par téléphone via la hotline tracée (+241 01 76 42 10) ou sur l'application mobile Producteur."),
      ('2. Devis & paiement sécurisé', Icons.request_quote_outlined, 'Recevez sous 48 h ouvrées un devis détaillant le prix, la subvention et le reste à charge. Réglez par Airtel Money, Moov Money ou au guichet.'),
      ('3. Intervention & sécurité', Icons.agriculture_outlined, "Mission réalisée sur parcelle agricole identifiée avec agent technique terrain (ou sans agent sur présentation d'un certificat CGMA valide)."),
    ];
    return ContentSection(
      key: _parcoursKey,
      background: CgmaColors.surfaceContainerLow,
      topBorder: true,
      vertical: 44,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Comment réserver une machine au CGMA', style: mobile ? AppText.headlineLgMobile : AppText.headlineLg),
          const SizedBox(height: 8),
          Text(
            "Un processus tracé du premier appel jusqu'au contrôle retour de la parcelle.",
            style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
          ResponsiveGrid(
            columns: 3,
            tabletColumns: 3,
            spacing: 16,
            children: [
              for (final s in steps)
                CgmaCard(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconTile(s.$2, size: 42, background: CgmaColors.primaryContainer, color: CgmaColors.onPrimaryContainer),
                      const SizedBox(height: 14),
                      Text(s.$1, style: AppText.titleLg),
                      const SizedBox(height: 8),
                      Text(s.$3, style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant)),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              CgmaButton(
                label: 'Explorer le catalogue des équipements',
                trailingIcon: Icons.arrow_forward,
                onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.catalogue, arguments: {'homeRoute': Routes.publicHome}),
              ),
              CgmaButton(
                label: 'Accéder à mon espace Producteur',
                variant: CgmaButtonVariant.secondary,
                onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.producerHome),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
