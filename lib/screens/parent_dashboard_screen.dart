import 'package:flutter/material.dart';

import '../app.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../widgets/account_widgets.dart';
import '../widgets/common.dart';
import '../widgets/photo_box.dart';
import '../widgets/safety_widgets.dart';
import 'add_talent_screen.dart';

/// لوحة ولي الأمر (Meta AI5)
class ParentDashboardScreen extends StatefulWidget {
  const ParentDashboardScreen({super.key});

  @override
  State<ParentDashboardScreen> createState() => _ParentDashboardScreenState();
}

class _ParentDashboardScreenState extends State<ParentDashboardScreen> {
  final Map<String, bool> _open = {'kids': true, 'requests': true, 'alerts': true, 'safety': true};

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final wide = MediaQuery.sizeOf(context).width >= 980;
    final name = app.parentName ?? context.t('demo_parent');

    final kids = _Section(
      icon: Icons.person_outline_rounded,
      iconBg: AppColors.green,
      title: context.t('my_children'),
      open: _open['kids']!,
      onToggle: () => setState(() => _open['kids'] = !_open['kids']!),
      children: [
        if (app.children.isEmpty)
          AppCard(child: Text(context.t('no_children'), textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted))),
        for (final c in app.children) _ChildCard(player: c),
        AppButton(
          label: context.t('at_title'),
          style: BtnStyle.outline,
          icon: Icons.person_add_alt_1_rounded,
          onPressed: () => openAddTalent(context),
        ),
      ],
    );

    final requests = _Section(
      icon: Icons.visibility_outlined,
      iconBg: AppColors.gold,
      iconFg: AppColors.green,
      title: context.t('scout_requests'),
      open: _open['requests']!,
      onToggle: () => setState(() => _open['requests'] = !_open['requests']!),
      children: [
        if (app.parentRequests.isEmpty)
          AppCard(child: Text(context.t('no_requests'), textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted))),
        for (final r in app.parentRequests) _RequestCard(request: r),
      ],
    );

    final alerts = _Section(
      icon: Icons.notifications_none_rounded,
      iconBg: AppColors.green,
      title: context.t('alerts'),
      open: _open['alerts']!,
      onToggle: () => setState(() => _open['alerts'] = !_open['alerts']!),
      children: [
        if (app.notices.isEmpty)
          AppCard(child: Text(context.t('no_alerts'), textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted))),
        for (final n in app.notices.take(3)) NoticeTile(notice: n),
        if (app.notices.isNotEmpty)
          AppButton(
            label: context.t('nt_all'),
            style: BtnStyle.outline,
            icon: Icons.notifications_none_rounded,
            onPressed: () => Navigator.of(context).pushNamed(Routes.notifications),
          ),
      ],
    );

    final safety = _Section(
      icon: Icons.shield_outlined,
      iconBg: Colors.transparent,
      iconFg: AppColors.gold,
      title: context.t('safety_control'),
      open: _open['safety']!,
      onToggle: () => setState(() => _open['safety'] = !_open['safety']!),
      children: [
        AppCard(
          color: AppColors.green,
          borderColor: AppColors.green,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.shield_outlined, color: AppColors.gold, size: 30),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(context.t('delete_anytime'),
                        style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              for (final (key, icon, tab) in const [
                ('fs_report', Icons.flag_outlined, 0),
                ('fs_block', Icons.block_rounded, 1),
                ('fs_withdraw', Icons.visibility_off_outlined, 2),
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppButton(
                    label: context.t(key),
                    style: BtnStyle.outlineLight,
                    icon: icon,
                    height: 46,
                    onPressed: () => Navigator.of(context).pushNamed(Routes.familySafety, arguments: tab),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AppButton(
                  label: context.t('ff_nav'),
                  style: BtnStyle.gold,
                  icon: Icons.menu_book_outlined,
                  height: 46,
                  onPressed: () => Navigator.of(context).pushNamed(Routes.fifa),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AppButton(
                  label: context.t('upol_parent_link'),
                  style: BtnStyle.gold,
                  icon: Icons.policy_outlined,
                  height: 46,
                  onPressed: () => Navigator.of(context).pushNamed(Routes.userPolicies, arguments: 0),
                ),
              ),
              for (final c in app.children)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppButton(
                    label: context.t('delete_profile_of', {'name': c.firstName}),
                    style: BtnStyle.outlineLight,
                    icon: Icons.delete_outline_rounded,
                    height: 46,
                    onPressed: () => _confirmDelete(c),
                  ),
                ),
            ],
          ),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveCenter(
            maxWidth: wide ? 1180 : 720,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (Navigator.of(context).canPop())
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: Icon(context.isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded),
                      ),
                    Text(context.t('parent_dashboard'), style: const TextStyle(fontWeight: FontWeight.w800)),
                    const Spacer(),
                    const Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: LangSwitcher(onDark: false))),
                    NoticeBell(onPressed: () => Navigator.of(context).pushNamed(Routes.notifications)),
                    const AccountButton(onDark: false),
                  ],
                ),
                const SizedBox(height: 12),
                // البطاقة الرئيسية
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.greenDark,
                    borderRadius: BorderRadius.circular(26),
                    boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 24, offset: Offset(0, 10))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.t('parent_account'), style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w700)),
                      Text(context.t('hello_name', {'name': name}), style: AppTheme.display(30, color: AppColors.white, weight: FontWeight.w900)),
                      const SizedBox(height: 10),
                      if (app.cloud == null) ...[
                        DemoNotice(context.t('dashboard_demo_note'), onDark: true),
                        const SizedBox(height: 14),
                      ],
                      Row(
                        children: [
                          _StatBox(value: '${app.children.length}', label: context.t('my_children')),
                          const SizedBox(width: 8),
                          _StatBox(
                            value: '${app.newRequestsCount}',
                            suffix: context.t('new_plural'),
                            label: context.t('scout_requests'),
                          ),
                          const SizedBox(width: 8),
                          _StatBox(value: '${app.approvedVideosCount}', label: context.t('approved_videos')),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: Column(children: [kids, alerts])),
                      const SizedBox(width: 18),
                      Expanded(child: Column(children: [requests, safety])),
                    ],
                  )
                else ...[
                  kids,
                  requests,
                  alerts,
                  safety,
                ],
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(Player c) async {
    final app = context.app;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.t('delete_confirm_t')),
        content: Text(context.t('delete_confirm_b', {'name': c.firstName})),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.t('cancel'))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.t('delete')),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      final msg = context.t('deleted_snack', {'name': c.firstName});
      app.deleteChild(c.id);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.value, required this.label, this.suffix});

  final String value;
  final String label;
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text.rich(TextSpan(children: [
                TextSpan(text: value, style: AppTheme.numbers(26)),
                if (suffix != null) TextSpan(text: ' $suffix', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              ])),
            ),
            const SizedBox(height: 4),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.muted, fontSize: 11.5, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.title,
    required this.open,
    required this.onToggle,
    required this.children,
    this.iconBg = AppColors.green,
    this.iconFg = AppColors.white,
  });

  final IconData icon;
  final String title;
  final bool open;
  final VoidCallback onToggle;
  final List<Widget> children;
  final Color iconBg;
  final Color iconFg;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  CircleAvatar(radius: 18, backgroundColor: iconBg, child: Icon(icon, color: iconFg, size: 20)),
                  const SizedBox(width: 10),
                  Expanded(child: Text(title, style: AppTheme.display(19))),
                  AnimatedRotation(
                    turns: open ? 0 : 0.5,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(Icons.keyboard_arrow_up_rounded),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 220),
            crossFadeState: open ? CrossFadeState.showFirst : CrossFadeState.showSecond,
            firstChild: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [for (final c in children) Padding(padding: const EdgeInsets.only(bottom: 12), child: c)],
              ),
            ),
            secondChild: const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

class _ChildCard extends StatelessWidget {
  const _ChildCard({required this.player});

  final Player player;

  @override
  Widget build(BuildContext context) {
    final p = player;
    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              PlayerAvatar(
                player: p,
                size: 78,
                fallback: InitialAvatar(letter: p.initial, size: 78, bg: AppColors.greenDark, ring: AppColors.goldSoft),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.firstName, style: AppTheme.display(21)),
                    Text('${context.years(p.age)} • ${context.t(p.positionKey)}', style: const TextStyle(color: AppColors.muted)),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 16, color: AppColors.muted),
                        const SizedBox(width: 4),
                        Expanded(child: Text(context.playerCity(p), style: const TextStyle(color: AppColors.muted))),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        Pill('${context.t('at_your_relation')}: ${relationLabel(context, p.relationKey)}',
                            icon: Icons.family_restroom_rounded, bg: AppColors.greenSoft, fg: AppColors.green, fontSize: 11.5),
                        _VerifyPill(player: p),
                        if (p.withdrawn)
                          Pill(context.t('fs_wd_off'),
                              icon: Icons.visibility_off_outlined, bg: AppColors.dangerSoft, fg: AppColors.danger, fontSize: 11.5),
                        if (!p.verified && needsGuardianProof(p.relationKey))
                          Pill(context.t('at_proof_pending'),
                              icon: Icons.hourglass_top_rounded, bg: AppColors.goldSoft, fg: AppColors.goldText, fontSize: 11.5),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          _VerifyAction(player: p),
          if (context.app.cloud != null) ...[
            const SizedBox(height: 10),
            SwitchListTile(
              value: p.publicListed,
              activeColor: AppColors.green,
              contentPadding: EdgeInsets.zero,
              onChanged: p.withdrawn ? null : (v) => context.app.setPublicListed(p, v),
              title: Text(context.t('pub_switch_t'), style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(
                [
                  context.t('pub_switch_b'),
                  if (p.publicListed && !p.verified) context.t('pub_switch_wait'),
                ].join('\n'),
                style: const TextStyle(color: AppColors.muted, fontSize: 12.5),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: context.t('view'),
                  icon: Icons.visibility_outlined,
                  height: 46,
                  onPressed: () => Navigator.of(context).pushNamed(Routes.profile, arguments: p.id),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  label: context.t('edit'),
                  style: BtnStyle.outline,
                  icon: Icons.edit_outlined,
                  height: 46,
                  onPressed: () => _edit(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: context.t('upload_video'),
                  style: BtnStyle.gold,
                  icon: Icons.video_call_outlined,
                  height: 46,
                  onPressed: () => Navigator.of(context).pushNamed(Routes.upload, arguments: p.id),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  label: context.t('ph_manage'),
                  style: BtnStyle.gold,
                  icon: Icons.photo_library_outlined,
                  height: 46,
                  onPressed: () => Navigator.of(context).pushNamed(Routes.photos, arguments: p.id),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _edit(BuildContext context) {
    final app = context.app;
    final name = TextEditingController(text: player.firstName);
    int age = player.age;
    String pos = player.positionKey;
    String rel = player.relationKey;
    int height = player.heightCm;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.viewInsetsOf(ctx).bottom + 20),
        child: StatefulBuilder(
          builder: (ctx, setSheet) => SingleChildScrollView(
            child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(context.t('edit_child'), style: AppTheme.display(20)),
              FieldLabel(context.t('at_relation_q')),
              RelationPicker(value: rel, onChanged: (r) => setSheet(() => rel = r)),
              if (player.verified && rel != player.relationKey)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: DemoNotice(context.t('gv_edit_relation'), icon: Icons.visibility_off_outlined),
                ),
              FieldLabel(context.t('player_first_name')),
              TextField(controller: name),
              FieldLabel(context.t('age')),
              Wrap(
                spacing: 8,
                children: [
                  for (final a in Lists.ages)
                    ChoiceChip(
                      label: Text('$a'),
                      selected: age == a,
                      showCheckmark: false,
                      selectedColor: AppColors.gold,
                      onSelected: (_) => setSheet(() => age = a),
                    ),
                ],
              ),
              FieldLabel(context.t('position')),
              KeyDropdown(value: pos, keys: Lists.positions, hint: context.t('choose'), onChanged: (v) => setSheet(() => pos = v ?? pos)),
              FieldLabel('${context.t('sx_height_label')}: $height'),
              HeightSlider(value: height, onChanged: (v) => setSheet(() => height = v)),
              const SizedBox(height: 18),
              AppButton(
                label: context.t('save'),
                onPressed: () {
                  app.updateChild(player.id, firstName: name.text, age: age, positionKey: pos, relationKey: rel, heightCm: height);
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
          ),
        ),
      ),
    );
  }
}

/// حالة تحقق ولي الأمر لهذا الطفل
class _VerifyPill extends StatelessWidget {
  const _VerifyPill({required this.player});

  final Player player;

  @override
  Widget build(BuildContext context) {
    if (player.verified) {
      return Pill(context.t('gv_st_ok'),
          icon: Icons.verified_rounded, bg: AppColors.successSoft, fg: AppColors.success, fontSize: 11.5);
    }
    return switch (context.app.verificationFor(player.id)?.status) {
      AppStatus.pending => Pill(context.t('gv_st_pending'),
          icon: Icons.schedule_rounded, bg: AppColors.goldSoft, fg: AppColors.goldText, fontSize: 11.5),
      AppStatus.rejected => Pill(context.t('gv_st_rejected'),
          icon: Icons.cancel_outlined, bg: AppColors.dangerSoft, fg: AppColors.danger, fontSize: 11.5),
      _ => Pill(context.t('gv_st_none'),
          icon: Icons.visibility_off_outlined, bg: AppColors.dangerSoft, fg: AppColors.danger, fontSize: 11.5),
    };
  }
}

/// سبب الرفض (إن وجد) وزر إرسال طلب التحقق
class _VerifyAction extends StatelessWidget {
  const _VerifyAction({required this.player});

  final Player player;

  @override
  Widget build(BuildContext context) {
    final request = context.app.verificationFor(player.id);
    if (player.verified || request?.status == AppStatus.pending) return const SizedBox.shrink();
    final rejected = request != null && request.status == AppStatus.rejected;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (rejected)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                '${context.t('av_reason_q')}: ${context.t(request.reasonKey)}${request.note.isEmpty ? '' : '\n${request.note}'}',
                style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w700, height: 1.5),
              ),
            ),
          AppButton(
            label: context.t(rejected ? 'gv_cta_again' : 'gv_cta'),
            icon: Icons.verified_user_outlined,
            height: 46,
            onPressed: () => Navigator.of(context).pushNamed(Routes.verifyGuardian, arguments: player.id),
          ),
        ],
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.request});

  final ScoutRequest request;

  /// القبول يشارك رقم ولي الأمر وبريده، لذلك نطلب تأكيداً واضحاً
  Future<void> _accept(BuildContext context) async {
    final app = context.app;
    if (app.cloud != null) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(ctx.t('share_t')),
          content: Text(ctx.t('share_b', {'name': request.name})),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(ctx.t('cancel'))),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(ctx.t('accept'))),
          ],
        ),
      );
      if (ok != true) return;
    }
    app.setRequestStatus(request.id, RequestStatus.accepted);
  }

  @override
  Widget build(BuildContext context) {
    final r = request;
    final app = context.app;
    return AppCard(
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
                    Text(r.name, style: AppTheme.display(18)),
                    Text(
                        [context.t(r.typeKey), if (r.orgName.isNotEmpty) r.orgName, context.t(r.countryKey)].join(' • '),
                        style: const TextStyle(color: AppColors.muted)),
                  ],
                ),
              ),
              if (r.status == RequestStatus.fresh) Pill(context.t('new_single'), bg: AppColors.goldSoft, fg: AppColors.goldText, fontSize: 11),
              if (r.status == RequestStatus.rejected)
                Pill(context.t(app.isBlocked(r.scoutId) ? 'fs_blocked' : 'rejected'), bg: AppColors.dangerSoft, fg: AppColors.danger, fontSize: 11),
            ],
          ),
          if (r.status != RequestStatus.accepted)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today_outlined, size: 14, color: AppColors.muted),
                  const SizedBox(width: 6),
                  Text('${context.t('request_date')}: ${r.date}', style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
                ],
              ),
            ),
          const SizedBox(height: 10),
          if (r.status == RequestStatus.accepted)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.successSoft, borderRadius: BorderRadius.circular(14)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.check_rounded, color: AppColors.success),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(context.t('accepted_shared'),
                            style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                  Text(context.t(app.cloud == null ? 'contact_placeholder' : 'share_on'),
                      style: const TextStyle(color: AppColors.success, fontSize: 12.5)),
                  if (app.cloud != null)
                    TextButton.icon(
                      onPressed: () => app.setRequestStatus(r.id, RequestStatus.rejected),
                      icon: const Icon(Icons.visibility_off_outlined),
                      label: Text(context.t('share_stop')),
                    ),
                ],
              ),
            )
          else if (r.status == RequestStatus.fresh) ...[
            Text(context.t(app.cloud == null ? 'contact_hidden' : 'share_hidden'), style: const TextStyle(color: AppColors.muted, fontSize: 12)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: context.t('accept'),
                    icon: Icons.check_rounded,
                    height: 44,
                    onPressed: () => _accept(context),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppButton(
                    label: context.t('reject'),
                    style: BtnStyle.light,
                    icon: Icons.close_rounded,
                    height: 44,
                    onPressed: () => app.setRequestStatus(r.id, RequestStatus.rejected),
                  ),
                ),
              ],
            ),
          ] else if (!app.isBlocked(r.scoutId) && !(app.playerById(r.playerId ?? '')?.withdrawn ?? false))
            TextButton.icon(
              onPressed: () => app.setRequestStatus(r.id, RequestStatus.fresh),
              icon: const Icon(Icons.undo_rounded),
              label: Text(context.t('undo')),
            ),
          if (app.safetyReady && !app.isBlocked(r.scoutId))
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).pushNamed(Routes.familySafety, arguments: r.scoutId),
                icon: const Icon(Icons.flag_outlined, size: 18),
                style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                label: Text(context.t('fs_report')),
              ),
            ),
        ],
      ),
    );
  }
}
