import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../widgets/safety_widgets.dart';

/// صندوق إشعارات ولي الأمر (الكشّاف يراه داخل لوحته)
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(title: Text(context.t('nt_title'))),
      body: const SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveCenter(
            maxWidth: 760,
            padding: EdgeInsets.fromLTRB(16, 16, 16, 30),
            child: NoticeCenter(),
          ),
        ),
      ),
    );
  }
}
