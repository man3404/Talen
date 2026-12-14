import 'package:flutter/material.dart';

import 'app.dart';
import 'core/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const _Boot());
}

/// يفتح قاعدة البيانات SQLite ثم يشغّل التطبيق
class _Boot extends StatefulWidget {
  const _Boot();

  @override
  State<_Boot> createState() => _BootState();
}

class _BootState extends State<_Boot> {
  late Future<AppState> _future = AppState.load();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppState>(
      future: _future,
      builder: (context, snap) {
        if (snap.hasData) {
          return AppScope(state: snap.data!, child: const TalentScoutApp());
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
