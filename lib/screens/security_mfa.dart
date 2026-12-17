import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/cgma_logo.dart';
import '../widgets/portal_shell.dart';
import '../widgets/ui.dart';

class SecurityMfaScreen extends StatefulWidget {
  const SecurityMfaScreen({super.key});

  @override
  State<SecurityMfaScreen> createState() => _SecurityMfaScreenState();
}

class _SecurityMfaScreenState extends State<SecurityMfaScreen> {
  bool _mfaTab = false;
  String _espace = 'Agent d\'antenne';
  final _contactController = TextEditingController();
  final _codeController = TextEditingController();
  bool _resetSent = false;
  bool _mfaActivated = false;

  @override
  void dispose() {
    _contactController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _sendReset() {
    if (_contactController.text.trim().isEmpty) {
      showCgmaMessage(
        context,
        'Renseignez votre adresse e-mail professionnelle ou votre numéro de téléphone.',
      );
      return;
    }
    setState(() => _resetSent = true);
    showCgmaMessage(
      context,
      'Lien de réinitialisation envoyé sur le canal vérifié (validité 15 min).',
    );
  }

  void _activateMfa() {
    if (_codeController.text.trim().length != 6) {
      showCgmaMessage(
        context,
        'Saisissez le code temporaire à 6 chiffres de votre application.',
      );
      return;
    }
    setState(() => _mfaActivated = true);
    showCgmaMessage(
      context,
      'Enrôlement MFA validé. Conservez vos codes de secours.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final mobile = isMobileWidth(context);
    return Scaffold(
      backgroundColor: CgmaColors.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const InstitutionalTopBar(
              text: 'République Gabonaise · Ministère de l\'Agriculture · CGMA',
              hotline: 'Sécurité des accès · SSO & MFA',
              location: 'Libreville (UTC+1)',
            ),
            Container(
              decoration: const BoxDecoration(
                color: CgmaColors.surfaceContainerLowest,
                border: Border(
                  bottom: BorderSide(color: CgmaColors.outlineVariant),
                ),
              ),
              child: PageWidth(
                vertical: 14,
                child: Row(
                  children: [
                    const CgmaLogo(size: 42),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'CGMA',
                            style: AppText.titleLg.copyWith(
                              color: CgmaColors.primary,
                              fontWeight: FontWeight.w800,
                              height: 1.05,
                            ),
                          ),
                          Text(
                            'Récupération & Enrôlement MFA',
                            style: AppText.labelSm.copyWith(
                              color: CgmaColors.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    CgmaButton(
                      label: mobile ? 'Retour' : "Portail d'accès global",
                      icon: Icons.arrow_back,
                      variant: CgmaButtonVariant.secondary,
                      compact: true,
                      onPressed: () =>
                          Navigator.of(context)
                              .pushReplacementNamed(Routes.accessPortal),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Scrollbar(
                child: SingleChildScrollView(
                  primary: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        color: CgmaColors.surfaceContainerLow,
                        padding: EdgeInsets.symmetric(
                          vertical: mobile ? 28 : 40,
                        ),
                        child: PageWidth(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 880),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Sécurité du compte & Authentification',
                                  style: mobile
                                      ? AppText.headlineLgMobile
                                      : AppText.headlineLg,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'Réinitialisez votre mot de passe ou activez votre second facteur TOTP obligatoire pour accéder aux portails métier CGMA.',
                                  style: AppText.bodyLg.copyWith(
                                    color: CgmaColors.onSurfaceVariant,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 24),
                                Center(
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: CgmaColors.surfaceContainer,
                                      borderRadius: BorderRadius.circular(
                                        CgmaRadius.md,
                                      ),
                                      border: Border.all(
                                        color: CgmaColors.outlineVariant,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        _tab(
                                          'Mot de passe oublié',
                                          !_mfaTab,
                                          () => setState(() => _mfaTab = false),
                                        ),
                                        _tab(
                                          'Enrôlement MFA (TOTP)',
                                          _mfaTab,
                                          () => setState(() => _mfaTab = true),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                _mfaTab
                                    ? _mfaPanel(mobile)
                                    : _resetPanel(mobile),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Container(
                        decoration: const BoxDecoration(
                          color: CgmaColors.surfaceContainerLowest,
                          border: Border(
                            top: BorderSide(color: CgmaColors.outlineVariant),
                          ),
                        ),
                        child: PageWidth(
                          vertical: 20,
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            spacing: 24,
                            runSpacing: 8,
                            children: [
                              Text(
                                'CGMA — Centre Gabonais de Machinisme Agricole · Sécurité des accès',
                                style: AppText.labelSm.copyWith(
                                  color: CgmaColors.onSurfaceVariant,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                'Ministère de l\'Agriculture · Libreville, Gabon',
                                style: AppText.labelSm.copyWith(
                                  color: CgmaColors.outline,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tab(String label, bool selected, VoidCallback onTap) {
    return Material(
      color: selected ? CgmaColors.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(CgmaRadius.base),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(CgmaRadius.base),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isMobileWidth(context) ? 12 : 24,
            vertical: 10,
          ),
          child: Text(
            label,
            style: AppText.labelSm.copyWith(
              color: selected
                  ? CgmaColors.onPrimary
                  : CgmaColors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  Widget _resetPanel(bool mobile) {
    return CgmaCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Réinitialisation du mot de passe', style: AppText.titleLg),
          const SizedBox(height: 6),
          Text(
            'Un lien temporaire valable 15 minutes sera envoyé sur votre canal vérifié.',
            style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          if (mobile) ...[
            _label('Espace métier concerné'),
            CgmaDropdown(
              value: _espace,
              icon: Icons.apartment_outlined,
              options: const [
                'Agent d\'antenne',
                'Responsable d\'antenne',
                'Agent technique de terrain',
                'Producteur / Coopérative',
                'Direction générale',
                'Tutelle / Auditeur',
                'Administrateur SI',
              ],
              onChanged: (v) => setState(() => _espace = v),
            ),
            const SizedBox(height: 14),
            _label('Adresse e-mail professionnelle ou N° téléphone'),
            CgmaInput(
              controller: _contactController,
              hint: 'nom@cgma.ga ou +241 06 00 00 00',
              prefixIcon: Icons.alternate_email,
            ),
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Espace métier concerné'),
                      CgmaDropdown(
                        value: _espace,
                        icon: Icons.apartment_outlined,
                        options: const [
                          'Agent d\'antenne',
                          'Responsable d\'antenne',
                          'Agent technique de terrain',
                          'Producteur / Coopérative',
                          'Direction générale',
                          'Tutelle / Auditeur',
                          'Administrateur SI',
                        ],
                        onChanged: (v) => setState(() => _espace = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 5,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Adresse e-mail professionnelle ou N° téléphone'),
                      CgmaInput(
                        controller: _contactController,
                        hint: 'nom@cgma.ga ou +241 06 00 00 00',
                        prefixIcon: Icons.alternate_email,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          const SizedBox(height: 16),
          CgmaButton(
            label: 'Envoyer le lien de réinitialisation',
            icon: Icons.mail_outline,
            onPressed: _sendReset,
          ),
          if (_resetSent) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: CgmaColors.successContainer,
                borderRadius: BorderRadius.circular(CgmaRadius.base),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.mark_email_read_outlined,
                    size: 18,
                    color: CgmaColors.onSuccessContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Lien sécurisé envoyé (validité 15 min). L\'opération a été tracée dans le journal d\'audit.',
                      style: AppText.bodyMd.copyWith(
                        color: CgmaColors.onSuccessContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _mfaPanel(bool mobile) {
    return CgmaCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Enrôlement MFA obligatoire (TOTP)', style: AppText.titleLg),
          const SizedBox(height: 6),
          Text(
            'Scannez le code QR avec votre application d\'authentification puis confirmez le code à 6 chiffres.',
            style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: CgmaColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(CgmaRadius.md),
              border: Border.all(color: CgmaColors.outlineVariant),
            ),
            child: mobile
                ? Column(
                    children: [_qr(), const SizedBox(height: 16), _manualKey()],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _qr(),
                      const SizedBox(width: 24),
                      Expanded(child: _manualKey()),
                    ],
                  ),
          ),
          const SizedBox(height: 18),
          if (mobile) ...[
            _label('Code temporaire à 6 chiffres'),
            CgmaInput(
              controller: _codeController,
              hint: '123456',
              prefixIcon: Icons.pin_outlined,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            CgmaButton(
              label: 'Activer le MFA',
              icon: Icons.verified_user_outlined,
              expand: true,
              onPressed: _activateMfa,
            ),
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Code temporaire à 6 chiffres'),
                      CgmaInput(
                        controller: _codeController,
                        hint: '123456',
                        prefixIcon: Icons.pin_outlined,
                        keyboardType: TextInputType.number,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                CgmaButton(
                  label: 'Activer le MFA',
                  icon: Icons.verified_user_outlined,
                  onPressed: _activateMfa,
                ),
              ],
            ),
          if (_mfaActivated) ...[
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: CgmaColors.successContainer,
                borderRadius: BorderRadius.circular(CgmaRadius.base),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.verified_user,
                        size: 18,
                        color: CgmaColors.onSuccessContainer,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Enrôlement MFA validé',
                        style: AppText.labelLg.copyWith(
                          color: CgmaColors.onSuccessContainer,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Codes de secours : 8421-9012 · 3319-4820 · 7740-1129',
                    style: AppText.monoMd.copyWith(
                      color: CgmaColors.onSuccessContainer,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _manualKey() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Clé de configuration manuelle',
          style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: CgmaColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(CgmaRadius.base),
            border: Border.all(color: CgmaColors.outlineVariant),
          ),
          child: Text(
            'CGMA-TOTP-7F4K-9M2P',
            style: AppText.monoMd.copyWith(letterSpacing: 0.6),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Compatible FreeOTP, Google Authenticator et Microsoft Authenticator.',
          style: AppText.labelSm.copyWith(
            color: CgmaColors.onSurfaceVariant,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _qr() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: CgmaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(CgmaRadius.base),
        border: Border.all(color: CgmaColors.outlineVariant),
      ),
      child: SizedBox(
        width: 128,
        height: 128,
        child: CustomPaint(painter: _QrPainter()),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text, style: AppText.labelLg),
  );
}

/// Decorative QR-style pattern for the TOTP enrollment placeholder.
class _QrPainter extends CustomPainter {
  static const _size = 21;

  static bool _finder(int r, int c, int originR, int originC) {
    final dr = r - originR;
    final dc = c - originC;
    if (dr < 0 || dc < 0 || dr > 6 || dc > 6) return false;
    final border = dr == 0 || dr == 6 || dc == 0 || dc == 6;
    final core = dr >= 2 && dr <= 4 && dc >= 2 && dc <= 4;
    return border || core;
  }

  static bool _reserved(int r, int c) =>
      _finder(r, c, 0, 0) ||
      _finder(r, c, 0, _size - 7) ||
      _finder(r, c, _size - 7, 0) ||
      (r <= 7 && c <= 7) ||
      (r <= 7 && c >= _size - 8) ||
      (r >= _size - 8 && c <= 7);

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / _size;
    final fill = Paint()..color = CgmaColors.onSurface;
    for (var r = 0; r < _size; r++) {
      for (var c = 0; c < _size; c++) {
        final on = _reserved(r, c)
            ? (_finder(r, c, 0, 0) ||
                  _finder(r, c, 0, _size - 7) ||
                  _finder(r, c, _size - 7, 0))
            : ((r * 7 + c * 11 + r * c) % 5 < 2);
        if (!on) continue;
        canvas.drawRect(Rect.fromLTWH(c * cell, r * cell, cell, cell), fill);
      }
    }
    final logoBg = Paint()..color = CgmaColors.surfaceContainerLowest;
    final logoArea = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: cell * 5,
      height: cell * 5,
    );
    canvas.drawRect(logoArea, logoBg);
    final leaf = Paint()..color = CgmaColors.primary;
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      cell * 1.6,
      leaf,
    );
  }

  @override
  bool shouldRepaint(covariant _QrPainter oldDelegate) => false;
}
