// ignore_for_file: avoid_print

import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import 'package:worship_app_v2/widgets/bulletin/sacrament_widget.dart';
import 'package:worship_app_v2/repositories/hymn_repository.dart';
import '../models/bulletin_entry.dart';
import '../models/hymn.dart';

class BulletinPdfService {
  static const double maxPages = 4.0;
  
  // Custom page format for folded bulletin (5.5" x 8" with 0.5" margins)
  static final foldedPageFormat = PdfPageFormat(
    5.5 * 72.0,  // 5.5 inches wide (72 points per inch)
    8.25 * 72.0,  // 8 inches tall (72 points per inch)
    marginAll: 0,
  );

  static Future<void> printBulletin(BulletinEntry bulletin) async {
    try {
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async {
          // Always generate with our custom format, ignore the passed format
          final pdf = await generateBulletinPdf(bulletin);
          return pdf.save();
        },
        format: foldedPageFormat,  // This sets the print dialog format preference
        name: 'bulletin_${DateFormat('yyyy-MM-dd').format(bulletin.date)}.pdf',
      );
    } catch (e) {
      print('Print error: $e');
      // Fallback: If printing fails, try alternative approach
      rethrow;
    }
  }

  static Future<Uint8List> generateBulletinPdfBytes(BulletinEntry bulletin) async {
    final pdf = await generateBulletinPdf(bulletin);
    final bytes = await pdf.save();
    
    // Debug: Log the PDF byte length and verify format
    print('Generated PDF bytes: ${bytes.length}');
    print('Expected format: 5.5" x 8" (${5.5 * 72.0} x ${8.0 * 72.0} points) with 0.5" margins');
    
    return bytes;
  }

  static Future<pw.Document> generateBulletinPdf(BulletinEntry bulletin) async {
    final pdf = pw.Document();

    // Load fonts for folded bulletin - Calibri Light equivalent  
    final regularFont = await PdfGoogleFonts.robotoLight();
    final boldFont = await PdfGoogleFonts.robotoBold();
    final italicFont = await PdfGoogleFonts.robotoLightItalic();



    // Debug: Print the page format dimensions
    print('PDF Page Format: ${foldedPageFormat.width} x ${foldedPageFormat.height} points');
    print('PDF Page Format: ${foldedPageFormat.width / 72.0}" x ${foldedPageFormat.height / 72.0}" inches');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: foldedPageFormat,  // Use our static custom format
        margin: const pw.EdgeInsets.all(18), // 0.25" margins (18pt = 0.25")
        maxPages: maxPages.toInt(),  
        build: (pw.Context context) {
          return _buildFoldedBulletin(bulletin, regularFont, boldFont, italicFont);
        },
      ),
    );

    return pdf;
  }

  static List<pw.Widget> _buildFoldedBulletin(
    BulletinEntry bulletin, 
    pw.Font regularFont, 
    pw.Font boldFont,
    pw.Font italicFont
  ) {
    // Local function for centered headers with proper font
    pw.Widget buildCenteredHeader(String text) {
      return pw.Container(
        width: double.infinity,
        child: pw.Text(
          text,
          style: pw.TextStyle(
            font: regularFont,  // Now uses the Roboto Light font
            fontSize: 16, 
            color: PdfColors.blue700
          ),
          textAlign: pw.TextAlign.center,
        ),
      );
    }

    return [
      // Optional: Insert a blank first page
      // pw.Container(height: double.infinity), // Blank page content
      pw.NewPage(), // Force page break to start content on page 2
      pw.NewPage(),
      // Header section with proper individual centering
      buildCenteredHeader('Kenton Church'),
      pw.SizedBox(height: 4),
      buildCenteredHeader(DateFormat('MMMM d, yyyy').format(bulletin.date)),
      pw.SizedBox(height: 4),
      buildCenteredHeader('Gathering to Worship'),
      
      // Draft notice as separate centered row with proper published logic
      if (!bulletin.published) ...[
        pw.SizedBox(height: 6),
        buildCenteredHeader('DRAFT'),
      ],
      
      pw.SizedBox(height: 12),
      
      // All content below is LEFT-ALIGNED, 13pt headings
      _buildLeftAlignedHeader('WELCOME AND ANNOUNCEMENTS'),
      pw.SizedBox(height: 4),
      _buildCallToWorship(bulletin, regularFont, boldFont),
      _buildLeftAlignedHeader('* PRAISE MUSIC'),
      pw.SizedBox(height: 4),
      _buildLeftAlignedDetail(bulletin.praiseSong1),
      pw.SizedBox(height: 4),      
      _buildLeftAlignedDetail(bulletin.praiseSong2),
      pw.SizedBox(height: 4),      
      _buildLeftAlignedDetail(bulletin.praiseSong3),
      pw.SizedBox(height: 4),      
      _buildLeftAlignedHeader('* INVOCATION'),
      pw.SizedBox(height: 4),
      
      _buildHymnHeader(bulletin.hymn1),
      pw.SizedBox(height: 4),
      _buildLeftAlignedHeader('SCRIPTURE - ${bulletin.scripture1}'),
      pw.SizedBox(height: 4),
      _buildLeftAlignedPrayerOfConfession(bulletin, regularFont, boldFont),
      _buildLeftAlignedHeader('SILENT PRAYER'),
      pw.SizedBox(height: 4),
      _buildLeftAlignedHeader('ASSURANCE OF PARDON'),                
      pw.SizedBox(height: 16),
      
      // Optional: Force a page break before "Hearing God's Word"
      pw.NewPage(),

      buildCenteredHeader('Hearing God\'s Word'),
      pw.SizedBox(height: 4),
      _buildHymnHeader(bulletin.hymn2),
      pw.SizedBox(height: 4),
      _buildLeftAlignedHeader('PASSING OF THE PEACE'),
      pw.SizedBox(height: 4),
      _buildLeftAlignedHeader('MINUTE FOR MISSION'),
      pw.SizedBox(height: 4),
      _buildLeftAlignedHeader('SCRIPTURE - ${bulletin.scripture2}'),
      pw.SizedBox(height: 4),      
      _buildSermonDetails(bulletin, regularFont, boldFont, italicFont),
      buildCenteredHeader('Responding to God\'s Call'),
      pw.SizedBox(height: 4),      
      if (bulletin.communionService) ...[
        pw.SizedBox(height: 6),
        // Use ApostlesCreedSection.pdfWidget to render the creed
        SacramentPdfWidget.pdfWidget(regularFont, boldFont),
        pw.SizedBox(height: 8),
      ],
      _buildLeftAlignedHeader('PRAYERS OF THE PEOPLE'),
      pw.SizedBox(height: 4),
      _buildLeftAlignedHeader('LORD\'S PRAYER'),
      pw.SizedBox(height: 4),            
      _buildLeftAlignedHeader('* DOXOLOGY'),
      pw.SizedBox(height: 4),            
      _buildLeftAlignedHeader('DEDICATION OF OUR GIFTS TO GOD'),
      pw.SizedBox(height: 4),      
      _buildLeftAlignedHeader('* BENEDICTION'),
      pw.SizedBox(height: 4),                
      // Responding to God's Call - Centered, 12pt  
      _buildResponse(bulletin, regularFont, boldFont),
      pw.NewPage(),
      // Church info at bottom - LEFT ALIGNED
      pw.SizedBox(height: 20),
      // Include communion details within church information if enabled

      _buildChurchInformation(bulletin, regularFont, boldFont),
      // Optional Apostles' Creed block at the start of Responding section
      if (bulletin.communionService) ...[
        pw.SizedBox(height: 6),
        // Use ApostlesCreedSection.pdfWidget to render the creed
        ApostlesCreedSection.pdfWidget(regularFont, boldFont),
        pw.SizedBox(height: 8),
      ],
    ];
  }

  // Left-aligned header for section titles
  static pw.Widget _buildLeftAlignedHeader(String text) {
    return pw.Text(
      text,
      style: pw.TextStyle(
        fontSize: 13,
        color: PdfColors.blue700,
      ),
      textAlign: pw.TextAlign.left,
    );
  }

  // Hymn header with formatted title - looks up hymn number from HymnLibrary
  static pw.Widget _buildHymnHeader(String hymnString) {
    if (hymnString.isEmpty) return pw.SizedBox();
    
    String displayText;
    
    // First, try to parse the hymn from the HymnLibrary
    final hymn = HymnRepository.parseHymnFromText(hymnString);
    if (hymn != null) {
      // Found in hymn library - display as "title (number)"
      displayText = '${hymn.title} (${hymn.number})';
    } else {
      // Not found in library - try searching by title
      final searchResults = HymnRepository().searchSongs(hymnString);
      if (searchResults.isNotEmpty) {
        // Found a match - use the first result
        final foundHymn = searchResults.first;
        displayText = '${foundHymn.title} (${foundHymn.number})';
      } else {
        // No match found - display the original string as-is
        displayText = hymnString;
      }
    }
    
    return pw.Text(
      '* HYMN - $displayText',
      style: pw.TextStyle(
        fontSize: 13,
        color: PdfColors.blue700,
      ),
      textAlign: pw.TextAlign.left,
    );
  }
  static pw.Widget _buildLeftAlignedDetail(String text) {
    return pw.Text(
      text,
      style: pw.TextStyle(
        fontSize: 13,

      ),
      textAlign: pw.TextAlign.left,
    );
  }

  static pw.Widget _buildCallToWorship(BulletinEntry bulletin, pw.Font regularFont, pw.Font boldFont) {
    if (bulletin.callToWorship.isEmpty) return pw.SizedBox();
    
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _buildLeftAlignedHeader("CALL TO WORSHIP"),
        pw.SizedBox(height: 8),
        // Create the Leader/All table - left aligned
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.black, width: 1),
          columnWidths: {
            0: const pw.FixedColumnWidth(50),
            1: const pw.FlexColumnWidth(),
          },
          children: [
            pw.TableRow(children: [
              pw.Container(
                padding: const pw.EdgeInsets.all(3),
                child: pw.Text('Leader', style: pw.TextStyle(font: boldFont, fontSize: 9)),
              ),
              pw.Container(
                padding: const pw.EdgeInsets.all(3),
                child: pw.Text('We gather as God\'s beloved children.', style: pw.TextStyle(font: regularFont, fontSize: 9)),
              ),
            ]),
            pw.TableRow(children: [
              pw.Container(
                padding: const pw.EdgeInsets.all(3),
                child: pw.Text('All', style: pw.TextStyle(font: boldFont, fontSize: 9)),
              ),
              pw.Container(
                padding: const pw.EdgeInsets.all(3),
                child: pw.Text('However glad we are, however out of sorts we are.', style: pw.TextStyle(font: regularFont, fontSize: 9)),
              ),
            ]),
            pw.TableRow(children: [
              pw.Container(
                padding: const pw.EdgeInsets.all(3),
                child: pw.Text('Leader', style: pw.TextStyle(font: boldFont, fontSize: 9)),
              ),
              pw.Container(
                padding: const pw.EdgeInsets.all(3),
                child: pw.Text('We come together as a people whom Jesus calls into community.', style: pw.TextStyle(font: regularFont, fontSize: 9)),
              ),
            ]),
            pw.TableRow(children: [
              pw.Container(
                padding: const pw.EdgeInsets.all(3),
                child: pw.Text('All', style: pw.TextStyle(font: boldFont, fontSize: 9)),
              ),
              pw.Container(
                padding: const pw.EdgeInsets.all(3),
                child: pw.Text('So this becomes a place where all are welcome.', style: pw.TextStyle(font: regularFont, fontSize: 9)),
              ),
            ]),
            pw.TableRow(children: [
              pw.Container(
                padding: const pw.EdgeInsets.all(3),
                child: pw.Text('Leader', style: pw.TextStyle(font: boldFont, fontSize: 9)),
              ),
              pw.Container(
                padding: const pw.EdgeInsets.all(3),
                child: pw.Text('We have come to give thanks, to pray and sing, and to be with others.', style: pw.TextStyle(font: regularFont, fontSize: 9)),
              ),
            ]),
            pw.TableRow(children: [
              pw.Container(
                padding: const pw.EdgeInsets.all(3),
                child: pw.Text('All', style: pw.TextStyle(font: boldFont, fontSize: 9)),
              ),
              pw.Container(
                padding: const pw.EdgeInsets.all(3),
                child: pw.Text('Let us worship God.', style: pw.TextStyle(font: regularFont, fontSize: 9)),
              ),
            ]),
          ],
        ),
        pw.SizedBox(height: 12),
      ],
    );
  }

  static pw.Widget _buildLeftAlignedPrayerOfConfession(BulletinEntry bulletin, pw.Font regularFont, pw.Font boldFont) {
    if (bulletin.prayerOfConfession.isEmpty) return pw.SizedBox();
    
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
      _buildLeftAlignedHeader('PRAYER OF CONFESSION'),
        pw.SizedBox(height: 6),
        pw.Text(
          bulletin.prayerOfConfession,
          style: pw.TextStyle(font: regularFont, fontSize: 10, color: PdfColors.black),
          textAlign: pw.TextAlign.justify,
        ),
        pw.SizedBox(height: 10),
        
      ],
    );
  }

  static pw.Widget _buildSermonDetails(BulletinEntry bulletin, pw.Font regularFont, pw.Font boldFont, pw.Font italicFont) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [

        if (bulletin.sermon.isNotEmpty) ...[
          pw.Text(
            'SERMON - ${bulletin.sermon}',
            style: pw.TextStyle(font: regularFont, fontSize: 13, color: PdfColors.blue700),
            textAlign: pw.TextAlign.left,
          ),
            if (bulletin.sermonPresenter.isNotEmpty) ...[
            pw.SizedBox(height: 4),
            pw.Padding(
              padding: const pw.EdgeInsets.only(left: 20),
              child: pw.Text(
              bulletin.sermonPresenter,
              style: pw.TextStyle(
                font: italicFont,
                fontSize: 12,
                color: PdfColors.black,
              ),
              textAlign: pw.TextAlign.left,
              ),
            ),
            ],
            if (bulletin.sermonAuthor.isNotEmpty) ...[
            pw.SizedBox(height: 2),
            pw.Padding(
              padding: const pw.EdgeInsets.only(left: 20),
              child: pw.Text(
              'From a sermon by ${bulletin.sermonAuthor}',
              style: pw.TextStyle(
                font: italicFont,
                fontSize: 12,
                color: PdfColors.black,
              ),
              textAlign: pw.TextAlign.left,
              ),
            ),
            ],
          pw.SizedBox(height: 10),
        ],
        if (bulletin.hymn3.isNotEmpty) ...[
          _buildHymnHeader(bulletin.hymn3),
          pw.SizedBox(height: 6),
        ],
      ],
    );
  }

  static pw.Widget _buildResponse(BulletinEntry bulletin, pw.Font regularFont, pw.Font boldFont) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
  
        if (bulletin.response.isNotEmpty) ...[
          pw.Text(
            '* RESPONSE – ${bulletin.response}',
            style: pw.TextStyle(font: regularFont, fontSize: 13, color: PdfColors.blue700),
            textAlign: pw.TextAlign.left,
          ),
          pw.SizedBox(height: 6),
          // Add the verse content - left aligned but indented
          pw.Padding(
            padding: const pw.EdgeInsets.only(left: 10),
            child: pw.Text(
              'I\'m so glad I\'m a part of the family of God\nI\'ve been washed in the fountain, cleansed by his blood!\nJoint heirs with Jesus as we travel this sod,\nFor I\'m part of the family, the family of God.',
              style: pw.TextStyle(font: regularFont, fontSize: 12, color: PdfColors.black),
              textAlign: pw.TextAlign.left,
            ),
          ),
        ],
      ],
    );
  }




  
  static pw.Widget _buildChurchInformation(BulletinEntry bulletin, pw.Font regularFont, pw.Font boldFont) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Kenton Church',
          style: pw.TextStyle(font: regularFont, fontSize: 10, color: PdfColors.black),
          textAlign: pw.TextAlign.left,
        ),
        pw.Text(
          '2115 N Lombard St • 503.289.7522',
          style: pw.TextStyle(font: regularFont, fontSize: 9, color: PdfColors.black),
          textAlign: pw.TextAlign.left,
        ),
        pw.Text(
          'www.kentonchurch.org',
          style: pw.TextStyle(font: regularFont, fontSize: 9, color: PdfColors.blue700),
          textAlign: pw.TextAlign.left,
        ),
        pw.Text(
          'kentonchurch.epg@gmail.com',
          style: pw.TextStyle(font: regularFont, fontSize: 9, color: PdfColors.blue700),
          textAlign: pw.TextAlign.left,
        ),          
        pw.Text(
          'WIFI: jesussaves1926',
          style: pw.TextStyle(font: regularFont, fontSize: 8, color: PdfColors.black),
          textAlign: pw.TextAlign.left,
        ),
        pw.Text(
          'Simulcast at facebook.com/kentonchurchEPC and',
          style: pw.TextStyle(font: regularFont, fontSize: 8, color: PdfColors.black),
          textAlign: pw.TextAlign.left,
        ),          
        pw.Text(
          'https://www.youtube.com/@kentonchurchepc8338',
          style: pw.TextStyle(font: regularFont, fontSize: 8, color: PdfColors.black),
          textAlign: pw.TextAlign.left,
        ),                    
      ],
    );
  }
}