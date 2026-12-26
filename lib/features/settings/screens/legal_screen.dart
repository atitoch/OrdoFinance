import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/ordo_app_bar.dart';

/// Muestra un documento legal de `assets/legal/` (markdown mínimo: `# `, `## `
/// y viñetas `- `). Es la misma fuente que se publica en Play Store.
class LegalScreen extends StatelessWidget {
  const LegalScreen({required this.title, required this.asset, super.key});

  final String title;
  final String asset;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.gray50,
      appBar: OrdoAppBar(title: title),
      body: FutureBuilder<String>(
        future: rootBundle.loadString(asset),
        builder: (context, snap) {
          if (!snap.hasData) return const SizedBox.shrink();
          return SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                  children: [
                    for (final line in snap.data!.split('\n'))
                      if (line.trim().isNotEmpty && !line.startsWith('# '))
                        _line(line),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _line(String line) {
    if (line.startsWith('## ')) {
      return Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 6),
        child: Text(
          line.substring(3),
          style: GoogleFonts.instrumentSans(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.gray900,
          ),
        ),
      );
    }
    final bullet = line.startsWith('- ');
    return Padding(
      padding: EdgeInsets.only(bottom: 6, left: bullet ? 8 : 0),
      child: Text(
        bullet ? '•  ${line.substring(2)}' : line,
        style: GoogleFonts.instrumentSans(
          fontSize: 14,
          height: 1.5,
          color: bullet || !line.startsWith('Última')
              ? AppColors.gray700
              : AppColors.gray500,
        ),
      ),
    );
  }
}
