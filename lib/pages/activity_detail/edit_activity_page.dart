import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/activity_model.dart';

class EditActivityPage extends ConsumerWidget {
  final ActivityModel activity;

  const EditActivityPage({super.key, required this.activity});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // For now, reuse AddActivityPage logic
    // TODO: Implement proper edit functionality with pre-filled data
    return const Scaffold(
      body: Center(
        child: Text('Edit Activity Page - Coming Soon'),
      ),
    );
  }
}