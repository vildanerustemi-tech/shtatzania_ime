import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 100.0,
            floating: false,
            pinned: true,
            backgroundColor: AppTheme.backgroundColor,
            surfaceTintColor: AppTheme.backgroundColor,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'Kalendari & Timeline',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                ),
              ),
              centerTitle: false,
              titlePadding: const EdgeInsets.only(left: 24, bottom: 16),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTrimesterHeader(context, 'Trimestri 1', 'Java 1 - 12', true),
                  _buildTimelineNode(context, 'Java 4', 'Zbulimi i shtatzanisë', true),
                  _buildTimelineNode(context, 'Java 8', 'Dëgjimi i parë i zemrës', true),
                  _buildTimelineNode(context, 'Java 12', 'Skanimi i parë i rëndësishëm', false),
                  
                  const SizedBox(height: 32),
                  _buildTrimesterHeader(context, 'Trimestri 2', 'Java 13 - 26', false),
                  _buildTimelineNode(context, 'Java 20', 'Skanimi i anomalisë / Gjinia', false),
                  _buildTimelineNode(context, 'Java 24', 'Lëvizjet e para', false),
                  
                  const SizedBox(height: 32),
                  _buildTrimesterHeader(context, 'Trimestri 3', 'Java 27 - 40', false),
                  _buildTimelineNode(context, 'Java 32', 'Përgatitja e çantës', false),
                  _buildTimelineNode(context, 'Java 40', 'Data e pritshme e lindjes', false, isLast: true),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrimesterHeader(BuildContext context, String title, String weeks, bool isCompleted) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      decoration: BoxDecoration(
        color: isCompleted ? AppTheme.primaryColor.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCompleted ? AppTheme.primaryColor.withOpacity(0.2) : Colors.white,
          width: 1,
        ),
        boxShadow: [AppTheme.softShadow],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: isCompleted ? AppTheme.primaryColor : AppTheme.textPrimary,
            ),
          ),
          Text(
            weeks,
            style: TextStyle(
              color: AppTheme.textSecondary.withOpacity(0.7),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineNode(BuildContext context, String week, String event, bool isDone, {bool isLast = false}) {
    return Padding(
      padding: const EdgeInsets.only(left: 32.0),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Column(
              children: [
                Container(
                  width: 2,
                  height: 24,
                  color: AppTheme.backgroundColor.withOpacity(0.8),
                ),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isDone ? AppTheme.primaryColor : Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDone ? AppTheme.primaryColor : AppTheme.textTertiary.withOpacity(0.3),
                      width: 2,
                    ),
                    boxShadow: isDone ? [
                      BoxShadow(
                        color: AppTheme.primaryColor.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      )
                    ] : [],
                  ),
                  child: Icon(
                    isDone ? Icons.check_rounded : Icons.circle,
                    size: 10,
                    color: isDone ? Colors.white : AppTheme.textTertiary.withOpacity(0.3),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: AppTheme.backgroundColor.withOpacity(0.8),
                    ),
                  )
                else
                  const SizedBox(height: 24),
              ],
            ),
            const SizedBox(width: 24),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      week,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: isDone ? AppTheme.primaryColor : AppTheme.textPrimary.withOpacity(0.7),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      event,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: isDone ? AppTheme.textPrimary : AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
