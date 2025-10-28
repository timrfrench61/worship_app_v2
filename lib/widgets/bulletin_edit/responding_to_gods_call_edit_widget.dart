import 'package:flutter/material.dart';
import 'package:worship_app_v2/utilities/formatting.dart';
import 'package:worship_app_v2/widgets/bulletin/tabs/doxology_widget.dart';
import 'package:worship_app_v2/widgets/bulletin/response_widget.dart';
import 'package:worship_app_v2/widgets/bulletin/sacrament_widget.dart';

class RespondingToGodsCallEditWidget extends StatefulWidget {
  final TextEditingController prayerOfThePeopleController;
  final TextEditingController theLordsPrayerController;
  final TextEditingController doxologyController;
  final TextEditingController dedicationOfGiftsController;
  final TextEditingController benedictionController;
  final TextEditingController responseController;

  const RespondingToGodsCallEditWidget({
    super.key,
    required this.prayerOfThePeopleController,
    required this.theLordsPrayerController,
    required this.doxologyController,
    required this.dedicationOfGiftsController,
    required this.benedictionController,
    required this.responseController,
    this.showCommunion = false,
  });

  final bool showCommunion;

  @override
  State<RespondingToGodsCallEditWidget> createState() => _RespondingToGodsCallTabWidgetState();
}

class _RespondingToGodsCallTabWidgetState extends State<RespondingToGodsCallEditWidget> 
    with AutomaticKeepAliveClientMixin {

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Optional Sacrament section at the beginning of this tab
          if (widget.showCommunion) ...[
            const SacramentWidget(),
            const SizedBox(height: 16),
          ],
        

          FM.BuildHeading2("PRAYERS OF THE PEOPLE"),
          const SizedBox(height: 16),
          // The Lord's Prayer
          FM.BuildHeading2("THE LORD'S PRAYER"),
          
          const SizedBox(height: 16),
          
          // Doxology
          DoxologyWidget(),
          
          const SizedBox(height: 16),
          FM.BuildHeading2("DEDICATION OF OUR GIFTS TO GOD"),

          
          const SizedBox(height: 16),
          FM.BuildHeading2("BENEDICTION"),

          
          const SizedBox(height: 16),
          
          // Response
          ResponseWidget(),
          
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}