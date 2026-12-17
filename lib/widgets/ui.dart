import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Convenience breakpoints aligned with Tailwind (`sm` 640, `lg` 1024).
bool isMobileWidth(BuildContext context) => MediaQuery.sizeOf(context).width < 640;
bool isDesktopWidth(BuildContext context) => MediaQuery.sizeOf(context).width >= 1024;

/// Lightweight feedback used by mock actions (forms, validate buttons...).
void showCgmaMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: CgmaColors.inversePrimary, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        duration: const Duration(seconds: 2),
      ),
    );
}

/// Centers content in the 1280px (max-w-7xl) container with page margins.
class PageWidth extends StatelessWidget {
  const PageWidth({
    super.key,
    required this.child,
    this.vertical = 0,
    this.maxWidth = CgmaSpace.maxContentWidth,
    this.horizontal,
  });

  final Widget child;
  final double vertical;
  final double? horizontal;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final h = horizontal ?? (isMobileWidth(context) ? CgmaSpace.pageMarginMobile : CgmaSpace.pageMargin);
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: h, vertical: vertical),
          child: child,
        ),
      ),
    );
  }
}

enum CgmaButtonVariant { primary, secondary, tonal, text, danger }

class CgmaButton extends StatelessWidget {
  const CgmaButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.trailingIcon,
    this.variant = CgmaButtonVariant.primary,
    this.compact = false,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final CgmaButtonVariant variant;
  final bool compact;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    Color? border;
    switch (variant) {
      case CgmaButtonVariant.primary:
        bg = CgmaColors.primary;
        fg = CgmaColors.onPrimary;
        border = null;
      case CgmaButtonVariant.secondary:
        bg = CgmaColors.surfaceContainerLowest;
        fg = CgmaColors.primary;
        border = CgmaColors.outlineVariant;
      case CgmaButtonVariant.tonal:
        bg = CgmaColors.surfaceContainer;
        fg = CgmaColors.onSurface;
        border = null;
      case CgmaButtonVariant.text:
        bg = Colors.transparent;
        fg = CgmaColors.primary;
        border = null;
      case CgmaButtonVariant.danger:
        bg = CgmaColors.errorContainer;
        fg = CgmaColors.onErrorContainer;
        border = null;
    }
    final enabled = onPressed != null;
    final style = (compact ? AppText.labelSm : AppText.labelLg).copyWith(color: fg);
    final iconSize = compact ? 16.0 : 18.0;
    final Widget content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: iconSize, color: fg),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            label,
            style: style,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ),
        if (trailingIcon != null) ...[
          const SizedBox(width: 6),
          Icon(trailingIcon, size: iconSize, color: fg),
        ],
      ],
    );
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Material(
        color: bg,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(CgmaRadius.base),
          side: border != null ? BorderSide(color: border) : BorderSide.none,
        ),
        child: InkWell(
          onTap: onPressed,
          hoverColor: fg.withValues(alpha: 0.06),
          child: Container(
            constraints: BoxConstraints(minHeight: compact ? 36 : 44),
            padding: variant == CgmaButtonVariant.text
                ? const EdgeInsets.symmetric(horizontal: 6, vertical: 6)
                : EdgeInsets.symmetric(horizontal: compact ? 16 : 20, vertical: 8),
            alignment: expand ? Alignment.center : null,
            child: content,
          ),
        ),
      ),
    );
  }
}

enum CgmaBadgeTone { success, warning, danger, neutral, primary, secondary, info, teal, plum, outline, dark }

class CgmaBadge extends StatelessWidget {
  const CgmaBadge(this.label, {super.key, this.tone = CgmaBadgeTone.neutral, this.icon});

  final String label;
  final CgmaBadgeTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    late final Color bg;
    late final Color fg;
    Color? border;
    switch (tone) {
      case CgmaBadgeTone.success:
        bg = CgmaColors.successContainer;
        fg = CgmaColors.onSuccessContainer;
      case CgmaBadgeTone.warning:
        bg = CgmaColors.warningContainer;
        fg = CgmaColors.onWarningContainer;
      case CgmaBadgeTone.danger:
        bg = CgmaColors.errorContainer;
        fg = CgmaColors.onErrorContainer;
      case CgmaBadgeTone.primary:
        bg = CgmaColors.primary;
        fg = CgmaColors.onPrimary;
      case CgmaBadgeTone.secondary:
        bg = CgmaColors.secondaryContainer;
        fg = CgmaColors.onSecondaryContainer;
      case CgmaBadgeTone.info:
        bg = CgmaColors.infoContainer;
        fg = CgmaColors.info;
      case CgmaBadgeTone.teal:
        bg = CgmaColors.tealContainer;
        fg = CgmaColors.teal;
      case CgmaBadgeTone.plum:
        bg = CgmaColors.plumContainer;
        fg = CgmaColors.plum;
      case CgmaBadgeTone.outline:
        bg = CgmaColors.surfaceContainerLowest;
        fg = CgmaColors.onSurfaceVariant;
        border = CgmaColors.outlineVariant;
      case CgmaBadgeTone.dark:
        bg = CgmaColors.inverseSurface;
        fg = CgmaColors.inverseOnSurface;
      case CgmaBadgeTone.neutral:
        bg = CgmaColors.surfaceContainer;
        fg = CgmaColors.onSurfaceVariant;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(CgmaRadius.full),
        border: border != null ? Border.all(color: border) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              style: AppText.labelSm.copyWith(color: fg),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Infers a badge tone from a French status label.
CgmaBadgeTone toneForStatus(String status) {
  final s = status.toLowerCase();
  if (s.contains('hors sla') || s.contains('rupture') || s.contains('litige') || s.contains('critique') || s.contains('conflit') || s.contains('bloqué') || s.contains('refus') || s.contains('interdit') || s.contains('révoqu') || s.contains('banni')) {
    return CgmaBadgeTone.danger;
  }
  if (s.contains('attente') || s.contains('suspend') || s.contains('à renouveler') || s.contains('à vérifier') || s.contains('sous alerte') || s.contains('latence') || s.contains('forte demande') || s.contains('revue') || s.contains('requis') || s.contains('planifié') || s.contains('en cours') || s.contains('acheminement') || s.contains('en transit') || s.contains('demand')) {
    return CgmaBadgeTone.warning;
  }
  if (s.contains('conforme') || s.contains('valide') || s.contains('validé') || s.contains('intègre') || s.contains('synchronis') || s.contains('disponible') || s.contains('livré') || s.contains('payé') || s.contains('confirmé') || s.contains('approuv') || s.contains('autorisé') || s.contains('actif') || s.contains('termin')) {
    return CgmaBadgeTone.success;
  }
  if (s.contains('masqué') || s.contains('restreint') || s.contains('lecture seule') || s.contains('inactif') || s.contains('non attribué')) {
    return CgmaBadgeTone.neutral;
  }
  return CgmaBadgeTone.neutral;
}

CgmaBadge statusBadge(String label, {CgmaBadgeTone? tone, IconData? icon}) =>
    CgmaBadge(label, tone: tone ?? toneForStatus(label), icon: icon);

class CgmaCard extends StatelessWidget {
  const CgmaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.color = CgmaColors.surfaceContainerLowest,
    this.borderColor = CgmaColors.outlineVariant,
    this.radius = CgmaRadius.md,
    this.onTap,
    this.width,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;
  final double radius;
  final VoidCallback? onTap;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: borderColor),
    );
    return Material(
      color: color,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox(
          width: width,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Dashed-look placeholder card for empty states or illustrations.
class OutlineBox extends StatelessWidget {
  const OutlineBox({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.color = CgmaColors.surfaceContainerLow, this.radius = CgmaRadius.base});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: CgmaColors.outlineVariant),
      ),
      child: child,
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.subtitle, this.trailing, this.titleStyle});

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final TextStyle? titleStyle;

  @override
  Widget build(BuildContext context) {
    final block = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: titleStyle ?? AppText.headlineMd),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
          ),
        ],
      ],
    );
    if (trailing == null) return block;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 620) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [block, const SizedBox(height: 12), trailing!],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: block),
            const SizedBox(width: 16),
            Flexible(child: Align(alignment: Alignment.centerRight, child: trailing!)),
          ],
        );
      },
    );
  }
}

/// Top-of-page banner used by every portal screen (eyebrow, title, subtitle).
class PageBanner extends StatelessWidget {
  const PageBanner({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.vertical = 32,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final double vertical;

  @override
  Widget build(BuildContext context) {
    final mobile = isMobileWidth(context);
    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (leading != null) ...[leading!, const SizedBox(height: 10)],
        Text(title, style: mobile ? AppText.headlineLgMobile : AppText.headlineLg),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Text(
              subtitle!,
              style: AppText.bodyLg.copyWith(color: CgmaColors.onSurfaceVariant),
            ),
          ),
        ],
      ],
    );
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: CgmaColors.surfaceContainerLow,
        border: Border(bottom: BorderSide(color: CgmaColors.outlineVariant)),
      ),
      child: PageWidth(
        vertical: mobile ? 24 : vertical,
        child: trailing == null
            ? titleBlock
            : LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 760) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [titleBlock, const SizedBox(height: 16), trailing!],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(child: titleBlock),
                      const SizedBox(width: 24),
                      Flexible(child: trailing!),
                    ],
                  );
                },
              ),
      ),
    );
  }
}

/// Small breadcrumb / eyebrow label used on top of a [PageBanner].
class BannerEyebrow extends StatelessWidget {
  const BannerEyebrow(this.text, {super.key, this.icon, this.tone = CgmaBadgeTone.neutral});

  final String text;
  final IconData? icon;
  final CgmaBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 16, color: CgmaColors.primary),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: CgmaBadge(text, tone: tone),
        ),
      ],
    );
  }
}

/// Pill filter tabs (role="tablist" in Stitch).
class FilterPills extends StatefulWidget {
  const FilterPills({
    super.key,
    required this.labels,
    this.initialIndex = 0,
    this.onChanged,
  });

  final List<String> labels;
  final int initialIndex;
  final ValueChanged<int>? onChanged;

  @override
  State<FilterPills> createState() => _FilterPillsState();
}

class _FilterPillsState extends State<FilterPills> {
  late int _index = widget.initialIndex;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 8,
      children: [
        for (var i = 0; i < widget.labels.length; i++)
          _pill(widget.labels[i], i == _index, () {
            setState(() => _index = i);
            widget.onChanged?.call(i);
          }),
      ],
    );
  }

  Widget _pill(String label, bool selected, VoidCallback onTap) {
    return Material(
      color: selected ? CgmaColors.primary : CgmaColors.surfaceContainer,
      borderRadius: BorderRadius.circular(CgmaRadius.full),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
          child: Text(
            label,
            style: AppText.labelSm.copyWith(
              color: selected ? CgmaColors.onPrimary : CgmaColors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

/// Horizontally scrollable, full-width data table.
class CgmaTable extends StatelessWidget {
  const CgmaTable({
    super.key,
    required this.headers,
    required this.rows,
    this.flex,
    this.minWidth = 720,
    this.rowBackgrounds,
    this.dense = false,
    this.headerBackground = CgmaColors.surfaceContainerLow,
  });

  final List<String> headers;
  final List<List<Widget>> rows;
  final List<int>? flex;
  final double minWidth;
  final List<Color?>? rowBackgrounds;
  final bool dense;
  final Color headerBackground;

  @override
  Widget build(BuildContext context) {
    final columnCount = headers.length;
    final flexes = flex ?? List<int>.filled(columnCount, 1);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth < minWidth ? minWidth : constraints.maxWidth;
        final table = SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                color: headerBackground,
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < columnCount; i++)
                        Expanded(
                          flex: flexes[i],
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16, vertical: dense ? 8 : 12),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                headers[i],
                                style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 1),
              for (var r = 0; r < rows.length; r++) ...[
                Container(
                  color: rowBackgrounds != null && r < rowBackgrounds!.length
                      ? rowBackgrounds![r]
                      : CgmaColors.surfaceContainerLowest,
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        for (var c = 0; c < columnCount; c++)
                          Expanded(
                            flex: c < flexes.length ? flexes[c] : 1,
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16, vertical: dense ? 10 : 14),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: c < rows[r].length ? rows[r][c] : const SizedBox.shrink(),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (r < rows.length - 1) const Divider(height: 1),
              ],
            ],
          ),
        );
        return ClipRRect(
          borderRadius: BorderRadius.circular(CgmaRadius.md),
          child: Container(
            decoration: BoxDecoration(
              color: CgmaColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(CgmaRadius.md),
              border: Border.all(color: CgmaColors.outlineVariant),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: table,
            ),
          ),
        );
      },
    );
  }
}

/// Stacked primary/secondary text used inside table cells.
Widget cellStack(String primary, {String? secondary, TextStyle? primaryStyle, Color? secondaryColor, bool mono = false, CrossAxisAlignment align = CrossAxisAlignment.start}) {
  return Column(
    crossAxisAlignment: align,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        primary,
        style: primaryStyle ?? (mono ? AppText.monoMd : AppText.labelLg).copyWith(color: CgmaColors.onSurface),
      ),
      if (secondary != null) ...[
        const SizedBox(height: 3),
        Text(
          secondary,
          style: AppText.labelSm.copyWith(color: secondaryColor ?? CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w400),
        ),
      ],
    ],
  );
}

class KpiCard extends StatelessWidget {
  const KpiCard({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.badge,
    this.badgeTone = CgmaBadgeTone.success,
    this.valueColor,
    this.footnote,
    this.iconColor,
    this.compactValue = false,
  });

  final String label;
  final String value;
  final IconData? icon;
  final String? badge;
  final CgmaBadgeTone badgeTone;
  final Color? valueColor;
  final String? footnote;
  final Color? iconColor;
  final bool compactValue;

  @override
  Widget build(BuildContext context) {
    return CgmaCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(label, style: AppText.titleMd)),
              if (icon != null) Icon(icon, size: 22, color: iconColor ?? CgmaColors.secondary),
            ],
          ),
          if (footnote != null) ...[
            const SizedBox(height: 2),
            Text(footnote!, style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w400)),
          ],
          const SizedBox(height: 12),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text(
                value,
                style: (compactValue ? AppText.headlineMd : AppText.headlineLg).copyWith(
                  color: valueColor ?? CgmaColors.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (badge != null) CgmaBadge(badge!, tone: badgeTone),
            ],
          ),
        ],
      ),
    );
  }
}

/// Label + field vertically stacked (label-lg, label-sm style).
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key, this.hint});

  final String text;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.labelLg,
          ),
        ),
        if (hint != null) ...[
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              hint!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w400),
            ),
          ),
        ],
      ],
    );
  }
}

class CgmaInput extends StatelessWidget {
  const CgmaInput({
    super.key,
    this.controller,
    this.hint,
    this.keyboardType,
    this.obscureText = false,
    this.enabled = true,
    this.maxLines = 1,
    this.prefixIcon,
    this.suffixIcon,
    this.initialValue,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.readOnly = false,
  });

  final TextEditingController? controller;
  final String? hint;
  final TextInputType? keyboardType;
  final bool obscureText;
  final bool enabled;
  final int maxLines;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final String? initialValue;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: maxLines > 1 ? null : 44,
      child: TextFormField(
        controller: controller,
        initialValue: initialValue,
        keyboardType: keyboardType,
        obscureText: obscureText,
        enabled: enabled,
        readOnly: readOnly,
        maxLines: maxLines,
        onChanged: onChanged,
        onFieldSubmitted: onSubmitted,
        textInputAction: textInputAction,
        style: AppText.bodyMd.copyWith(color: CgmaColors.onSurface),
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: prefixIcon != null
              ? Icon(prefixIcon, size: 18, color: CgmaColors.onSurfaceVariant)
              : null,
          suffixIcon: suffixIcon,
          prefixIconConstraints: const BoxConstraints(minWidth: 38, minHeight: 38),
        ),
      ),
    );
  }
}

/// Styled dropdown matching the Stitch select fields.
class CgmaDropdown extends StatefulWidget {
  const CgmaDropdown({
    super.key,
    required this.value,
    required this.options,
    this.onChanged,
    this.icon,
  });

  final String value;
  final List<String> options;
  final ValueChanged<String>? onChanged;
  final IconData? icon;

  @override
  State<CgmaDropdown> createState() => _CgmaDropdownState();
}

class _CgmaDropdownState extends State<CgmaDropdown> {
  late String _value = widget.value;

  @override
  void didUpdateWidget(covariant CgmaDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) _value = widget.value;
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.options.contains(_value) ? widget.options : [_value, ...widget.options];
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: CgmaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(CgmaRadius.base),
        border: Border.all(color: CgmaColors.outlineVariant),
      ),
      child: Row(
        children: [
          if (widget.icon != null) ...[
            Icon(widget.icon, size: 18, color: CgmaColors.onSurfaceVariant),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _value,
                isExpanded: true,
                isDense: true,
                icon: const Icon(Icons.expand_more, size: 20, color: CgmaColors.onSurfaceVariant),
                style: AppText.bodyMd.copyWith(color: CgmaColors.onSurface),
                dropdownColor: CgmaColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(CgmaRadius.md),
                items: [
                  for (final o in items)
                    DropdownMenuItem<String>(
                      value: o,
                      child: Text(o, overflow: TextOverflow.ellipsis, style: AppText.bodyMd),
                    ),
                ],
                onChanged: (v) {
                  if (v == null) return;
                  setState(() => _value = v);
                  widget.onChanged?.call(v);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tappable checkbox row.
class CgmaCheckRow extends StatelessWidget {
  const CgmaCheckRow({
    super.key,
    required this.value,
    this.onChanged,
    this.label,
    this.child,
    this.padding = const EdgeInsets.symmetric(vertical: 6),
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;
  final Widget? child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: padding,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: Checkbox(
                value: value,
                onChanged: onChanged == null ? null : (v) => onChanged!(v ?? false),
                activeColor: CgmaColors.primary,
                side: const BorderSide(color: CgmaColors.outline, width: 1.5),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              ),
            ),
            if (label != null || child != null) ...[
              const SizedBox(width: 10),
              Expanded(child: child ?? Text(label!, style: AppText.bodyMd)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Constrained selectable radio option used in forms (agent mode, etc.).
class CgmaRadioOption extends StatelessWidget {
  const CgmaRadioOption({super.key, required this.selected, required this.onTap, required this.title, this.subtitle, this.trailing});

  final bool selected;
  final VoidCallback onTap;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? CgmaColors.surfaceContainerLow : CgmaColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(CgmaRadius.base),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(CgmaRadius.base),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(CgmaRadius.base),
            border: Border.all(color: selected ? CgmaColors.primary : CgmaColors.outlineVariant, width: selected ? 1.6 : 1),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                size: 20,
                color: selected ? CgmaColors.primary : CgmaColors.outline,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppText.labelLg),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(subtitle!, style: AppText.labelSm.copyWith(color: CgmaColors.onSurfaceVariant, fontWeight: FontWeight.w400)),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 8), trailing!],
            ],
          ),
        ),
      ),
    );
  }
}

/// Progress bar (rounded, token colored).
class CgmaProgressBar extends StatelessWidget {
  const CgmaProgressBar({super.key, required this.value, this.color = CgmaColors.primary, this.height = 10, this.background = CgmaColors.surfaceContainer});

  final double value;
  final Color color;
  final double height;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(CgmaRadius.full),
      child: Container(
        height: height,
        color: background,
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: value.clamp(0, 1),
          child: Container(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(CgmaRadius.full))),
        ),
      ),
    );
  }
}

/// Icon + text meta pill (hero trust markers).
class MetaPill extends StatelessWidget {
  const MetaPill({super.key, required this.icon, required this.label, this.color = CgmaColors.onSurfaceVariant});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Text(label, style: AppText.labelSm.copyWith(color: color, fontWeight: FontWeight.w400)),
      ],
    );
  }
}

/// Callout / info box.
class CgmaCallout extends StatelessWidget {
  const CgmaCallout({super.key, required this.child, this.icon = Icons.info_outline, this.tone = CgmaBadgeTone.neutral, this.title});

  final Widget child;
  final IconData icon;
  final CgmaBadgeTone tone;
  final String? title;

  @override
  Widget build(BuildContext context) {
    late final Color bg;
    late final Color fg;
    switch (tone) {
      case CgmaBadgeTone.success:
        bg = CgmaColors.successContainer;
        fg = CgmaColors.onSuccessContainer;
      case CgmaBadgeTone.warning:
        bg = CgmaColors.warningContainer;
        fg = CgmaColors.onWarningContainer;
      case CgmaBadgeTone.danger:
        bg = CgmaColors.errorContainer;
        fg = CgmaColors.onErrorContainer;
      case CgmaBadgeTone.info:
        bg = CgmaColors.infoContainer;
        fg = CgmaColors.info;
      case CgmaBadgeTone.primary:
        bg = CgmaColors.primary;
        fg = CgmaColors.onPrimary;
      default:
        bg = CgmaColors.surfaceContainerLow;
        fg = CgmaColors.onSurface;
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(CgmaRadius.base)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 10),
          Expanded(
            child: DefaultTextStyle.merge(
              style: AppText.bodyMd.copyWith(color: fg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null) ...[
                    Text(title!, style: AppText.labelLg.copyWith(color: fg)),
                    const SizedBox(height: 2),
                  ],
                  child,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Rounded icon container (used for leading icons on list tiles).
class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key, this.background = CgmaColors.surfaceContainer, this.color = CgmaColors.primary, this.size = 40});

  final IconData icon;
  final Color background;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(CgmaRadius.base)),
      child: Icon(icon, size: size * 0.5, color: color),
    );
  }
}

/// Simple key/value row used in detail panels.
class DetailRow extends StatelessWidget {
  const DetailRow({super.key, required this.label, required this.value, this.valueStyle, this.padding = const EdgeInsets.symmetric(vertical: 8)});

  final String label;
  final String value;
  final TextStyle? valueStyle;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Text(label, style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant)),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: valueStyle ?? AppText.labelLg,
            ),
          ),
        ],
      ),
    );
  }
}

/// Inline "label : value" pair for dense headers.
class InlineStat extends StatelessWidget {
  const InlineStat({super.key, required this.label, required this.value, this.icon, this.valueColor});

  final String label;
  final String value;
  final IconData? icon;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 18, color: valueColor ?? CgmaColors.onSurface), const SizedBox(width: 8)],
        Text(label, style: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant)),
        const SizedBox(width: 6),
        Text(value, style: AppText.labelLg.copyWith(color: valueColor ?? CgmaColors.onSurface)),
      ],
    );
  }
}

/// Builds an image from bundled Stitch assets with graceful fallback.
class StitchImage extends StatelessWidget {
  const StitchImage(this.asset, {super.key, this.fit = BoxFit.cover, this.width, this.height, this.alignment = Alignment.center, this.borderRadius});

  final String asset;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Alignment alignment;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      'assets/images/$asset',
      fit: fit,
      width: width,
      height: height,
      alignment: alignment,
      errorBuilder: (context, error, stackTrace) => Container(
        color: CgmaColors.surfaceContainer,
        alignment: Alignment.center,
        child: const Icon(Icons.image_outlined, color: CgmaColors.outline, size: 32),
      ),
    );
    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: image);
    }
    return image;
  }
}

/// Responsive grid: lays out children in [columns] equal columns on wide
/// screens and collapses to fewer columns / single column on narrow ones.
class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    super.key,
    required this.children,
    this.columns = 4,
    this.tabletColumns = 2,
    this.mobileColumns = 1,
    this.spacing = 16,
    this.runSpacing = 16,
    this.minChildWidth,
  });

  final List<Widget> children;
  final int columns;
  final int tabletColumns;
  final int mobileColumns;
  final double spacing;
  final double runSpacing;
  final double? minChildWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        int cols;
        if (minChildWidth != null) {
          cols = (w / minChildWidth!).floor().clamp(1, columns);
        } else if (w >= 1024) {
          cols = columns;
        } else if (w >= 640) {
          cols = tabletColumns;
        } else {
          cols = mobileColumns;
        }
        final itemWidth = (w - spacing * (cols - 1)) / cols;
        return Wrap(
          spacing: spacing,
          runSpacing: runSpacing,
          children: [
            for (final child in children) SizedBox(width: itemWidth, child: child),
          ],
        );
      },
    );
  }
}
