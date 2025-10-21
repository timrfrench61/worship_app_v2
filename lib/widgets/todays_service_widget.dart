import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/bulletin/bulletin_bloc.dart';
import '../bloc/bulletin/bulletin_state.dart';
import '../models/bulletin_entry.dart';

class TodaysServiceWidget extends StatelessWidget {
  const TodaysServiceWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BulletinBloc, BulletinState>(
      builder: (context, state) {
        if (state is BulletinLoaded && state.todaysBulletin != null) {
          final todaysBulletin = state.todaysBulletin!;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),
              Text(
                "Today's Service: ${todaysBulletin.title}",
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (todaysBulletin.sermon.isNotEmpty)
                Text(
                  "Sermon: ${todaysBulletin.sermon}",
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
            ],
          );
        }
        return const SizedBox.shrink(); // Return empty widget if no bulletin
      },
    );
  }
}