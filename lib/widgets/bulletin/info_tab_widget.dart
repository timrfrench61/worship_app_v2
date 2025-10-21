import 'package:flutter/material.dart';
import 'package:worship_app_v2/models/bulletin_entry.dart';
import 'package:worship_app_v2/utilities/formatting.dart';
import 'package:worship_app_v2/widgets/bulletin/church_contact_widget.dart';

class InfoTabWidget extends StatelessWidget {
  final BulletinEntry bulletin;
  const InfoTabWidget({super.key, required this.bulletin});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ChurchContactWidget(),
        ],
      ),
    );
  }
}

