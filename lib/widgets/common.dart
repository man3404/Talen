import 'package:flutter/material.dart';

import 'package:google_fonts/google_fonts.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/models.dart' show Lists;

/// يحدّ عرض المحتوى على التابلت والويب
class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter({super.key, required this.child, this.maxWidth = 720, this.padding = const EdgeInsets.symmetric(horizontal: 16)});

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// مبدّل اللغة: العربية / English / Français
class LangSwitcher extends StatelessWidget {
  const LangSwitcher({super.key, this.onDark = true, this.showIcon = true});

  final bool onDark;
  final bool showIcon;

  static const _langs = [('ar', 'العربية'), ('en', 'English'), ('fr', 'Français')];

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final bg = onDark ? AppColors.white10 : AppColors.white;
    final selectedBg = onDark ? AppColors.gold : AppColors.green;
    final selectedFg = onDark ? AppColors.green : AppColors.white;
    final fg = onDark ? AppColors.white : AppColors.text;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: onDark ? AppColors.white20 : AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showIcon)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Icon(Icons.translate_rounded, size: 18, color: onDark ? AppColors.white70 : AppColors.muted),
            ),
          for (final l in _langs)
            GestureDetector(
              onTap: () => app.setLanguage(l.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: app.lang == l.$1 ? selectedBg : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  l.$2,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: app.lang == l.$1 ? selectedFg : fg,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// مربع الشعار (حرف داخل مربع ذهبي)
class LogoBox extends StatelessWidget {
  const LogoBox({super.key, this.letter = 'M', this.size = 44, this.child});

  final String letter;
  final double size;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    // بدون محتوى خاص: يظهر شعار التطبيق
    if (child == null) {
      return Image.asset('assets/logo/icon.png', width: size, height: size, filterQuality: FilterQuality.medium);
    }
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: AppColors.gold, borderRadius: BorderRadius.circular(size * 0.28)),
      child: child,
    );
  }
}

/// ترويسة الصفحات الداكنة: زر رجوع + شعار + عنوان + مبدّل اللغة
class DarkHeader extends StatelessWidget {
  const DarkHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.letter = 'S',
    this.logo,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final String letter;
  final Widget? logo;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (canPop)
              IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: Icon(context.isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded, color: AppColors.white),
                tooltip: context.t('back'),
              ),
            logo ?? LogoBox(letter: letter, size: 42),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (subtitle != null)
                    Text(subtitle!, style: const TextStyle(color: AppColors.gold, fontSize: 12, fontWeight: FontWeight.w700)),
                  Text(title, style: const TextStyle(color: AppColors.white, fontSize: 15, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
        const SizedBox(height: 12),
        const Align(alignment: AlignmentDirectional.centerEnd, child: LangSwitcher()),
      ],
    );
  }
}

/// بطاقة بيضاء مستديرة
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color = AppColors.white,
    this.borderColor = AppColors.border,
    this.radius = 22,
    this.gradient,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;
  final double radius;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? color : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor),
        boxShadow: const [BoxShadow(color: Color(0x0F000000), blurRadius: 18, offset: Offset(0, 6))],
      ),
      child: child,
    );
  }
}

/// شارة صغيرة
class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.icon, this.bg = AppColors.goldSoft, this.fg = AppColors.goldText, this.fontSize = 12, this.border});

  final String text;
  final IconData? icon;
  final Color bg;
  final Color fg;
  final double fontSize;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: border == null ? null : Border.all(color: border!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: fontSize + 3, color: fg), const SizedBox(width: 5)],
          Flexible(
            child: Text(text, style: TextStyle(color: fg, fontSize: fontSize, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

enum BtnStyle { dark, gold, outline, outlineLight, light, danger }

/// زر موحّد بأنماط التصميم الأصلي
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.style = BtnStyle.dark,
    this.expand = true,
    this.height = 52,
    this.iconAfter = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final BtnStyle style;
  final bool expand;
  final double height;
  final bool iconAfter;

  @override
  Widget build(BuildContext context) {
    late Color bg;
    late Color fg;
    BorderSide side = BorderSide.none;
    switch (style) {
      case BtnStyle.dark:
        bg = AppColors.green;
        fg = AppColors.white;
      case BtnStyle.gold:
        bg = AppColors.gold;
        fg = AppColors.green;
      case BtnStyle.outline:
        bg = AppColors.white;
        fg = AppColors.green;
        side = const BorderSide(color: AppColors.green, width: 1.5);
      case BtnStyle.outlineLight:
        bg = Colors.transparent;
        fg = AppColors.white;
        side = const BorderSide(color: AppColors.white20, width: 1.5);
      case BtnStyle.light:
        bg = AppColors.creamCard;
        fg = AppColors.text;
        side = const BorderSide(color: AppColors.border);
      case BtnStyle.danger:
        bg = AppColors.danger;
        fg = AppColors.white;
    }
    final disabled = onPressed == null;
    final iconW = icon == null ? null : Icon(icon, size: 19);
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (iconW != null && !iconAfter) ...[iconW, const SizedBox(width: 8)],
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
        if (iconW != null && iconAfter) ...[const SizedBox(width: 8), iconW],
      ],
    );

    final button = ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: bg,
        foregroundColor: fg,
        disabledBackgroundColor: style == BtnStyle.dark ? const Color(0xFF9DAFA6) : AppColors.border,
        disabledForegroundColor: AppColors.white,
        minimumSize: Size(0, height),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        textStyle: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w800),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: disabled ? BorderSide.none : side),
      ),
      child: child,
    );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// دائرة الحرف الأول (صورة رمزية بدون صور حقيقية)
class InitialAvatar extends StatelessWidget {
  const InitialAvatar({
    super.key,
    required this.letter,
    this.size = 56,
    this.bg = AppColors.green,
    this.fg = AppColors.white,
    this.ring,
    this.square = false,
  });

  final String letter;
  final double size;
  final Color bg;
  final Color fg;
  final Color? ring;
  final bool square;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        shape: square ? BoxShape.rectangle : BoxShape.circle,
        borderRadius: square ? BorderRadius.circular(size * 0.22) : null,
        border: ring == null ? null : Border.all(color: ring!, width: size * 0.07),
      ),
      child: Text(letter, style: AppTheme.display(size * 0.42, color: fg, weight: FontWeight.w900)),
    );
  }
}

/// تنبيه "نسخة تجريبية"
class DemoNotice extends StatelessWidget {
  const DemoNotice(this.text, {super.key, this.onDark = false, this.icon = Icons.auto_awesome_outlined});

  final String text;
  final bool onDark;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: onDark ? AppColors.white10 : AppColors.goldSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: onDark ? AppColors.white20 : const Color(0xFFE8DDB0)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: onDark ? AppColors.goldLight : AppColors.goldText),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: onDark ? AppColors.white : AppColors.goldText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// عنوان حقل في النموذج
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key, this.required = false, this.trailing});

  final String text;
  final bool required;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 14),
      child: Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                text: text,
                children: [
                  if (required) const TextSpan(text: ' *', style: TextStyle(color: AppColors.danger)),
                ],
              ),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.text),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// شريط خطوات (1 من 3)
class StepBar extends StatelessWidget {
  const StepBar({super.key, required this.current, required this.labels, this.onTap});

  final int current;
  final List<String> labels;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              context.t('step_of', {'n': current + 1, 'total': labels.length}),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
            ),
            const Spacer(),
            Text(labels[current], style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.muted)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (var i = 0; i < labels.length; i++) ...[
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  height: 7,
                  decoration: BoxDecoration(
                    color: i <= current ? AppColors.gold : const Color(0xFFE6EEE9),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              if (i != labels.length - 1) const SizedBox(width: 6),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (var i = 0; i < labels.length; i++) ...[
              Expanded(
                child: GestureDetector(
                  onTap: onTap == null || i >= current ? null : () => onTap!(i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                    decoration: BoxDecoration(
                      color: i == current ? const Color(0xFFFFF3C4) : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      labels[i],
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: i == current ? AppColors.goldText : (i < current ? AppColors.success : AppColors.muted),
                      ),
                    ),
                  ),
                ),
              ),
              if (i != labels.length - 1) const SizedBox(width: 6),
            ],
          ],
        ),
      ],
    );
  }
}

/// عنوان قسم مع أيقونة
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.icon, this.kicker, this.subtitle, this.onDark = false, this.center = false});

  final String title;
  final IconData? icon;
  final String? kicker;
  final String? subtitle;
  final bool onDark;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final align = center ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    return Column(
      crossAxisAlignment: align,
      children: [
        if (kicker != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(kicker!, style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800, fontSize: 13)),
          ),
        Row(
          mainAxisSize: center ? MainAxisSize.min : MainAxisSize.max,
          children: [
            if (icon != null) ...[Icon(icon, color: onDark ? AppColors.goldLight : AppColors.green, size: 24), const SizedBox(width: 8)],
            Flexible(
              child: Text(
                title,
                textAlign: center ? TextAlign.center : TextAlign.start,
                style: AppTheme.display(22, color: onDark ? AppColors.white : AppColors.text),
              ),
            ),
          ],
        ),
        if (subtitle != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              subtitle!,
              textAlign: center ? TextAlign.center : TextAlign.start,
              style: TextStyle(color: onDark ? AppColors.white70 : AppColors.muted, fontSize: 14, height: 1.6),
            ),
          ),
      ],
    );
  }
}

/// بطاقة اختيار (بديل أزرار الراديو)
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({super.key, required this.title, this.subtitle, required this.selected, required this.onTap, this.icon});

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFF5EED8) : AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: selected ? AppColors.green : AppColors.border, width: selected ? 1.8 : 1.2),
          ),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: selected ? AppColors.green : AppColors.muted),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                    if (subtitle != null)
                      Text(subtitle!, style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
                  ],
                ),
              ),
              Icon(
                selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                color: selected ? AppColors.green : const Color(0xFFB9C0BC),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// مربع تأكيد بنمط البطاقة
class CheckTile extends StatelessWidget {
  const CheckTile({super.key, required this.value, required this.onChanged, required this.label});

  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: value ? AppColors.successSoft : const Color(0xFFF3F0E6),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: value ? const Color(0xFFB9E2CB) : Colors.transparent),
          ),
          child: Row(
            children: [
              Icon(
                value ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                color: value ? AppColors.success : AppColors.muted,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14))),
            ],
          ),
        ),
      ),
    );
  }
}

/// قائمة منسدلة بمفاتيح ترجمة
class KeyDropdown extends StatelessWidget {
  const KeyDropdown({super.key, required this.value, required this.keys, required this.onChanged, required this.hint});

  final String? value;
  final List<String> keys;
  final ValueChanged<String?> onChanged;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      hint: Text(hint),
      borderRadius: BorderRadius.circular(14),
      items: [for (final k in keys) DropdownMenuItem(value: k, child: Text(context.t(k)))],
      onChanged: onChanged,
    );
  }
}

/// حقل الجوال + زر إرسال رمز التحقق + حقل الرمز
class PhoneVerifyField extends StatefulWidget {
  const PhoneVerifyField({super.key, required this.controller, required this.hint, this.onChanged});

  final TextEditingController controller;
  final String hint;
  final VoidCallback? onChanged;

  @override
  State<PhoneVerifyField> createState() => _PhoneVerifyFieldState();
}

class _PhoneVerifyFieldState extends State<PhoneVerifyField> {
  bool _sent = false;
  bool _verified = false;
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canSend = widget.controller.text.replaceAll(RegExp(r'\D'), '').length >= 8;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: widget.controller,
                keyboardType: TextInputType.phone,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(hintText: widget.hint),
                onChanged: (_) {
                  setState(() {});
                  widget.onChanged?.call();
                },
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 50,
              child: OutlinedButton(
                onPressed: !canSend || _verified
                    ? null
                    : () {
                        setState(() => _sent = true);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.t('otp_sent'))));
                      },
                style: OutlinedButton.styleFrom(
                  backgroundColor: const Color(0xFFF3F0E6),
                  foregroundColor: AppColors.text,
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  textStyle: GoogleFonts.cairo(fontWeight: FontWeight.w800),
                ),
                child: Text(_verified ? context.t('verified') : context.t('send_code')),
              ),
            ),
          ],
        ),
        if (_sent && !_verified) ...[
          const SizedBox(height: 10),
          TextField(
            controller: _code,
            keyboardType: TextInputType.number,
            maxLength: 4,
            textAlign: TextAlign.center,
            decoration: InputDecoration(hintText: context.t('otp_hint'), counterText: ''),
            onChanged: (v) {
              if (v.length == 4) setState(() => _verified = true);
            },
          ),
        ],
        if (_verified)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                const Icon(Icons.verified_rounded, color: AppColors.success, size: 18),
                const SizedBox(width: 6),
                Text(context.t('phone_verified'), style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
      ],
    );
  }
}

/// شاشة نجاح بعد الإرسال
class SuccessPanel extends StatelessWidget {
  const SuccessPanel({super.key, required this.title, required this.body, required this.actions, this.icon = Icons.check_rounded});

  final String title;
  final String body;
  final List<Widget> actions;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(color: AppColors.successSoft, shape: BoxShape.circle),
            child: Icon(icon, color: AppColors.success, size: 38),
          ),
          const SizedBox(height: 16),
          Text(title, textAlign: TextAlign.center, style: AppTheme.display(22)),
          const SizedBox(height: 8),
          Text(body, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, height: 1.6)),
          const SizedBox(height: 20),
          for (final a in actions) Padding(padding: const EdgeInsets.only(bottom: 10), child: a),
        ],
      ),
    );
  }
}

/// اختيار صلة القرابة بالموهبة (أب، أم، جد، عم، خال…)
class RelationPicker extends StatelessWidget {
  const RelationPicker({super.key, required this.value, required this.onChanged, this.relations});

  final String? value;
  final ValueChanged<String> onChanged;
  final List<String>? relations;

  static IconData iconFor(String r) => switch (r) {
        'rel_father' => Icons.man_rounded,
        'rel_mother' => Icons.woman_rounded,
        'rel_guardian' => Icons.gavel_rounded,
        _ => Icons.more_horiz_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final list = relations ?? Lists.relations;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final r in list)
          ChoiceChip(
            avatar: Icon(iconFor(r), size: 18, color: value == r ? AppColors.white : AppColors.green),
            label: Text(context.t(r), style: const TextStyle(fontWeight: FontWeight.w800)),
            selected: value == r,
            showCheckmark: false,
            selectedColor: AppColors.green,
            labelStyle: TextStyle(color: value == r ? AppColors.white : AppColors.text),
            backgroundColor: AppColors.white,
            shape: StadiumBorder(side: BorderSide(color: value == r ? AppColors.green : AppColors.border)),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            onSelected: (_) => onChanged(r),
          ),
      ],
    );
  }
}

/// طول اللاعب بالسنتيمتر
class HeightSlider extends StatelessWidget {
  const HeightSlider({super.key, required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Slider(
        min: 120,
        max: 200,
        divisions: 80,
        activeColor: AppColors.green,
        label: '$value',
        value: value.clamp(120, 200).toDouble(),
        onChanged: (v) => onChanged(v.round()),
      );
}

bool isValidEmail(String v) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
