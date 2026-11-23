import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/services/premium_feature_catalog.dart';
import 'package:shtatzania_ime_new/services/premium_service.dart';

class PremiumScreen extends StatefulWidget {
  const PremiumScreen({super.key});

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> {
  final PremiumService _premium = PremiumService();

  bool _loading = true;
  bool _busy = false;
  bool _isPremium = false;
  String? _price;
  String? _error;

  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    _load();
  }

  Future<void> _load() async {
    if (Localizations.maybeLocaleOf(context)?.languageCode == 'sq') {
      if (mounted) setState(() => _loading = false);
      return;
    }

    try {
      final status = await _premium.getPremiumStatus();

      String? price;
      if (!status) {
        final package = await _premium.getMonthlyPackage();
        price = package.storeProduct.priceString;
      }

      if (!mounted) return;

      setState(() {
        _isPremium = status;
        _price = price;
        _loading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = error.toString();
      });
    }
  }

  Future<void> _purchase() async {
    if (_busy) return;

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      await _premium.purchasePremium();

      final active = await _premium.getPremiumStatus();

      if (!mounted) return;

      setState(() {
        _isPremium = active;
      });

      if (active) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Premium activated successfully!')),
        );
      }
    } on PlatformException catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error.message ?? 'Purchase could not be completed.';
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error.toString();
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore() async {
    if (_busy) return;

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final restored = await _premium.restorePurchases();

      if (!mounted) return;

      setState(() {
        _isPremium = restored;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            restored
                ? 'Premium purchases restored!'
                : 'No active Premium subscription found.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error.toString();
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final english = Localizations.localeOf(context).languageCode == 'en';
    final features = PremiumFeatureCatalog.englishNames.values.toList();

    return Theme(
      data: BabyTheme.theme,
      child: Scaffold(
        backgroundColor: BabyTheme.background,
        appBar: AppBar(
          title: const Text('Premium'),
          leading: IconButton(
            tooltip: english ? 'Close' : 'Mbyll',
            icon: const Icon(Icons.close_rounded),
            onPressed: () => Navigator.maybePop(context),
          ),
        ),
        body: SafeArea(
          child: !english
              ? const Center(
                  child: Text(
                    'Së shpejti',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: BabyTheme.textPrimary,
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
                  children: [
                    const Icon(
                      Icons.workspace_premium_rounded,
                      size: 62,
                      color: BabyTheme.primary,
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'More support, one subscription',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w900,
                        color: BabyTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Unlock all 9 Premium AI features',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: BabyTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF1F6),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        children: [
                          const Text('Monthly subscription'),
                          const SizedBox(height: 8),
                          Text(
                            _price ?? 'Price unavailable',
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                              color: BabyTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Billed monthly. Cancel anytime through your app store.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Included AI tools',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...features.map(
                      (name) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.check_circle_rounded,
                              color: BabyTheme.primary,
                              size: 21,
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Text(name)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'AI Assistant and forum translation remain free in both languages.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    if (_loading || _busy)
                      const Center(child: CircularProgressIndicator()),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                    if (!_loading && !_isPremium)
                      FilledButton.icon(
                        onPressed: _busy || _price == null ? null : _purchase,
                        icon: const Icon(Icons.workspace_premium_rounded),
                        label: const Text('Subscribe'),
                      ),
                    if (!_loading && _isPremium)
                      FilledButton.icon(
                        onPressed: null,
                        icon: Icon(Icons.check_circle_rounded),
                        label: Text('Already Premium'),
                      ),
                    const SizedBox(height: 10),
                    if (!_loading)
                      TextButton(
                        onPressed: _busy ? null : _restore,
                        child: const Text('Restore Purchases'),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}
