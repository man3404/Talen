import 'package:flutter/material.dart';

import 'app.dart';
import 'core/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const Boot(child: TalentScoutApp()));
}

/// يفتح قاعدة البيانات ثم يشغّل التطبيق (الأساسي، أو تطبيق الإدارة من main_admin.dart)
class Boot extends StatefulWidget {
  const Boot({super.key, required this.child});

  final Widget child;

  @override
  State<Boot> createState() => _BootState();
}

class _BootState extends State<Boot> {
  late Future<AppState> _future = AppState.load();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppState>(
      future: _future,
      builder: (context, snap) {
        if (snap.hasData) {
          return AppScope(state: snap.data!, child: widget.child);
        }
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            backgroundColor: const Color(0xFF06231A),
            body: Center(
              child: snap.hasError
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.error_outline, color: Colors.white, size: 40),
                          const SizedBox(height: 12),
                          Text(
                            'تعذّر فتح قاعدة البيانات\n${snap.error}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: () => setState(() => _future = AppState.load()),
                            child: const Text('إعادة المحاولة'),
                          ),
                        ],
                      ),
                    )
                  : const CircularProgressIndicator(color: Color(0xFFD4AA2E)),
            ),
          ),
        );
      },
    );
  }
}
