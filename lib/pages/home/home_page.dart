import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/activity_provider.dart';
import '../../components/app_drawer.dart';
import '../../components/loading_components.dart';
import '../../components/theme_toggle.dart';
import '../add_activity/add_activity_page.dart';
import '../activity_detail/activity_detail_page.dart';
import '../../utils/date_utils.dart' as app_date_utils;

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  void initState() {
    super.initState();
    // Load activities on init
    Future.microtask(() => ref.read(activityProvider.notifier).loadActivities());
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final activityState = ref.watch(activityProvider);

    return Scaffold(
      appBar: AppBar(
        title: FadeInDown(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'My Activities',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  fontSize: 20,
                ),
              ),
              if (authState.user != null)
                Text(
                  'Welcome, ${authState.user!.username}',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.normal,
                  ),
                ),
            ],
          ),
        ),
        automaticallyImplyLeading: false,
        actions: [
          FadeInRight(
            child: Builder(
              builder: (context) => IconButton(
                icon: CircleAvatar(
                  backgroundColor: AppTheme.primaryColor,
                  radius: 16,
                  child: Text(
                    authState.user?.username[0].toUpperCase() ?? 'U',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                onPressed: () => Scaffold.of(context).openEndDrawer(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          FadeInRight(
            child: const ThemeToggle(),
          ),
        ],
      ),
      endDrawer: const AppDrawer(),
      body: CustomRefreshIndicator(
        onRefresh: () async {
          await ref.read(activityProvider.notifier).loadActivities();
        },
        child: activityState.isLoading
            ? SkeletonList(
                itemCount: 6,
                skeletonBuilder: (context, index) => const ActivityCardSkeleton(),
              )
            : activityState.activities.isEmpty
                ? _buildEmptyState(context)
                : _buildActivityList(activityState.activities),
      ),
      floatingActionButton: FadeInUp(
        delay: const Duration(milliseconds: 800),
        child: FloatingActionButton.extended(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const AddActivityPage(),
              ),
            );
          },
          icon: const Icon(Icons.add),
          label: const Text('Add Activity'),
          backgroundColor: AppTheme.primaryColor,
          foregroundColor: Colors.white,
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return SingleChildScrollView(
      child: FadeInUp(
        duration: const Duration(milliseconds: 800),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 100),
              
              // <CHANGE> Updated to use withValues(alpha:) instead of deprecated withOpacity()
              SlideInDown(
                delay: const Duration(milliseconds: 300),
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.inbox_outlined,
                    size: 80,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
              
              const SizedBox(height: AppTheme.spacingXl),
              
              FadeInUp(
                delay: const Duration(milliseconds: 600),
                child: Text(
                  'No activities yet',
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
              
              const SizedBox(height: AppTheme.spacingSm),
              
              FadeInUp(
                delay: const Duration(milliseconds: 800),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Text(
                    'Start tracking your daily activities and build productive habits',
                    style: GoogleFonts.inter(
                      color: AppTheme.textTertiary,
                      fontSize: 16,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              
              const SizedBox(height: AppTheme.spacingXl),
              
              SlideInUp(
                delay: const Duration(milliseconds: 1000),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 40),
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AddActivityPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text('Create Your First Activity'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 4,
                      shadowColor: AppTheme.primaryColor.withValues(alpha: 0.3),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: AppTheme.spacingXl),
              
              // Feature highlights
              FadeInUp(
                delay: const Duration(milliseconds: 1200),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Column(
                    children: [
                      Text(
                        'What you can track:',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const _FeatureItem(
                        icon: Icons.fitness_center,
                        title: 'Exercise & Health',
                        delay: 1400,
                      ),
                      const _FeatureItem(
                        icon: Icons.work,
                        title: 'Work & Projects',
                        delay: 1500,
                      ),
                      const _FeatureItem(
                        icon: Icons.school,
                        title: 'Learning & Skills',
                        delay: 1600,
                      ),
                      const _FeatureItem(
                        icon: Icons.favorite,
                        title: 'Personal & Hobbies',
                        delay: 1700,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActivityList(List<dynamic> activities) {
    return AnimationLimiter(
      child: ListView.builder(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        itemCount: activities.length,
        itemBuilder: (context, index) {
          final activity = activities[index];
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 600),
            child: SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(
                child: Card(
                  margin: const EdgeInsets.only(bottom: AppTheme.spacingMd),
                  elevation: 3,
                  shadowColor: Colors.black.withValues(alpha: 0.1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        PageRouteBuilder(
                          pageBuilder: (context, animation, secondaryAnimation) =>
                              ActivityDetailPage(activity: activity),
                          transitionDuration: const Duration(milliseconds: 300),
                          transitionsBuilder: (context, animation, secondaryAnimation, child) {
                            return FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0.0, 0.1),
                                  end: Offset.zero,
                                ).animate(CurvedAnimation(
                                  parent: animation,
                                  curve: Curves.easeOut,
                                )),
                                child: child,
                              ),
                            );
                          },
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white,
                            Colors.white.withValues(alpha: 0.95),
                          ],
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppTheme.spacingMd),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Activity Image
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                              ),
                              child: activity.primaryImageUrl != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                                      child: CachedNetworkImage(
                                        imageUrl: activity.primaryImageUrl!,
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) => Container(
                                          color: AppTheme.primaryColor.withValues(alpha: 0.1),
                                          child: Icon(
                                            Icons.image_outlined,
                                            color: AppTheme.primaryColor,
                                            size: 32,
                                          ),
                                        ),
                                        errorWidget: (context, url, error) => Container(
                                          color: AppTheme.primaryColor.withValues(alpha: 0.1),
                                          child: Icon(
                                            Icons.broken_image_outlined,
                                            color: AppTheme.primaryColor,
                                            size: 32,
                                          ),
                                        ),
                                      ),
                                    )
                                  : Icon(
                                      activity.category?.icon ?? Icons.assistant_photo,
                                      color: AppTheme.primaryColor,
                                      size: 32,
                                    ),
                            ),
                            const SizedBox(width: AppTheme.spacingMd),
                            
                            // Activity Content
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Title and Category
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          activity.title,
                                          style: GoogleFonts.inter(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: AppTheme.textPrimary,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (activity.category != null) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: activity.category!.color.withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            activity.category!.name,
                                            style: GoogleFonts.inter(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w500,
                                              color: activity.category!.color,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  
                                  const SizedBox(height: 4),
                                  
                                  // Description
                                  if (activity.description != null && activity.description!.isNotEmpty)
                                    Text(
                                      activity.description!,
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        color: AppTheme.textSecondary,
                                        height: 1.4,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  
                                  const SizedBox(height: 8),
                                  
                                  // Tags Row
                                  if (activity.tags.isNotEmpty) ...[
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 4,
                                      children: activity.tags.take(3).map((tag) => 
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppTheme.backgroundColor,
                                            borderRadius: BorderRadius.circular(10),
                                            border: Border.all(
                                              color: AppTheme.borderColor,
                                              width: 1,
                                            ),
                                          ),
                                          child: Text(
                                            '#${tag.name}',
                                            style: GoogleFonts.inter(
                                              fontSize: 11,
                                              color: AppTheme.textTertiary,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ).toList(),
                                    ),
                                    const SizedBox(height: 8),
                                  ],
                                  
                                  // Bottom Row: Time, Duration, Location
                                  Row(
                                    children: [
                                      // Time
                                      Icon(
                                        Icons.access_time,
                                        size: 14,
                                        color: AppTheme.textTertiary,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        app_date_utils.DateUtils.formatRelative(activity.createdAt),
                                        style: GoogleFonts.inter(
                                          fontSize: 12,
                                          color: AppTheme.textTertiary,
                                        ),
                                      ),
                                      
                                      // Duration
                                      if (activity.metrics.duration != null) ...[
                                        const SizedBox(width: 12),
                                        Icon(
                                          Icons.schedule,
                                          size: 14,
                                          color: AppTheme.textTertiary,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          app_date_utils.DateUtils.formatDuration(activity.metrics.duration!),
                                          style: GoogleFonts.inter(
                                            fontSize: 12,
                                            color: AppTheme.textTertiary,
                                          ),
                                        ),
                                      ],
                                      
                                      // Location
                                      if (activity.location.name != null && activity.location.name!.isNotEmpty) ...[
                                        const SizedBox(width: 12),
                                        Icon(
                                          Icons.location_on_outlined,
                                          size: 14,
                                          color: AppTheme.textTertiary,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            activity.location.name!,
                                            style: GoogleFonts.inter(
                                              fontSize: 12,
                                              color: AppTheme.textTertiary,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// <CHANGE> Moved _FeatureItem class outside of _HomePageState (it was incorrectly nested)
// This class must be at the top-level to avoid the "classes can't be declared inside other classes" error
class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final int delay;

  const _FeatureItem({
    required this.icon,
    required this.title,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    return FadeInLeft(
      delay: Duration(milliseconds: delay),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                size: 16,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}