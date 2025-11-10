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
  static pw.Widget pdfWidget(pw.Font regularFont, pw.Font boldFont) {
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


/// A reusable section that displays the Apostles' Creed in the UI and
/// provides a PDF builder for the bulletin PDF generator.
class ApostlesCreedSection extends StatelessWidget {
  const ApostlesCreedSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          SizedBox(height: 8),
          Text('THE APOSTLES CREED', style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text(                     
'\t\t\t\t\t\tI believe in God the Father almighty,\n'                        
'\t\t\t\t\t\tmaker of heaven and earth,\n'
'\t\t\t\t\t\tand in Jesus Christ, his only Son, our Lord,\n'
'\t\t\t\t\t\twho was conceived by the Holy Spirit\n'
'\t\t\t\t\t\tborn of the Virgin Mary,\n'
'\t\t\t\t\t\tsuffered under Pontius Pilate, \n'
'\t\t\t\t\t\twas crucified, dead, and buried,\n'
'\t\t\t\t\t\tHe descended into hell, \n'
'\t\t\t\t\t\tThe third day he rose again from the dead,\n'
'\t\t\t\t\t\tHe ascended into heaven and is seated \n'
'\t\t\t\t\t\tat the right hand of God the Father almighty,\n'
'\t\t\t\t\t\tfrom whence He shall come \t\t\n'
'\t\t\t\t\t\tto judge the quick and the dead.\n'
'\t\t\t\t\t\tI believe in the Holy Spirit,\n'
'\t\t\t\t\t\tthe holy catholic church, \n'
'\t\t\t\t\t\tthe communion of saints,\n'
'\t\t\t\t\t\tthe forgiveness of sins,\n'
'\t\t\t\t\t\tthe resurrection of the body,\n'
'\t\t\t\t\t\tAnd The Life Everlasting\n'
'\t\t\t\t\t\tAmen'
),
          SizedBox(height: 8),
        ],
      ),
    );
  }

  /// Returns a pdf/widgets (pw.Widget) representing the Apostles' Creed.
  static pw.Widget pdfWidget(pw.Font regularFont, pw.Font boldFont) {
    // Preserve the user's original wrapping exactly in the PDF output.
    const creed =                     
'\t\t\t\t\t\tI believe in God the Father almighty,\n'                        
'\t\t\t\t\t\tmaker of heaven and earth,\n'
'\t\t\t\t\t\tand in Jesus Christ, his only Son, our Lord,\n'
'\t\t\t\t\t\twho was conceived by the Holy Spirit\n'
'\t\t\t\t\t\tborn of the Virgin Mary,\n'
'\t\t\t\t\t\tsuffered under Pontius Pilate, \n'
'\t\t\t\t\t\twas crucified, dead, and buried,\n'
'\t\t\t\t\t\tHe descended into hell, \n'
'\t\t\t\t\t\tThe third day he rose again from the dead,\n'
'\t\t\t\t\t\tHe ascended into heaven and is seated \n'
'\t\t\t\t\t\tat the right hand of God the Father almighty,\n'
'\t\t\t\t\t\tfrom whence He shall come \t\t\n'
'\t\t\t\t\t\tto judge the quick and the dead.\n'
'\t\t\t\t\t\tI believe in the Holy Spirit,\n'
'\t\t\t\t\t\tthe holy catholic church, \n'
'\t\t\t\t\t\tthe communion of saints,\n'
'\t\t\t\t\t\tthe forgiveness of sins,\n'
'\t\t\t\t\t\tthe resurrection of the body,\n'
'\t\t\t\t\t\tAnd The Life Everlasting\n'
'\t\t\t\t\t\tAmen';
    return pw.Container(
      padding: const pw.EdgeInsets.only(top: 6, bottom: 6),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('THE APOSTLES CREED', style: pw.TextStyle(font: boldFont, fontSize: 11)),
          pw.SizedBox(height: 6),
          pw.Text(creed, style: pw.TextStyle(font: regularFont, fontSize: 10)),
          pw.SizedBox(height: 6),
        ],
      ),
    );
  }
}

