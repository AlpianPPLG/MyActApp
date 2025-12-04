import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../config/theme.dart';
import '../../providers/activity_provider.dart';
import '../../models/activity_model.dart';
import '../../constants/app_constants.dart';
import '../activity_detail/activity_detail_page.dart';
import 'package:animate_do/animate_do.dart';

class CalendarPage extends ConsumerStatefulWidget {
  const CalendarPage({super.key});

  @override
  ConsumerState<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends ConsumerState<CalendarPage> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  List<ActivityModel> _getActivitiesForDay(DateTime day, List<ActivityModel> allActivities) {
    return allActivities.where((activity) {
      return isSameDay(activity.createdAt, day);
    }).toList();
  }

  Map<DateTime, List<ActivityModel>> _groupActivitiesByDate(List<ActivityModel> activities) {
    Map<DateTime, List<ActivityModel>> grouped = {};
    for (var activity in activities) {
      final date = DateTime(
        activity.createdAt.year,
        activity.createdAt.month,
        activity.createdAt.day,
      );
      grouped.putIfAbsent(date, () => []);
      grouped[date]!.add(activity);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final activityState = ref.watch(activityProvider);
    final activitiesByDate = _groupActivitiesByDate(activityState.activities);
    final selectedDayActivities = _selectedDay != null
        ? _getActivitiesForDay(_selectedDay!, activityState.activities)
        : <ActivityModel>[];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Calendar',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(AppTheme.spacingMd),
            child: TableCalendar<ActivityModel>(
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              calendarFormat: _calendarFormat,
              eventLoader: (day) => _getActivitiesForDay(day, activityState.activities),
              startingDayOfWeek: StartingDayOfWeek.monday,
              calendarStyle: CalendarStyle(
                todayDecoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                selectedDecoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  shape: BoxShape.circle,
                ),
                markerDecoration: BoxDecoration(
                  color: AppTheme.secondaryColor,
                  shape: BoxShape.circle,
                ),
                markersMaxCount: 3,
              ),
              headerStyle: HeaderStyle(
                formatButtonVisible: true,
                titleCentered: true,
                formatButtonShowsNext: false,
                formatButtonDecoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
                formatButtonTextStyle: GoogleFonts.inter(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
                titleTextStyle: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              },
              onFormatChanged: (format) {
                setState(() {
                  _calendarFormat = format;
                });
              },
              onPageChanged: (focusedDay) {
                _focusedDay = focusedDay;
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
            child: Row(
              children: [
                Icon(Icons.event, size: 20, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  _selectedDay != null
                      ? '${_selectedDay!.day} ${_getMonthName(_selectedDay!.month)} ${_selectedDay!.year}'
                      : 'Select a date',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  '${selectedDayActivities.length} activities',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: AppTheme.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spacingMd),
          Expanded(
            child: selectedDayActivities.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.event_busy,
                          size: 64,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No activities on this day',
                          style: GoogleFonts.inter(
                            color: AppTheme.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
                    itemCount: selectedDayActivities.length,
                    itemBuilder: (context, index) {
                      final activity = selectedDayActivities[index];
                      return FadeInUp(
                        delay: Duration(milliseconds: index * 50),
                        child: Card(
                          margin: const EdgeInsets.only(bottom: AppTheme.spacingSm),
                          child: ListTile(
                            leading: activity.category != null
                                ? CircleAvatar(
                                    backgroundColor: Color(int.parse(activity.category!.color))
                                        .withOpacity(0.2),
                                    child: Icon(
                                      Icons.category,
                                      color: Color(int.parse(activity.category!.color)),
                                      size: 20,
                                    ),
                                  )
                                : CircleAvatar(
                                    backgroundColor: AppTheme.primaryColor.withOpacity(0.2),
                                    child: Icon(
                                      Icons.event,
                                      color: AppTheme.primaryColor,
                                      size: 20,
                                    ),
                                  ),
                            title: Text(
                              activity.title,
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (activity.description != null &&
                                    activity.description!.isNotEmpty)
                                  Text(
                                    activity.description!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.inter(fontSize: 12),
                                  ),
                                Row(
                                  children: [
                                    if (activity.metrics.mood != null) ...[
                                      Text(
                                        AppConstants.moodEmojis[activity.metrics.mood!] ?? '',
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                      const SizedBox(width: 4),
                                    ],
                                    if (activity.metrics.duration != null)
                                      Text(
                                        '${activity.metrics.duration} min',
                                        style: GoogleFonts.inter(
                                          fontSize: 11,
                                          color: AppTheme.textTertiary,
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                            trailing: Icon(
                              Icons.chevron_right,
                              color: AppTheme.textTertiary,
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      ActivityDetailPage(activity: activity),
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  String _getMonthName(int month) {
    const months = [
      '',
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return months[month];
  }
}
