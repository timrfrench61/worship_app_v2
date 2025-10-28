import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ChurchContactEditWidget extends StatelessWidget {
  const ChurchContactEditWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with church name
          Row(
            children: [
              Icon(
                Icons.church,
                color: Colors.purple.shade700,
                size: 28,
              ),
              const SizedBox(width: 12),
              Text(
                'Kenton Church',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.purple.shade800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Address
          _buildContactRow(Icons.location_on, '2115 N Lombard St', onTap: () => _openMap()),
          const SizedBox(height: 8),

          // Phone
          _buildContactRow(Icons.phone, '503.289.7522', onTap: () => _makePhoneCall('5032897522')),
          const SizedBox(height: 8),

          // Website
          _buildContactRow(Icons.web, 'www.kentonchurch.org', onTap: () => _openWebsite('https://www.kentonchurch.org')),
          const SizedBox(height: 8),

          // Email
          _buildContactRow(Icons.email, 'kentonchurch.epc@gmail.com', onTap: () => _sendEmail('kentonchurch.epc@gmail.com')),
          const SizedBox(height: 8),

          // WIFI
          Row(
            children: [
              Icon(Icons.wifi, color: Colors.grey.shade700, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'WIFI: in the sanctuary (jesussaves1926)',
                  style: TextStyle(color: Colors.grey.shade800, fontSize: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Simulcast links
          _buildContactRow(Icons.facebook, 'facebook.com/kentonchurchEPC', onTap: () => _openWebsite('https://facebook.com/kentonchurchEPC')),
          const SizedBox(height: 6),
          _buildContactRow(Icons.video_library, 'youtube.com/@kentonchurchepc8338', onTap: () => _openWebsite('https://www.youtube.com/@kentonchurchepc8338')),
        ],
      ),
    );
  }

  // ...existing code...

  Widget _buildContactRow(IconData icon, String text, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: Colors.grey.shade700, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: Colors.grey.shade800, fontSize: 14),
            ),
          ),
          if (onTap != null)
            Icon(Icons.open_in_new, color: Colors.grey.shade400, size: 14),
        ],
      ),
    );
  }

  void _openMap() async {
    const url = 'https://maps.google.com/?q=2115+N+Lombard+St,+Portland,+OR';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  void _makePhoneCall(String phoneNumber) async {
    final url = 'tel:$phoneNumber';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  void _sendEmail(String email) async {
    final url = 'mailto:$email';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  void _openWebsite(String website) async {
    if (await canLaunchUrl(Uri.parse(website))) {
      await launchUrl(Uri.parse(website));
    }
  }
}