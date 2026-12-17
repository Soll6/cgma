import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

class _Certificate {
  const _Certificate({
    required this.id,
    required this.title,
    required this.holderShort,
    required this.holderFull,
    required this.note,
    required this.expiry,
    required this.valid,
    required this.statusLine,
  });

  final String id;
  final String title;
  final String holderShort;
  final String holderFull;
  final String note;
  final String expiry;
  final bool valid;
  final String statusLine;

  String get subtitle => 'Titulaire : $holderShort · Note pratique : $note · Expire le $expiry';
}

const _certificates = <_Certificate>[
  _Certificate(
    id: 'CGMA-FOR-2026-0418',
    title: 'Conduite Tracteur & Sécurité',
    holderShort: 'J.-B. Ndong',
    holderFull: 'Jean-Baptiste Ndong (Coopérative Ntoum Vivriers)',
    note: '17,5/20',
    expiry: '15/11/2027',
    valid: true,
    statusLine: 'Valide · Location sans agent autorisée',
  ),
  _Certificate(
    id: 'CGMA-FOR-2026-0392',
    title: 'Sécurité & Attelages portés',
    holderShort: 'M.-C. Obame',
    holderFull: 'Marie-Claire Obame (Coopérative Ntoum Vivriers)',
    note: '16,0/20',
    expiry: '02/09/2027',
    valid: true,
    statusLine: 'Valide · Location sans agent autorisée',
  ),
  _Certificate(
    id: 'CGMA-FOR-2025-0114',
    title: 'Conduite Tracteur agricole',
    holderShort: 'S. Ella',
    holderFull: 'Sylvain Ella (Coopérative Ntoum Vivriers)',
    note: '15,0/20',
    expiry: '10/01/2027',
    valid: false,
    statusLine: 'À renouveler · Expiration prochaine',
  ),
];

class _Course {
  const _Course(this.duration, this.title, this.description, this.tag, this.icon);

  final String duration;
  final String title;
  final String description;
  final String tag;
  final IconData icon;
}

const _courses = <_Course>[
  _Course(
    '2 jours',
    'Sécurité & Prévention terrain',
    'Règles de sécurité RES-08, attelage/dételage sans risque, pentes, signalisation et gestes d\'urgence.',
    'Prérequis location autonome',
    Icons.health_and_safety_outlined,
  ),
  _Course(
    '5 jours',
    'Conduite de tracteurs & attelages',
    'Prise en main tracteur 75–90 CV, réglage charrue 3 socs, gyrobroyeur et semis de précision sur parcelle.',
    'Évaluation pratique notée',
    Icons.agriculture_outlined,
  ),
  _Course(
    '3 jours',
    'Maintenance de premier niveau',
    'Checklists départ/retour, contrôle niveaux et filtres, graissage quotidien et signalement de panne GMAO.',
    'Gestionnaires & conducteurs',
    Icons.build_outlined,
  ),
];

class _Session {
  const _Session({
    required this.id,
    required this.module,
    required this.trainer,
    required this.location,
    required this.antenne,
    required this.dates,
    required this.free,
    required this.total,
  });

  final String id;
  final String module;
  final String trainer;
  final String location;
  final String antenne;
  final String dates;
  final int free;
  final int total;

  String get places => '$free / $total libres';
}

const _sessions = <_Session>[
  _Session(
    id: 'securite-estuaire',
    module: 'Sécurité & Prévention terrain',
    trainer: 'H. Nguema',
    location: 'Estuaire · Ferme-école Ntoum',
    antenne: 'Estuaire',
    dates: '06–07 janv. 2027',
    free: 6,
    total: 15,
  ),
  _Session(
    id: 'conduite-woleu',
    module: 'Conduite de tracteurs & attelages',
    trainer: 'A. Biyogho',
    location: "Woleu-Ntem · Antenne d'Oyem",
    antenne: 'Woleu-Ntem',
    dates: '13–17 janv. 2027',
    free: 4,
    total: 12,
  ),
  _Session(
    id: 'maintenance-ngounie',
    module: 'Maintenance de premier niveau',
    trainer: 'C. Moussavou',
    location: 'Ngounié · Antenne de Mouila',
    antenne: 'Ngounié',
    dates: '20–22 janv. 2027',
    free: 8,
    total: 15,
  ),
  _Session(
    id: 'securite-haut-ogooue',
    module: 'Sécurité & Prévention terrain',
    trainer: 'L. Ondo',
    location: 'Haut-Ogooué · Franceville',
    antenne: 'Haut-Ogooué',
    dates: '27–28 janv. 2027',
    free: 9,
    total: 15,
  ),
];

const _antenneOptions = <String>[
  'Toutes les antennes',
  'Estuaire (Ferme-école Ntoum)',
  'Woleu-Ntem (Oyem)',
  'Ngounié (Mouila)',
  'Haut-Ogooué (Franceville)',
];

const _antenneKeys = <String>['', 'Estuaire', 'Woleu-Ntem', 'Ngounié', 'Haut-Ogooué'];

/// Vector QR pattern from the Stitch verification card.
class _QrPainter extends CustomPainter {
  const _QrPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 96;
    final paint = Paint()..color = CgmaColors.primary;
    final accent = Paint()..color = CgmaColors.success;
    final stroke = Paint()
      ..color = CgmaColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4 * s;

    void frame(double x, double y) {
      canvas.drawRect(Rect.fromLTWH(x * s, y * s, 24 * s, 24 * s), stroke);
    }

    void block(double x, double y, double w, double h, [Paint? p]) {
      canvas.drawRect(Rect.fromLTWH(x * s, y * s, w * s, h * s), p ?? paint);
    }

    frame(6, 6);
    block(13, 13, 10, 10);
    frame(66, 6);
    block(73, 13, 10, 10);
    frame(6, 66);
    block(13, 73, 10, 10);
    block(40, 10, 8, 8);
    block(40, 24, 16, 8);
    block(10, 42, 14, 8);
    block(34, 42, 18, 14, accent);
    block(62, 42, 24, 8);
    block(40, 66, 12, 12);
    block(62, 62, 14, 14);
    block(78, 78, 12, 12);
  }

  @override
  bool shouldRepaint(covariant _QrPainter oldDelegate) => false;
}

class FormationsScreen extends StatefulWidget {
  const FormationsScreen({super.key});

  @override
  State<FormationsScreen> createState() => _FormationsScreenState();
}

class _FormationsScreenState extends State<FormationsScreen> {
  final _verifyController = TextEditingController();
  final _sessionsKey = GlobalKey();
  final Set<String> _enrolled = <String>{};

  int _selectedCert = 0;
  int _antenneIndex = 0;
  String? _verifyResult;
  bool? _verifyOk;

  @override
  void dispose() {
    _verifyController.dispose();
    super.dispose();
  }

  List<_Session> get _visibleSessions {
    final key = _antenneKeys[_antenneIndex];
    if (key.isEmpty) return _sessions;
    return _sessions.where((s) => s.antenne == key).toList();
  }

  void _scrollToSessions() {
    final ctx = _sessionsKey.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOutCubic,
      alignment: 0.02,
    );
  }

  void _verify() {
    final raw = _verifyController.text.trim().toUpperCase();
    setState(() {
      if (raw.isEmpty) {
        _verifyOk = null;
        _verifyResult = 'Saisissez un numéro de certificat (ex. CGMA-FOR-2026-0418).';
      } else if (raw.contains('2026-0418') || raw.contains('2026-0392')) {
        _verifyOk = true;
        _verifyResult = 'Certificat $raw authentifié et valide (RES-08 conforme).';
      } else {
        _verifyOk = false;
        _verifyResult = 'Certificat $raw vérifié : renouvellement recommandé avant la prochaine mission.';
      }
    });
  }

  void _enroll(_Session s) {
    setState(() => _enrolled.add(s.id));
    showCgmaMessage(
      context,
      'Pré-inscription enregistrée pour « ${s.module} » à ${s.location}. L\'antenne vous contactera avant la session.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final cert = _certificates[_selectedCert];
    final sessions = _visibleSessions;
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
      activeLabel: 'Formations',
      accountName: 'Coopérative Ntoum Vivriers',
      accountRole: 'Producteur · CLI-06',
      onAccountTap: () => Navigator.of(context).pushReplacementNamed(Routes.profileProducer),
      actions: [
        CgmaButton(
          label: 'Voir les sessions',
          icon: Icons.event_outlined,
          compact: true,
          onPressed: _scrollToSessions,
        ),
        CgmaButton(
          label: 'Quitter',
          icon: Icons.logout,
          variant: CgmaButtonVariant.secondary,
          compact: true,
          onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(Routes.accessPortal, (route) => false),
        ),
      ],
      banner: const PageBanner(
        leading: BannerEyebrow(
          'Module M07 · Ferme-école & Certifications QR (FOR-01 à FOR-03)',
          icon: Icons.school_outlined,
          tone: CgmaBadgeTone.success,
        ),
        title: 'Formations et certifications',
        subtitle:
            'Consultez le catalogue des formations pratiques, inscrivez vos membres aux sessions en antenne et vérifiez la validité des attestations par QR code.',
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ContentSection(
            vertical: 40,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final certs = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SectionHeader(
                      title: 'Suivi des certifications obtenues',
                      subtitle:
                          'Règle RES-08 : un certificat valide est exigé pour toute location sans agent technique.',
                    ),
                    const SizedBox(height: 16),
                    for (var i = 0; i < _certificates.length; i++) ...[
                      if (i > 0) const SizedBox(height: 12),
                      _certCard(i),
                    ],
                  ],
                );
                final verifier = _verifierCard(cert);
                if (constraints.maxWidth < 1024) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [certs, const SizedBox(height: 20), verifier],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: certs),
                    const SizedBox(width: 24),
                    Expanded(flex: 5, child: verifier),
                  ],
                );
              },
            ),
          ),
          ContentSection(
            background: CgmaColors.surfaceContainerLow,
            topBorder: true,
            bottomBorder: true,
            vertical: 40,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionHeader(
                  title: 'Catalogue des formations CGMA',
                  subtitle:
                      'Modules dispensés dans les fermes-écoles et antennes provinciales par des agents habilités formateurs.',
                ),
                const SizedBox(height: 20),
                ResponsiveGrid(
                  columns: 3,
                  tabletColumns: 2,
                  mobileColumns: 1,
                  spacing: 16,
                  runSpacing: 16,
                  children: [for (final c in _courses) _courseCard(c)],
                ),
              ],
            ),
          ),
          ContentSection(
            key: _sessionsKey,
            vertical: 40,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionHeader(
                  title: 'Calendrier des prochaines sessions',
                  subtitle:
                      "Émargement et évaluation assurés par un agent d'antenne habilité formateur (FOR-02).",
                ),
                const SizedBox(height: 16),
                _antenneFilter(),
                const SizedBox(height: 16),
                if (sessions.isEmpty)
                  _emptySessions()
                else
                  CgmaTable(
                    headers: const [
                      'Module de formation',
                      'Antenne / Lieu',
                      'Dates',
                      'Places',
                      'Inscription',
                    ],
                    flex: const [3, 3, 2, 2, 2],
                    minWidth: 900,
                    rows: [
                      for (final s in sessions)
                        [
                          cellStack(s.module, secondary: 'Formateur : ${s.trainer}'),
                          Text(s.location, style: AppText.bodyMd),
                          Text(s.dates, style: AppText.labelLg),
                          _placesCell(s),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: _enrolled.contains(s.id)
                                ? const CgmaBadge(
                                    'Pré-inscrit ✓',
                                    tone: CgmaBadgeTone.success,
                                    icon: Icons.check_circle_outline,
                                  )
                                : CgmaButton(
                                    label: 'Pré-inscrire',
                                    compact: true,
                                    onPressed: () => _enroll(s),
                                  ),
                          ),
                        ],
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
      footerLeft: 'Centre Gabonais de Machines Agricoles (CGMA) · Formations M07',
      footerRight: 'Attestations vérifiables par QR (FOR-03) · Hotline +241 01 76 42 10',
    );
  }

  Widget _certCard(int index) {
    final c = _certificates[index];
    final selected = _selectedCert == index;
    void select() => setState(() => _selectedCert = index);
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              '#${c.id}',
              style: AppText.monoMd.copyWith(fontSize: 12.5, color: CgmaColors.onSurfaceVariant),
            ),
            CgmaBadge(
              c.valid ? 'Valide' : 'À renouveler',
              tone: c.valid ? CgmaBadgeTone.success : CgmaBadgeTone.warning,
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(c.title, style: AppText.titleLg),
        const SizedBox(height: 4),
        Text(
          c.subtitle,
          style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
        ),
      ],
    );
    final button = CgmaButton(
      label: 'Afficher QR',
      icon: Icons.qr_code_2,
      variant: CgmaButtonVariant.secondary,
      compact: true,
      onPressed: select,
    );
    return CgmaCard(
      borderColor: selected ? CgmaColors.primary : CgmaColors.outlineVariant,
      onTap: select,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 440) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [info, const SizedBox(height: 12), button],
            );
          }
          return Row(
            children: [
              Expanded(child: info),
              const SizedBox(width: 12),
              button,
            ],
          );
        },
      ),
    );
  }

  Widget _verifierCard(_Certificate cert) {
    final Color statusColor = cert.valid ? CgmaColors.success : CgmaColors.warning;
    return CgmaCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Vérification par QR code', style: AppText.titleLg),
                      const SizedBox(height: 2),
                      Text(
                        'Attestation officielle CGMA (FOR-03)',
                        style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.verified_outlined, size: 24, color: CgmaColors.primary),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: CgmaColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(CgmaRadius.base),
                border: Border.all(color: CgmaColors.outlineVariant),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  const qr = SizedBox(
                    width: 104,
                    height: 104,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: CgmaColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.all(Radius.circular(CgmaRadius.base)),
                        border: Border.fromBorderSide(BorderSide(color: CgmaColors.outlineVariant)),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(8),
                        child: CustomPaint(painter: _QrPainter()),
                      ),
                    ),
                  );
                  final details = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '#${cert.id}',
                        style: AppText.monoMd.copyWith(
                          color: CgmaColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        cert.title,
                        style: AppText.titleMd.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        cert.holderFull,
                        style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        cert.statusLine,
                        style: AppText.labelSm.copyWith(color: statusColor, fontWeight: FontWeight.w700),
                      ),
                    ],
                  );
                  if (constraints.maxWidth < 340) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [qr, const SizedBox(height: 12), details],
                    );
                  }
                  return Row(
                    children: [
                      qr,
                      const SizedBox(width: 16),
                      Expanded(child: details),
                    ],
                  );
                },
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: CgmaColors.outlineVariant)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsets.only(bottom: 6),
                  child: FieldLabel('Vérifier un identifiant de certificat'),
                ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final input = CgmaInput(
                      controller: _verifyController,
                      hint: 'Ex. CGMA-FOR-2026-0418',
                      prefixIcon: Icons.qr_code_scanner_outlined,
                      onSubmitted: (_) => _verify(),
                    );
                    final button = CgmaButton(label: 'Vérifier', onPressed: _verify);
                    if (constraints.maxWidth < 300) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [input, const SizedBox(height: 8), button],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: input),
                        const SizedBox(width: 8),
                        button,
                      ],
                    );
                  },
                ),
                if (_verifyResult != null) ...[
                  const SizedBox(height: 12),
                  CgmaCallout(
                    tone: _verifyOk == null
                        ? CgmaBadgeTone.info
                        : (_verifyOk! ? CgmaBadgeTone.success : CgmaBadgeTone.warning),
                    icon: _verifyOk == null
                        ? Icons.info_outline
                        : (_verifyOk! ? Icons.verified_outlined : Icons.warning_amber_outlined),
                    child: Text(_verifyResult!),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _courseCard(_Course c) {
    return CgmaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CgmaBadge(c.duration, tone: CgmaBadgeTone.neutral),
              const Spacer(),
              Icon(c.icon, size: 22, color: CgmaColors.primary),
            ],
          ),
          const SizedBox(height: 14),
          Text(c.title, style: AppText.titleLg),
          const SizedBox(height: 8),
          Text(
            c.description,
            style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(Icons.workspace_premium_outlined, size: 16, color: CgmaColors.secondary),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  c.tag,
                  style: AppText.labelSm.copyWith(
                    color: CgmaColors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _antenneFilter() {
    final label = Text('Antenne :', style: AppText.labelLg);
    final dropdown = CgmaDropdown(
      value: _antenneOptions[_antenneIndex],
      options: _antenneOptions,
      icon: Icons.location_on_outlined,
      onChanged: (v) => setState(() => _antenneIndex = _antenneOptions.indexOf(v)),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 560) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [label, const SizedBox(height: 6), dropdown],
          );
        }
        return Row(
          children: [
            label,
            const SizedBox(width: 12),
            SizedBox(width: 320, child: dropdown),
          ],
        );
      },
    );
  }

  Widget _placesCell(_Session s) {
    final ratio = s.free / s.total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          s.places,
          style: AppText.labelLg.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        ),
        const SizedBox(height: 5),
        SizedBox(
          width: 96,
          child: CgmaProgressBar(
            value: ratio,
            height: 6,
            color: ratio < 0.35 ? CgmaColors.warning : CgmaColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _emptySessions() {
    return CgmaCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: Column(
        children: [
          const IconTile(
            Icons.event_busy_outlined,
            size: 48,
            background: CgmaColors.surfaceContainer,
            color: CgmaColors.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          Text(
            'Aucune session programmée pour cette antenne',
            style: AppText.titleMd,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          CgmaButton(
            label: 'Toutes les antennes',
            variant: CgmaButtonVariant.secondary,
            compact: true,
            onPressed: () => setState(() => _antenneIndex = 0),
          ),
        ],
      ),
    );
  }
}
