import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Privacy Policy'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20),
        physics: const BouncingScrollPhysics(),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: AppTheme.softCardDecoration,
          child: const Text(
            'Privacy Policy për Shtatzania Ime\n\n'
            'Data e efektit: Maj 2026\n\n'
            'Shtatzania Ime (“ne”, “jonë”, ose “ne”) është e përkushtuar për mbrojtjen e privatësisë tuaj. Kjo Privacy Policy shpjegon si mbledhim, përdorim dhe mbrojmë të dhënat tuaja kur përdorni aplikacionin tonë.\n\n'
            '1. Informacioni që mbledhim\n\n'
            'Ne mund të mbledhim këto lloje të të dhënave:\n\n'
            'a) Informacion personal\n'
            '• Email gjatë regjistrimit\n'
            '• User ID (Firebase Authentication)\n\n'
            'b) Përmbajtje e krijuar nga përdoruesi\n'
            '• Mesazhe të dërguara në AI assistant\n'
            '• Postime dhe komente në forum\n'
            '• Informacione profili (p.sh. emri ose foto profili)\n\n'
            'c) Të dhëna për shtatzëninë\n'
            '• Informacione të dhëna nga përdoruesi (p.sh. java e shtatzënisë ose preferenca)\n\n'
            'd) Të dhëna të pajisjes dhe përdorimit\n'
            '• Lloji i pajisjes dhe sistemi operativ\n'
            '• Përdorimi i aplikacionit dhe ndërveprimet\n\n'
            '2. Si i përdorim të dhënat\n\n'
            'Ne i përdorim të dhënat për:\n'
            '• Funksionimin e aplikacionit\n'
            '• Funksionet e AI assistant (Gemini API)\n'
            '• Ruajtjen dhe sinkronizimin e të dhënave (Firebase)\n'
            '• Përmirësimin e aplikacionit\n'
            '• Shfaqjen e reklamave (AdMob)\n\n'
            '3. Disclaimer mjekësor\n\n'
            'Shtatzania Ime NUK ofron këshilla mjekësore, diagnoza apo trajtime.\n\n'
            'Të gjitha informacionet janë vetëm për qëllime informuese dhe nuk zëvendësojnë këshillën e mjekut. Gjithmonë konsultohuni me një mjek të kualifikuar për çështje shëndetësore.\n\n'
            '4. Shërbime të palëve të treta\n\n'
            'Ne përdorim:\n'
            '• Google Firebase\n'
            '• Google AdMob\n'
            '• Google Gemini API\n\n'
            'Këto shërbime mund të mbledhin të dhëna sipas politikave të tyre.\n\n'
            '5. Ndarja e të dhënave\n\n'
            'Ne nuk i shesim të dhënat tuaja.\n\n'
            'Ne ndajmë të dhëna vetëm me shërbimet e mëposhtme për funksionimin e app-it:\n'
            'Firebase, Google, AdMob, Gemini.\n\n'
            '6. Ruajtja e të dhënave\n\n'
            'Të dhënat ruhen për sa kohë që llogaria është aktive.\n\n'
            'Mund të kërkoni fshirjen e tyre në çdo kohë.\n\n'
            '7. Të drejtat e përdoruesit\n\n'
            'Ju keni të drejtë të:\n'
            '• shikoni të dhënat tuaja\n'
            '• korrigjoni të dhënat\n'
            '• kërkoni fshirjen e tyre\n\n'
            '8. Privatësia e fëmijëve\n\n'
            'Ky aplikacion nuk është për fëmijë nën 13 vjeç.\n\n'
            '9. Siguria\n\n'
            'Përdorim masa sigurie si:\n'
            '• Firebase Authentication\n'
            '• rregulla të sigurta të databazës\n'
            '• enkriptim të të dhënave\n\n'
            '10. Ndryshime\n\n'
            'Kjo politikë mund të përditësohet në çdo kohë.\n\n'
            '11. Kontakt\n\n'
            '📧 Email: vildanerustemi34@gmail.com\n'
            '📱 App: Shtatzania Ime',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.textSecondary,
              height: 1.6,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
