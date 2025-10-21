import 'package:flutter/material.dart';
import 'package:worship_app_v2/models/bulletin_entry.dart';
import 'package:worship_app_v2/utilities/formatting.dart';

class SermonWidget extends StatelessWidget {
  final BulletinEntry bulletin;
  const SermonWidget({super.key, required this.bulletin});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FM.BuildHeading2('SERMON ${bulletin.sermon}'),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: FM.BuildHeading2(
            'By: ${bulletin.sermonPresenter}',
            italic: true,
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}