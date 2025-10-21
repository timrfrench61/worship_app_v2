import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../utilities/formatting.dart';

class SacramentWidget extends StatelessWidget {
  const SacramentWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 8),
        FM.BuildHeading2('SACRAMENT OF THE LORD\'S SUPPER'),
        SizedBox(height: 8),
        FM.BuildHeading2('WORDS OF INSTITUTION'),
        SizedBox(height: 4),
        FM.BuildHeading2('PRAYER OF SANCTIFICATION'),
        SizedBox(height: 4),
        FM.BuildHeading2('DISTRIBUTION OF THE ELEMENTS'),
        SizedBox(height: 4),
        FM.BuildHeading2('PRAYER OF THANKSGIVING'),
        SizedBox(height: 8),
        FM.BuildHeading2('* THE APOSTLES CREED (Page 4)'),
        SizedBox(height: 8),
      ],
    );
  }
}

class SacramentPdfWidget {
  static pw.Widget build(pw.Font regularFont, pw.Font boldFont) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 6),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('SACRAMENT OF THE LORD\'S SUPPER', style: pw.TextStyle(font: regularFont, fontSize: 13)),
          pw.SizedBox(height: 6),
          pw.Text('WORDS OF INSTITUTION', style: pw.TextStyle(font: regularFont, fontSize: 13)),
          pw.SizedBox(height: 4),
          pw.Text('PRAYER OF SANCTIFICATION', style: pw.TextStyle(font: regularFont, fontSize: 13)),
          pw.SizedBox(height: 4),
          pw.Text('DISTRIBUTION OF THE ELEMENTS', style: pw.TextStyle(font: regularFont, fontSize: 13)),
          pw.SizedBox(height: 4),
          pw.Text('PRAYER OF THANKSGIVING', style: pw.TextStyle(font: regularFont, fontSize: 13)),
          pw.SizedBox(height: 8),
          pw.Text('* THE APOSTLES CREED (Page 4)', style: pw.TextStyle(font: regularFont, fontSize: 13)),
        ],
      ),
    );
  }
}
