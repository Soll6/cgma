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

const _dossierOptions = <String>[
  'RES-2026-0845 · Coopérative Bikele · Reste dû 115 000 FCFA',
  'RES-2026-0842 · Coopérative Ntoum Agro · Solde 105 000 FCFA',
  'CAU-2026-115 · Ferme Owendo · Caution Tracteur 150 000 FCFA',
];

const _modeOptions = <String>[
  'Espèces guichet (double validation)',
  'Airtel Money (lien / USSD)',
  'Moov Money (lien / USSD)',
];

class _ReceiptData {
  const _ReceiptData({
    required this.number,
    required this.dateTime,
    required this.payer,
    required this.dossier,
    required this.mode,
    required this.amount,
  });

  final String number;
  final String dateTime;
  final String payer;
  final String dossier;
  final String mode;
  final String amount;
}

const _defaultReceipt = _ReceiptData(
  number: 'REC-EST-2026-0419',
  dateTime: '17/12/2026 · 11:42 UTC+1',
  payer: 'Coopérative Ntoum Agro',
  dossier: 'RES-2026-0842 · Solde Tracteur 90 CV (6 ha)',
  mode: 'Espèces — Double validé',
  amount: '105 000 FCFA',
);

class _MobileMoneyTx {
  const _MobileMoneyTx({
    required this.id,
    required this.operatorName,
    required this.phone,
    required this.dossier,
    required this.amount,
    required this.status,
  });

  final String id;
  final String operatorName;
  final String phone;
  final String dossier;
  final String amount;
  final String status;

  bool get pending => status.toLowerCase().contains('attente');
}

const _mobileMoneyTransactions = <_MobileMoneyTx>[
  _MobileMoneyTx(
    id: 'TXN-AM-98412',
    operatorName: 'Airtel Money',
    phone: '+241 07 45 12 88',
    dossier: 'RES-2026-0844 · Coopérative Cocobeach',
    amount: '420 000 FCFA',
    status: 'Confirmé (200 OK)',
  ),
  _MobileMoneyTx(
    id: 'TXN-MM-44209',
    operatorName: 'Moov Money',
    phone: '+241 06 21 90 34',
    dossier: 'RES-2026-0840 · Ferme Malibé 2',
    amount: '280 000 FCFA',
    status: 'Confirmé (200 OK)',
  ),
  _MobileMoneyTx(
    id: 'TXN-AM-98405',
    operatorName: 'Airtel Money',
    phone: '+241 07 89 31 02',
    dossier: 'RES-2026-0839 · Coopérative Kougouleu',
    amount: '300 000 FCFA',
    status: 'Callback en attente',
  ),
  _MobileMoneyTx(
    id: 'TXN-MM-44198',
    operatorName: 'Moov Money',
    phone: '+241 06 54 11 76',
    dossier: 'RES-2026-0836 · M. Alain Nguema',
    amount: '180 000 FCFA',
    status: 'Confirmé (200 OK)',
  ),
];

String _formatFcfa(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    if (i > 0 && remaining % 3 == 0) buffer.write(' ');
    buffer.write(digits[i]);
  }
  return '$buffer FCFA';
}

String _payerForDossier(String dossier) {
  if (dossier.contains('Bikele')) return 'Coopérative Bikele';
  if (dossier.contains('Ntoum Agro')) return 'Coopérative Ntoum Agro';
  if (dossier.contains('Owendo')) return 'Ferme Owendo';
  return 'Client guichet';
}

class AgentCaisseScreen extends StatefulWidget {
  const AgentCaisseScreen({super.key});

  @override
  State<AgentCaisseScreen> createState() => _AgentCaisseScreenState();
}

class _AgentCaisseScreenState extends State<AgentCaisseScreen> {
  final _amountController = TextEditingController();
  String _dossier = _dossierOptions.first;
  String _mode = _modeOptions.first;
  bool _submitted = false;
  bool _coValidated = false;
  bool _showReceiptToast = false;
  String _receiptToast = '';
  _ReceiptData _receipt = _defaultReceipt;
  int _mmFilter = 0;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  List<_MobileMoneyTx> get _filteredTransactions {
    switch (_mmFilter) {
      case 1:
        return _mobileMoneyTransactions.where((t) => t.operatorName == 'Airtel Money').toList();
      case 2:
        return _mobileMoneyTransactions.where((t) => t.operatorName == 'Moov Money').toList();
      case 3:
        return _mobileMoneyTransactions.where((t) => t.pending).toList();
      default:
        return _mobileMoneyTransactions;
    }
  }

  void _submitEncaissement() {
    final raw = _amountController.text.replaceAll(' ', '').replaceAll('\u00A0', '');
    final amount = int.tryParse(raw);
    if (amount == null || amount <= 0) {
      showCgmaMessage(context, 'Saisissez un montant encaissé valide en FCFA.');
      return;
    }
    final dossierRef = _dossier.split(' · ').first;
    final payer = _payerForDossier(_dossier);
    final isCash = _mode == _modeOptions.first;
    setState(() {
      _submitted = true;
      _showReceiptToast = false;
      _receipt = _ReceiptData(
        number: 'REC-EST-2026-0420',
        dateTime: '17/12/2026 · 11:58 UTC+1',
        payer: payer,
        dossier: '$dossierRef · ${isCash ? 'Règlement guichet' : _mode.split(' (').first}',
        mode: isCash ? 'Espèces — Double validation requise' : '${_mode.split(' (').first} — Lien / USSD',
        amount: _formatFcfa(amount),
      );
    });
    showCgmaMessage(
      context,
      'Encaissement enregistré. Reçu REC-EST-2026-0420 généré et soumis à double validation.',
    );
  }

  void _showReceipt(_ReceiptData data) {
    setState(() {
      _receipt = data;
      _showReceiptToast = false;
    });
  }

  void _coValidate() {
    setState(() {
      _coValidated = true;
      _receipt = const _ReceiptData(
        number: 'REC-EST-2026-0416',
        dateTime: '17/12/2026 · 10:15 UTC+1',
        payer: 'Ferme Essassa',
        dossier: 'CAU-2026-114 · Caution Moissonneuse',
        mode: 'Espèces — Co-validé (P. Obiang)',
        amount: '200 000 FCFA',
      );
      _showReceiptToast = false;
    });
    showCgmaMessage(context, 'Encaissement #083 co-validé. Reçu REC-EST-2026-0416 généré.');
  }

  void _receiptAction(String message) {
    setState(() {
      _showReceiptToast = true;
      _receiptToast = message;
    });
    showCgmaMessage(context, message);
  }

  @override
  Widget build(BuildContext context) {
    return PortalScaffold(
      portalLabel: "Portail Agent d'antenne",
      navItems: _agentNavItems,
      activeLabel: 'Caisse & paiements',
      accountName: 'Patrick Obiang',
      accountRole: 'Agent · Estuaire',
      onAccountTap: () => Navigator.of(context).pushReplacementNamed(Routes.profileAgent),
      banner: PageBanner(
        title: 'Caisse et gestion des paiements',
        subtitle: 'Enregistrez les encaissements en espèces avec double validation, suivez les webhooks Airtel Money et Moov Money, gérez les cautions et éditez les reçus officiels.',
        leading: const BannerEyebrow(
          'Caisse ouverte · Session #EST-2026-1217',
          icon: Icons.lock_open_outlined,
          tone: CgmaBadgeTone.success,
        ),
        trailing: CgmaButton(
          label: 'Clôturer le journal',
          icon: Icons.verified_user_outlined,
          variant: CgmaButtonVariant.secondary,
          onPressed: () => showCgmaMessage(
            context,
            'Journal de caisse #EST-2026-1217 clôturé : 645 000 FCFA en espèces, écart constaté 0 FCFA.',
          ),
        ),
      ),
      footerLeft: "Centre Gabonais de Machines Agricoles (CGMA) · Portail Agent d'antenne",
      footerRight: 'Séparation des tâches §4.4 · Traçabilité caisse & webhooks · +241 01 76 42 10',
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
                const KpiCard(
                  label: 'Solde caisse espèces',
                  footnote: 'Fond initial 160 000 + 485 000 (jour)',
                  value: '645 000 FCFA',
                  compactValue: true,
                  icon: Icons.account_balance_wallet_outlined,
                  iconColor: CgmaColors.primary,
                ),
                const KpiCard(
                  label: 'Mobile Money (webhooks)',
                  footnote: 'Airtel 720 000 · Moov 460 000',
                  value: '1 180 000 FCFA',
                  compactValue: true,
                  icon: Icons.smartphone_outlined,
                  iconColor: CgmaColors.info,
                ),
                const KpiCard(
                  label: 'Cautions détenues',
                  footnote: '3 dépôts actifs en cours',
                  value: '450 000 FCFA',
                  compactValue: true,
                  icon: Icons.lock_outline,
                  iconColor: CgmaColors.secondary,
                ),
                KpiCard(
                  label: 'Double validation',
                  footnote: '14 reçus officiels édités',
                  value: _coValidated ? '0 en attente' : '1 en attente',
                  compactValue: true,
                  icon: Icons.verified_user_outlined,
                  iconColor: CgmaColors.success,
                ),
              ],
            ),
          ),
          ContentSection(
            vertical: 32,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final left = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildEncaissementCard(context),
                    const SizedBox(height: 24),
                    _PanelHeader(
                      title: 'Journal de caisse espèces',
                      trailing: CgmaBadge(
                        _coValidated ? '0 opération à co-valider' : '1 opération à co-valider',
                        tone: _coValidated ? CgmaBadgeTone.success : CgmaBadgeTone.warning,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildJournalTable(context),
                  ],
                );
                final right = _buildReceiptCard(context);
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
                  children: [left, const SizedBox(height: 24), right],
                );
              },
            ),
          ),
          _buildMobileMoneySection(),
          _buildCautionsSection(context),
        ],
      ),
    );
  }

  Widget _buildEncaissementCard(BuildContext context) {
    return CgmaCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: _PanelHeader(
              title: 'Enregistrer un encaissement guichet',
              subtitle: 'Rattachez le règlement au dossier client pour générer automatiquement le reçu officiel numéroté.',
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: CgmaColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(CgmaRadius.base),
                ),
                child: Text(
                  'Suivant : REC-EST-2026-0420',
                  style: AppText.monoMd.copyWith(fontSize: 12, color: CgmaColors.onSurfaceVariant),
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
                const FieldLabel('Dossier / Réservation client'),
                const SizedBox(height: 6),
                CgmaDropdown(
                  value: _dossier,
                  options: _dossierOptions,
                  onChanged: (v) => setState(() => _dossier = v),
                ),
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final mode = Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const FieldLabel("Mode d'encaissement"),
                        const SizedBox(height: 6),
                        CgmaDropdown(
                          value: _mode,
                          options: _modeOptions,
                          onChanged: (v) => setState(() => _mode = v),
                        ),
                      ],
                    );
                    final montant = Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const FieldLabel('Montant encaissé (FCFA)'),
                        const SizedBox(height: 6),
                        CgmaInput(
                          controller: _amountController,
                          hint: 'Ex. 105 000',
                          prefixIcon: Icons.payments_outlined,
                          keyboardType: TextInputType.number,
                        ),
                      ],
                    );
                    if (constraints.maxWidth < 420) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [mode, const SizedBox(height: 14), montant],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: mode),
                        const SizedBox(width: 12),
                        Expanded(child: montant),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final rule = Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.info_outline, size: 16, color: CgmaColors.onSurfaceVariant),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Règle §4.4 : double validation requise pour tout encaissement espèces ≥ 100 000 FCFA.',
                            style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w400),
                          ),
                        ),
                      ],
                    );
                    final button = CgmaButton(
                      label: 'Enregistrer et éditer le reçu',
                      icon: Icons.receipt_long_outlined,
                      onPressed: _submitEncaissement,
                    );
                    if (constraints.maxWidth < 520) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [rule, const SizedBox(height: 12), button],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: rule),
                        const SizedBox(width: 16),
                        button,
                      ],
                    );
                  },
                ),
                if (_submitted) ...[
                  const SizedBox(height: 14),
                  const _SuccessBox(
                    'Encaissement enregistré dans le journal de caisse. Reçu REC-EST-2026-0420 généré et soumis à double validation.',
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJournalTable(BuildContext context) {
    Widget receiptButton(String label, VoidCallback onTap) => CgmaButton(
          label: label,
          variant: CgmaButtonVariant.text,
          compact: true,
          onPressed: onTap,
        );

    return CgmaTable(
      headers: const ['Heure & Réf.', 'Payeur / Objet', 'Montant', 'Double validation', 'Action'],
      flex: const [2, 4, 2, 3, 3],
      minWidth: 640,
      rowBackgrounds: List<Color?>.filled(4, CgmaColors.surfaceContainerLow),
      rows: [
        [
          Text('11:42 · #084', style: AppText.monoMd),
          Text('Coopérative Ntoum Agro · Solde RES-0842', style: AppText.bodyMd),
          Text('105 000 FCFA', style: AppText.monoMd.copyWith(fontWeight: FontWeight.w600)),
          Text('Validé (M. Ndong)', style: AppText.labelSm),
          Align(
            alignment: Alignment.centerLeft,
            child: receiptButton(
              'Afficher reçu',
              () => _showReceipt(
                const _ReceiptData(
                  number: 'REC-EST-2026-0419',
                  dateTime: '17/12/2026 · 11:42 UTC+1',
                  payer: 'Coopérative Ntoum Agro',
                  dossier: 'RES-2026-0842 · Solde Tracteur 90 CV (6 ha)',
                  mode: 'Espèces — Double validé',
                  amount: '105 000 FCFA',
                ),
              ),
            ),
          ),
        ],
        [
          Text('10:15 · #083', style: AppText.monoMd),
          Text('Ferme Essassa · Caution Moissonneuse', style: AppText.bodyMd),
          Text('200 000 FCFA', style: AppText.monoMd.copyWith(fontWeight: FontWeight.w600)),
          Text(
            _coValidated ? 'Validé (P. Obiang)' : 'Attente co-valideur',
            style: AppText.labelSm.copyWith(
              color: _coValidated ? CgmaColors.onSurface : CgmaColors.onWarningContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: _coValidated
                ? receiptButton(
                    'Afficher reçu',
                    () => _showReceipt(
                      const _ReceiptData(
                        number: 'REC-EST-2026-0416',
                        dateTime: '17/12/2026 · 10:15 UTC+1',
                        payer: 'Ferme Essassa',
                        dossier: 'CAU-2026-114 · Caution Moissonneuse',
                        mode: 'Espèces — Co-validé (P. Obiang)',
                        amount: '200 000 FCFA',
                      ),
                    ),
                  )
                : receiptButton('Co-valider', _coValidate),
          ),
        ],
        [
          Text('09:08 · #082', style: AppText.monoMd),
          Text('M. Jean-Luc Mba · Acompte 50%', style: AppText.bodyMd),
          Text('95 000 FCFA', style: AppText.monoMd.copyWith(fontWeight: FontWeight.w600)),
          Text('Validé (Seuil < 100k)', style: AppText.labelSm),
          Align(
            alignment: Alignment.centerLeft,
            child: receiptButton(
              'Afficher reçu',
              () => _showReceipt(
                const _ReceiptData(
                  number: 'REC-EST-2026-0418',
                  dateTime: '17/12/2026 · 09:08 UTC+1',
                  payer: 'M. Jean-Luc Mba',
                  dossier: 'RES-2026-0842 · Acompte 50 %',
                  mode: 'Seuil < 100 000 FCFA — Validé',
                  amount: '95 000 FCFA',
                ),
              ),
            ),
          ),
        ],
        [
          Text('08:20 · #081', style: AppText.monoMd),
          Text('GIE Kango · Frais transport porte-char', style: AppText.bodyMd),
          Text('85 000 FCFA', style: AppText.monoMd.copyWith(fontWeight: FontWeight.w600)),
          Text('Validé (Seuil < 100k)', style: AppText.labelSm),
          Align(
            alignment: Alignment.centerLeft,
            child: receiptButton(
              'Afficher reçu',
              () => _showReceipt(
                const _ReceiptData(
                  number: 'REC-EST-2026-0417',
                  dateTime: '17/12/2026 · 08:20 UTC+1',
                  payer: 'GIE Kango',
                  dossier: 'RES-2026-0838 · Frais transport porte-char',
                  mode: 'Seuil < 100 000 FCFA — Validé',
                  amount: '85 000 FCFA',
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildReceiptCard(BuildContext context) {
    return CgmaCard(
      padding: const EdgeInsets.all(20),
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
                      'RÉPUBLIQUE GABONAISE · CGMA',
                      style: AppText.labelSm.copyWith(color: CgmaColors.primary, letterSpacing: 0.6),
                    ),
                    const SizedBox(height: 4),
                    Text('Reçu officiel de paiement', style: AppText.titleLg),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: CgmaColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(CgmaRadius.base),
                ),
                child: Text(_receipt.number, style: AppText.monoMd.copyWith(fontSize: 11.5)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const _ReceiptRow(label: 'Antenne émettrice', value: 'Estuaire (Libreville / Ntoum)'),
          _ReceiptRow(label: 'Date & heure', value: _receipt.dateTime, mono: true),
          _ReceiptRow(label: 'Payeur', value: _receipt.payer, emphasize: true),
          _ReceiptRow(label: 'Objet / Dossier', value: _receipt.dossier),
          _ReceiptRow(label: 'Mode & contrôle', value: _receipt.mode, last: true),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: CgmaColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(CgmaRadius.base),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text('Montant total acquitté', style: AppText.labelLg),
                Text(_receipt.amount, style: AppText.headlineMd.copyWith(color: CgmaColors.primary)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: CgmaColors.surface,
              borderRadius: BorderRadius.circular(CgmaRadius.base),
              border: Border.all(color: CgmaColors.outlineVariant),
            ),
            child: Row(
              children: [
                const Icon(Icons.qr_code_2, size: 26, color: CgmaColors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Empreinte d'authenticité CGMA", style: AppText.labelSm),
                      const SizedBox(height: 2),
                      Text(
                        'SHA-8F4A-2026-EST',
                        style: AppText.monoMd.copyWith(fontSize: 12, color: CgmaColors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const CgmaBadge('Signé', tone: CgmaBadgeTone.success),
              ],
            ),
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final printButton = CgmaButton(
                label: 'Éditer le reçu',
                icon: Icons.print_outlined,
                expand: true,
                onPressed: () => _receiptAction(
                  "Reçu officiel transmis vers l'imprimante guichet et archivé au dossier client.",
                ),
              );
              final smsButton = CgmaButton(
                label: 'Notifier par SMS',
                icon: Icons.sms_outlined,
                variant: CgmaButtonVariant.secondary,
                expand: true,
                onPressed: () => _receiptAction(
                  'Notification SMS envoyée au payeur pour le reçu ${_receipt.number}.',
                ),
              );
              if (constraints.maxWidth < 320) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [printButton, const SizedBox(height: 10), smsButton],
                );
              }
              return Row(
                children: [
                  Expanded(child: printButton),
                  const SizedBox(width: 10),
                  Expanded(child: smsButton),
                ],
              );
            },
          ),
          if (_showReceiptToast) ...[
            const SizedBox(height: 12),
            _SuccessBox(_receiptToast),
          ],
        ],
      ),
    );
  }

  Widget _buildMobileMoneySection() {
    final transactions = _filteredTransactions;
    return ContentSection(
      background: CgmaColors.surfaceContainerLow,
      topBorder: true,
      bottomBorder: true,
      vertical: 44,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PanelHeader(
            title: 'Transactions Mobile Money (webhooks en direct)',
            subtitle: 'Rapprochement automatique des callbacks Airtel Money et Moov Money sur les contrats et réservations de l\'antenne.',
            titleStyle: AppText.headlineMd,
            stackBelow: 640,
            trailing: FilterPills(
              labels: const ['Toutes (4)', 'Airtel Money', 'Moov Money', 'À rapprocher'],
              onChanged: (i) => setState(() => _mmFilter = i),
            ),
          ),
          const SizedBox(height: 16),
          CgmaTable(
            headers: const ['ID Webhook', 'Opérateur', 'Téléphone payeur', 'Dossier lié', 'Montant', 'Statut callback'],
            flex: const [2, 2, 2, 4, 2, 3],
            minWidth: 840,
            rowBackgrounds: List<Color?>.filled(transactions.length, CgmaColors.surfaceContainerLow),
            rows: [
              for (final tx in transactions)
                [
                  Text(tx.id, style: AppText.monoMd.copyWith(fontWeight: FontWeight.w600)),
                  Text(tx.operatorName, style: AppText.bodyMd),
                  Text(tx.phone, style: AppText.monoMd.copyWith(fontSize: 12)),
                  Text(tx.dossier, style: AppText.bodyMd),
                  Text(tx.amount, style: AppText.monoMd.copyWith(fontWeight: FontWeight.w600)),
                  statusBadge(tx.status),
                ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCautionsSection(BuildContext context) {
    return ContentSection(
      vertical: 44,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _PanelHeader(
            title: 'Gestion des cautions matériels',
            subtitle: 'Libérez les dépôts de garantie après validation de la checklist retour ou appliquez une retenue en cas de dommage constaté.',
            titleStyle: AppText.headlineMd,
            trailing: CgmaBadge('Total bloqué : 450 000 FCFA', tone: CgmaBadgeTone.secondary),
          ),
          const SizedBox(height: 20),
          ResponsiveGrid(
            columns: 3,
            tabletColumns: 2,
            spacing: 16,
            runSpacing: 16,
            children: [
              _CautionCard(
                code: 'CAU-2026-114',
                status: 'Mission en cours',
                statusTone: CgmaBadgeTone.neutral,
                title: 'Coopérative Ntoum Agro',
                description: 'Tracteur 90 CV (CGMA-EST-014) · Retour prévu le 19/12/2026',
                amount: '150 000 FCFA',
                actionLabel: 'Consulter dossier',
                actionVariant: CgmaButtonVariant.secondary,
                onAction: () => showCgmaMessage(
                  context,
                  'Dossier CAU-2026-114 ouvert : Tracteur 90 CV (CGMA-EST-014), retour prévu le 19/12/2026.',
                ),
              ),
              _CautionCard(
                code: 'CAU-2026-112',
                status: 'Checklist retour OK',
                statusTone: CgmaBadgeTone.success,
                title: 'Ferme Essassa',
                description: 'Moissonneuse-batteuse · Contrôle retour validé sans réserve',
                amount: '200 000 FCFA',
                actionLabel: 'Libérer caution',
                actionVariant: CgmaButtonVariant.primary,
                onAction: () => showCgmaMessage(
                  context,
                  'Caution CAU-2026-112 libérée : 200 000 FCFA remboursés à Ferme Essassa.',
                ),
              ),
              _CautionCard(
                code: 'CAU-2026-109',
                status: 'Retenue partielle',
                statusTone: CgmaBadgeTone.danger,
                title: 'M. Jean-Luc Mba',
                description: 'Charrue 4 socs · Réserve constatée (soc endommagé : 25 000 FCFA)',
                amount: '100 000 FCFA',
                actionLabel: 'Rembourser 75 000',
                actionVariant: CgmaButtonVariant.secondary,
                onAction: () => showCgmaMessage(
                  context,
                  'Remboursement partiel de 75 000 FCFA initié pour CAU-2026-109 (retenue 25 000 FCFA).',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({
    required this.label,
    required this.value,
    this.mono = false,
    this.emphasize = false,
    this.last = false,
  });

  final String label;
  final String value;
  final bool mono;
  final bool emphasize;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final TextStyle valueStyle;
    if (mono) {
      valueStyle = AppText.monoMd.copyWith(fontSize: 12);
    } else if (emphasize) {
      valueStyle = AppText.labelLg;
    } else {
      valueStyle = AppText.bodyMd;
    }
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        border: last ? null : const Border(bottom: BorderSide(color: CgmaColors.outlineVariant)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 6,
            child: Text(value, textAlign: TextAlign.right, style: valueStyle),
          ),
        ],
      ),
    );
  }
}

class _CautionCard extends StatelessWidget {
  const _CautionCard({
    required this.code,
    required this.status,
    required this.statusTone,
    required this.title,
    required this.description,
    required this.amount,
    required this.actionLabel,
    required this.actionVariant,
    required this.onAction,
  });

  final String code;
  final String status;
  final CgmaBadgeTone statusTone;
  final String title;
  final String description;
  final String amount;
  final String actionLabel;
  final CgmaButtonVariant actionVariant;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return CgmaCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Text(code, style: AppText.monoMd.copyWith(color: CgmaColors.primary)),
                    CgmaBadge(status, tone: statusTone),
                  ],
                ),
                const SizedBox(height: 10),
                Text(title, style: AppText.titleLg),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: CgmaColors.outlineVariant)),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 8,
              children: [
                Text(
                  amount,
                  style: AppText.titleLg.copyWith(fontFamily: CgmaFonts.mono, fontWeight: FontWeight.w600, fontSize: 17),
                ),
                CgmaButton(
                  label: actionLabel,
                  variant: actionVariant,
                  compact: true,
                  onPressed: onAction,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PanelHeader extends StatelessWidget {
  const _PanelHeader({required this.title, this.subtitle, this.trailing, this.titleStyle, this.stackBelow = 400});

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final TextStyle? titleStyle;
  final double stackBelow;

  @override
  Widget build(BuildContext context) {
    final textBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: titleStyle ?? AppText.titleLg),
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
        if (constraints.maxWidth < stackBelow) {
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
