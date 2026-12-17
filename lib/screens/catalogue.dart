import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

class _Machine {
  const _Machine({
    required this.code,
    required this.owner,
    required this.name,
    required this.category,
    required this.province,
    required this.description,
    required this.tag,
    required this.price,
    required this.unit,
    required this.status,
    required this.image,
    this.available = true,
  });

  final String code;
  final String owner;
  final String name;
  final String category;
  final String province;
  final String description;
  final String tag;
  final String price;
  final String unit;
  final String status;
  final String image;
  final bool available;
}

const _machines = <_Machine>[
  _Machine(
    code: 'CGMA-EST-014',
    owner: 'État',
    name: 'Massey Ferguson 4709 (90 CV)',
    category: 'Tracteurs',
    province: 'Estuaire',
    description: 'Antenne Estuaire · Compteur : 1 420 h. Compatible charrue 3 socs, gyrobroyeur 1,8 m et semoir.',
    tag: 'Sans agent : certificat CGMA requis',
    price: '35 000 FCFA',
    unit: '/ ha',
    status: 'Disponible',
    image: 'node_8506726949252215900__img1.jpg',
  ),
  _Machine(
    code: 'CGMA-EST-041',
    owner: 'État',
    name: 'Charrue à disques 3 socs',
    category: 'Attelages & sols',
    province: 'Estuaire',
    description: 'Antenne Estuaire · Attelage 3 points catégorie II. Recommandée pour tracteurs 75 à 110 CV.',
    tag: 'Compatible : MF 4709, JD 5075E',
    price: '12 000 FCFA',
    unit: '/ ha',
    status: 'Disponible',
    image: 'node_8506726949252215900__img2.jpg',
  ),
  _Machine(
    code: 'CGMA-NGO-008',
    owner: 'État',
    name: 'Moissonneuse Yanmar YH850',
    category: 'Récolte',
    province: 'Ngounié',
    description: 'Antenne Ngounié (Mouila) · Compteur : 680 h. Récolte riziculture et céréales sur parcelles planes.',
    tag: 'Agent technique terrain inclus',
    price: '42 000 FCFA',
    unit: '/ ha',
    status: 'Disponible',
    image: 'node_8506726949252215900__img3.jpg',
  ),
  _Machine(
    code: 'CGMA-WOL-019',
    owner: 'État',
    name: 'Gyrobroyeur lourd 1,80 m',
    category: 'Attelages & sols',
    province: 'Woleu-Ntem',
    description: 'Antenne Woleu-Ntem (Oyem) · Retour prévu le 22 déc. 2026. Nettoyage jachères et sous-bois.',
    tag: 'Requiert tracteur ≥ 85 CV',
    price: '24 000 FCFA',
    unit: '/ ha',
    status: 'En mission',
    image: 'node_8506726949252215900__img4.jpg',
    available: false,
  ),
  _Machine(
    code: 'CGMA-OGL-011',
    owner: 'Coopérative',
    name: 'Remorque basculante 6 T',
    category: 'Transport',
    province: 'Ogooué-Lolo',
    description: 'Antenne Ogooué-Lolo (Koulamoutou) · Évacuation récoltes et intrants sur pistes rurales.',
    tag: 'Compatible : Tout tracteur ≥ 65 CV',
    price: '12 000 FCFA',
    unit: '/ h',
    status: 'Disponible',
    image: 'node_8506726949252215900__img5.jpg',
  ),
  _Machine(
    code: 'CGMA-HOG-005',
    owner: 'État',
    name: 'John Deere 5075E (75 CV)',
    category: 'Tracteurs',
    province: 'Haut-Ogooué',
    description: 'Antenne Haut-Ogooué (Franceville) · Compteur : 2 110 h. Révision préventive jusqu\'au 20 déc.',
    tag: 'OT préventif GMAO en cours',
    price: '30 000 FCFA',
    unit: '/ ha',
    status: 'Maintenance',
    image: 'node_8506726949252215900__img6.jpg',
    available: false,
  ),
];

const _categories = ['Tout le parc (6)', 'Tracteurs (2)', 'Attelages & sols (2)', 'Récolte (1)', 'Transport (1)'];
const _provinceOptions = [
  'Toutes les antennes (9 provinces)',
  'Estuaire (Libreville / Ntoum)',
  'Woleu-Ntem (Oyem)',
  'Ngounié (Mouila)',
  'Haut-Ogooué (Franceville)',
  'Ogooué-Lolo (Koulamoutou)',
];

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key, this.homeRoute = Routes.publicHome});

  /// Portal the "Accueil" link returns to (Public by default, but Producteur,
  /// Agent… when the catalogue is opened from an authenticated portal).
  final String homeRoute;

  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  final _searchController = TextEditingController();
  String _search = '';
  String _province = _provinceOptions.first;
  int _category = 0;
  bool _availableOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _search = '';
      _province = _provinceOptions.first;
      _category = 0;
      _availableOnly = false;
    });
  }

  bool _matchesCategory(_Machine m) {
    switch (_category) {
      case 1:
        return m.category == 'Tracteurs';
      case 2:
        return m.category == 'Attelages & sols';
      case 3:
        return m.category == 'Récolte';
      case 4:
        return m.category == 'Transport';
      default:
        return true;
    }
  }

  bool _matchesProvince(_Machine m) => _province.startsWith('Toutes') || _province.startsWith(m.province);

  bool _matchesSearch(_Machine m) {
    if (_search.trim().isEmpty) return true;
    final q = _search.trim().toLowerCase();
    return m.name.toLowerCase().contains(q) ||
        m.code.toLowerCase().contains(q) ||
        m.description.toLowerCase().contains(q) ||
        m.category.toLowerCase().contains(q);
  }

  List<_Machine> get _filtered => _machines
      .where((m) => _matchesCategory(m) && _matchesProvince(m) && _matchesSearch(m) && (!_availableOnly || m.available))
      .toList();

  void _reserve(_Machine m) {
    showCgmaMessage(context, '${m.name} ajouté à votre demande de devis (${m.code}).');
    Navigator.of(context).pushReplacementNamed(Routes.quoteRequest);
  }

  @override
  Widget build(BuildContext context) {
    final mobile = isMobileWidth(context);
    final list = _filtered;
    return PortalScaffold(
      portalLabel: 'Catalogue du Parc Agricole',
      activeLabel: 'Catalogue machines',
      showLogout: false,
      brandRoute: widget.homeRoute,
      navItems: [
        PortalNavItem(label: 'Accueil', route: widget.homeRoute),
        PortalNavItem(label: 'Catalogue machines', route: Routes.catalogue),
        PortalNavItem(label: 'Attelages & compatibilité', onTap: () => setState(() => _category = 2)),
        PortalNavItem(
          label: 'Tarifs FCFA',
          onTap: () => Navigator.of(context).pushReplacementNamed(Routes.publicHome, arguments: 'tarifs'),
        ),
      ],
      actions: [
        CgmaButton(
          label: 'Demander un devis',
          icon: Icons.request_quote_outlined,
          compact: true,
          onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.quoteRequest),
        ),
      ],
      drawerItems: [
        const PortalNavItem(label: 'Demander un devis', route: Routes.quoteRequest, icon: Icons.request_quote_outlined),
        PortalNavItem(
          label: widget.homeRoute == Routes.publicHome ? 'Portail Public CGMA' : 'Retour à mon espace',
          route: widget.homeRoute,
          icon: widget.homeRoute == Routes.publicHome ? Icons.public : Icons.home_outlined,
        ),
      ],
      footerLeft: 'Centre Gabonais de Machines Agricoles (CGMA) · Catalogue M01',
      footerRight: 'Identification QR code · 9 antennes provinciales · Hotline +241 01 76 42 10',
      banner: _buildBanner(context, mobile),
      body: ContentSection(
        vertical: 32,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (list.isEmpty)
              _emptyState(context)
            else
              ResponsiveGrid(
                columns: 3,
                tabletColumns: 2,
                spacing: 20,
                runSpacing: 20,
                children: [for (final m in list) _machineCard(context, m)],
              ),
            if (!mobile) const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildBanner(BuildContext context, bool mobile) {
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CgmaBadge('Inventaire M01 · Fiches QR vérifiées', tone: CgmaBadgeTone.success, icon: Icons.qr_code_2, ),
        const SizedBox(height: 14),
        Text('Catalogue des machines et équipements agricoles', style: mobile ? AppText.headlineLgMobile : AppText.headlineLg),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Text(
            "Consultez les équipements actifs par antenne provinciale, leur compatibilité d'attelage (PARC-06), les conditions de sécurité (RES-08) et le tarif social indicatif.",
            style: AppText.bodyLg.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
        ),
      ],
    );
    const stats = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MetaPill(icon: Icons.agriculture_outlined, label: '161 / 184 machines disponibles'),
        SizedBox(height: 8),
        MetaPill(icon: Icons.schedule_outlined, label: 'Réponse devis ≤ 48 h ouvrées'),
      ],
    );
    final filters = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (mobile) ...[
          _fieldLabel('Rechercher une machine ou un code'),
          CgmaInput(
            controller: _searchController,
            hint: 'Rechercher par modèle, code (ex. CGMA-EST) ou opération…',
            prefixIcon: Icons.search,
            onChanged: (v) => setState(() => _search = v),
          ),
          const SizedBox(height: 14),
          _fieldLabel('Filtrer par antenne provinciale'),
          CgmaDropdown(
            value: _province,
            options: _provinceOptions,
            onChanged: (v) => setState(() => _province = v),
          ),
          const SizedBox(height: 8),
          CgmaCheckRow(
            value: _availableOnly,
            onChanged: (v) => setState(() => _availableOnly = v),
            label: 'Disponibles uniquement',
          ),
        ] else
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Rechercher une machine ou un code'),
                    CgmaInput(
                      controller: _searchController,
                      hint: 'Rechercher par modèle, code (ex. CGMA-EST) ou opération…',
                      prefixIcon: Icons.search,
                      onChanged: (v) => setState(() => _search = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Filtrer par antenne provinciale'),
                    CgmaDropdown(
                      value: _province,
                      options: _provinceOptions,
                      onChanged: (v) => setState(() => _province = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Disponibilité'),
                    SizedBox(
                      height: 44,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: CgmaCheckRow(
                          value: _availableOnly,
                          onChanged: (v) => setState(() => _availableOnly = v),
                          label: 'Disponibles uniquement',
                          padding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        const SizedBox(height: 16),
        FilterPills(
          labels: _categories,
          initialIndex: _category,
          onChanged: (i) => setState(() => _category = i),
        ),
      ],
    );
    return Container(
      decoration: const BoxDecoration(
        color: CgmaColors.surfaceContainerLow,
        border: Border(bottom: BorderSide(color: CgmaColors.outlineVariant)),
      ),
      child: PageWidth(
        vertical: mobile ? 28 : 36,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (mobile) ...[header, const SizedBox(height: 16), stats] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: header),
                  const SizedBox(width: 32),
                  stats,
                ],
              ),
            const SizedBox(height: 24),
            filters,
          ],
        ),
      ),
    );
  }

  Widget _fieldLabel(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text, style: AppText.labelLg),
      );

  Widget _machineCard(BuildContext context, _Machine m) {
    final Color badgeBg;
    final Color badgeFg;
    switch (m.status) {
      case 'En mission':
        badgeBg = CgmaColors.warningContainer;
        badgeFg = CgmaColors.onWarningContainer;
      case 'Maintenance':
        badgeBg = CgmaColors.errorContainer;
        badgeFg = CgmaColors.onErrorContainer;
      default:
        badgeBg = CgmaColors.successContainer;
        badgeFg = CgmaColors.onSuccessContainer;
    }
    final bool available = m.status == 'Disponible';
    final bool planned = m.status == 'En mission';
    return CgmaCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              StitchImage(m.image, height: 190, width: double.infinity),
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(CgmaRadius.full)),
                  child: Text(m.status, style: AppText.labelSm.copyWith(color: badgeFg, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(m.code, style: AppText.monoMd.copyWith(fontSize: 11.5, color: CgmaColors.onSurfaceVariant)),
                    const Spacer(),
                    Text('Propriétaire : ${m.owner}', style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w400)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(m.name, style: AppText.titleLg),
                const SizedBox(height: 8),
                Text(m.description, style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant)),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: CgmaColors.surfaceContainerLow, borderRadius: BorderRadius.circular(6)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        planned ? Icons.event_available_outlined : (available ? Icons.verified_outlined : Icons.build_outlined),
                        size: 14,
                        color: CgmaColors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Flexible(child: Text(m.tag, style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant))),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
            decoration: const BoxDecoration(
              color: CgmaColors.surfaceContainerLow,
              border: Border(top: BorderSide(color: CgmaColors.outlineVariant)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Tarif Social', style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w400)),
                      const SizedBox(height: 2),
                      Text('${m.price} ${m.unit}', style: AppText.titleLg.copyWith(fontFamily: CgmaFonts.mono, fontWeight: FontWeight.w600, fontSize: 18)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (available)
                  CgmaButton(label: 'Réserver', compact: true, onPressed: () => _reserve(m))
                else if (planned)
                  CgmaButton(
                    label: 'Planifier',
                    variant: CgmaButtonVariant.secondary,
                    compact: true,
                    onPressed: () {
                      showCgmaMessage(context, 'Créneau à planifier dès le retour de ${m.name} (22 déc. 2026).');
                      Navigator.of(context).pushReplacementNamed(Routes.quoteRequest);
                    },
                  )
                else
                  CgmaButton(
                    label: 'Indisponible',
                    variant: CgmaButtonVariant.tonal,
                    compact: true,
                    onPressed: () => showCgmaMessage(context, '${m.name} est en maintenance préventive GMAO jusqu\'au 20 déc. 2026.'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    return CgmaCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: Column(
        children: [
          const IconTile(Icons.search_off, size: 52, background: CgmaColors.surfaceContainer, color: CgmaColors.onSurfaceVariant),
          const SizedBox(height: 16),
          Text('Aucun équipement ne correspond aux filtres', style: AppText.headlineMd, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Text(
              'Élargissez votre recherche à toutes les provinces ou affichez les machines en cours de mission.',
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
