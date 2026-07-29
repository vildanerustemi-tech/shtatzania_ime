import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../../domain/entities/pregnancy_scan.dart';
import '../controllers/ai_scan_controller.dart';
import 'scan_result_screen.dart';

class ScanHistoryScreen extends StatefulWidget {
  const ScanHistoryScreen({super.key});

  @override
  State<ScanHistoryScreen> createState() => _ScanHistoryScreenState();
}

class _ScanHistoryScreenState extends State<ScanHistoryScreen> {
  // Premium Design System
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF2D3142);
  static const kTextGrey = Color(0xFF6B7280);
  static const kCardRadius = 24.0;

  @override
  void initState() {
    super.initState();
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      context.read<AIScanController>().loadHistory(userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
      ),
      child: Scaffold(
        backgroundColor: kBackground,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: kTextDark, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Historiku i Skanimeve',
            style: TextStyle(
              color: kTextDark,
              fontWeight: FontWeight.w900,
              fontSize: 24,
              letterSpacing: -1.0,
            ),
          ),
          centerTitle: false,
        ),
        body: Consumer<AIScanController>(
          builder: (context, controller, child) {
            if (controller.history.isEmpty) {
              return _buildEmptyState();
            }

            return ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              itemCount: controller.history.length,
              itemBuilder: (context, index) {
                final scan = controller.history[index];
                return _buildHistoryItem(scan);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(color: kWhite, shape: BoxShape.circle),
              child: const Icon(Icons.history_rounded, size: 64, color: Color(0xFFF8DCE8)),
            ),
            const SizedBox(height: 32),
            const Text(
              'Nuk ka asnjë skanim',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
            ),
            const SizedBox(height: 12),
            const Text(
              'Skanimet tuaja të analizave mjekësore do të shfaqen këtu për t\'i pasur gjithmonë në dispozicion.',
              textAlign: TextAlign.center,
              style: TextStyle(color: kTextGrey, fontSize: 15, height: 1.5, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryItem(PregnancyScan scan) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 6)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ScanResultScreen(scan: scan),
              ),
            );
          },
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: kPrimary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    scan.fileType == 'pdf' ? Icons.picture_as_pdf_rounded : Icons.image_rounded,
                    color: kPrimary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Java ${scan.pregnancyWeek}',
                            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: kTextDark),
                          ),
                          Text(
                            DateFormat('dd MMM, HH:mm', 'sq').format(scan.createdAt),
                            style: TextStyle(color: kTextGrey, fontSize: 11, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        scan.analysis.summary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13, height: 1.4, color: kTextDark.withOpacity(0.7), fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_right_rounded, color: Colors.grey, size: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
