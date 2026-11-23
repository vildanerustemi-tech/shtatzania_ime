import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.profileFavorites),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.favorite_border,
              size: 80,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              (AppLocalizations.of(context)!.localeName == 'en'
                  ? 'No saved items yet'
                  : 'Nuk keni asnjë artikull të ruajtur'),
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                (AppLocalizations.of(context)!.localeName == 'en'
                    ? 'Your saved articles and tips will appear here.'
                    : 'Artikujt dhe këshillat që pëlqeni do të shfaqen këtu.'),
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 12,
                ),
              ),
              child: Text(
                AppLocalizations.of(context)!.localeName == 'en'
                    ? 'Explore'
                    : 'Eksploro',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
