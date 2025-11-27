import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../config/theme.dart';
import '../../models/activity_model.dart';
import '../../providers/activity_provider.dart';
import '../../utils/date_utils.dart' as app_date_utils;
import '../../constants/app_constants.dart';
import 'edit_activity_page.dart';

class ActivityDetailPage extends ConsumerWidget {
  final ActivityModel activity;

  const ActivityDetailPage({super.key, required this.activity});

  Future<void> _deleteActivity(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Activity'),
        content: const Text('Are you sure you want to delete this activity?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.errorColor),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ref.read(activityProvider.notifier).deleteActivity(activity.id);
        if (context.mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Activity deleted successfully'),
              backgroundColor: AppTheme.successColor,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString()),
              backgroundColor: AppTheme.errorColor,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Activity Details',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditActivityPage(activity: activity),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _deleteActivity(context, ref),
          ),
        ],
      ),
      body: ListView(
        children: [
          // Image Carousel
          if (activity.images.isNotEmpty)
            SizedBox(
              height: 300,
              child: PageView.builder(
                itemCount: activity.images.length,
                itemBuilder: (context, index) {
                  return CachedNetworkImage(
                    imageUrl: activity.images[index].imageUrl,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    placeholder: (context, url) => Container(
                      color: AppTheme.backgroundColor,
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: AppTheme.backgroundColor,
                      child: const Icon(Icons.error),
                    ),
                  );
                },
              ),
            )
          else
            Container(
              height: 200,
              color: AppTheme.backgroundColor,
              child: const Center(
                child: Icon(Icons.image_outlined, size: 80, color: AppTheme.textTertiary),
              ),
            ),

          Padding(
            padding: const EdgeInsets.all(AppTheme.spacingMd),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  activity.title,
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppTheme.spacingSm),

                // Category
                if (activity.category != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Color(int.parse(activity.category!.color)).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                      border: Border.all(
                        color: Color(int.parse(activity.category!.color)),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.category,
                          size: 16,
                          color: Color(int.parse(activity.category!.color)),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          activity.category!.name,
                          style: GoogleFonts.inter(
                            color: Color(int.parse(activity.category!.color)),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: AppTheme.spacingMd),

                // Tags
                if (activity.tags.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: activity.tags.map((tag) {
                      return Chip(
                        label: Text(tag.name),
                        backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                        labelStyle: GoogleFonts.inter(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.w500,
                        ),
                      );
                    }).toList(),
                  ),
                const SizedBox(height: AppTheme.spacingMd),

                // Description
                if (activity.description != null && activity.description!.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Description',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacingSm),
                      Text(
                        activity.description!,
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          color: AppTheme.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacingMd),
                    ],
                  ),

                // Details Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.spacingMd),
                    child: Column(
                      children: [
                        // Location
                        if (activity.location.name != null)
                          _DetailRow(
                            icon: Icons.location_on,
                            label: 'Location',
                            value: activity.location.name!,
                          ),

                        // Duration
                        if (activity.metrics.duration != null)
                          _DetailRow(
                            icon: Icons.timer,
                            label: 'Duration',
                            value: app_date_utils.DateUtils.formatDuration(
                              activity.metrics.duration!,
                            ),
                          ),

                        // Mood
                        if (activity.metrics.mood != null)
                          _DetailRow(
                            icon: Icons.mood,
                            label: 'Mood',
                            value:
                                '${AppConstants.moodEmojis[activity.metrics.mood!]} ${AppConstants.moodLabels[activity.metrics.mood!]}',
                          ),

                        // Created At
                        _DetailRow(
                          icon: Icons.calendar_today,
                          label: 'Created',
                          value: app_date_utils.DateUtils.formatDateTime(activity.createdAt),
                        ),

                        // Updated At
                        if (activity.updatedAt != activity.createdAt)
                          _DetailRow(
                            icon: Icons.update,
                            label: 'Updated',
                            value: app_date_utils.DateUtils.formatDateTime(activity.updatedAt),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingSm),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.primaryColor),
          const SizedBox(width: AppTheme.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppTheme.textTertiary,
                  ),
                ),
                Text(
                  value,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
