import 'package:flutter/material.dart';
import 'package:jugad_junction/theme/theme.dart';
import 'package:url_launcher/url_launcher.dart';

import '../components/glassmorphic_help_container.dart';

class HelpSupportPage extends StatelessWidget {
  const HelpSupportPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: AppTheme.primaryGradient,
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                floating: true,
                snap: true,
                backgroundColor: Colors.transparent,
                elevation: 0,
                title: Text(
                  'Help & Support',
                  style: AppTheme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildListDelegate([
                  _buildSection(
                    'F.A.Q',
                    Icons.question_answer,
                    [
                      _buildFAQItem('How can I cancel a booking?',
                          'You can cancel a booking by going to your booking history and selecting the "Cancel" option.'),
                      _buildFAQItem('What if the service provider is late?',
                          'If the service provider is late, you can contact them directly via the app or reach out to support.'),
                      _buildFAQItem('How do I update my profile information?',
                          'You can update your profile information by going to the "Profile" section and editing your details.'),
                    ],
                  ),
                  _buildSection(
                    'Contact Support',
                    Icons.contact_support,
                    [
                      GestureDetector(
                        onTap: () => _launchURL('mailto:support@example.com'),
                        child: Text('Email: support@example.com',
                            style: AppTheme.textTheme.bodyLarge),
                      ),
                      SizedBox(height: AppTheme.smallSpacing),
                      GestureDetector(
                        onTap: () => _launchURL('tel:+91-1234567890'),
                        child: Text('Phone: +91 123 456 7890',
                            style: AppTheme.textTheme.bodyLarge),
                      ),
                    ],
                  ),
                  _buildSection(
                    'Track Complaints',
                    Icons.assignment,
                    [
                      Text(
                        'View the status of your complaints and updates directly in this section.',
                        style: AppTheme.textTheme.bodyLarge,
                      ),
                    ],
                  ),
                  _buildSection(
                    'Give Feedback',
                    Icons.feedback,
                    [
                      Text(
                        'We value your feedback! Let us know how we can improve our services.',
                        style: AppTheme.textTheme.bodyLarge,
                      ),
                      SizedBox(height: AppTheme.mediumSpacing),
                      ElevatedButton(
                        onPressed: () {
                          _showFutureImplementationDialog(context);
                        },
                        child: Text('Submit Feedback'),
                      ),
                    ],
                  ),
                  _buildSection(
                    'User Guides',
                    Icons.book,
                    [
                      Text(
                        'Learn how to use the platform effectively with our detailed guides.',
                        style: AppTheme.textTheme.bodyLarge,
                      ),
                      SizedBox(height: AppTheme.mediumSpacing),
                      ElevatedButton(
                        onPressed: () {
                          _showFutureImplementationDialog(context);
                        },
                        child: Text('View Guides'),
                      ),
                    ],
                  ),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFAQItem(String question, String answer) {
    return _ExpandableFAQItem(
      question: question,
      answer: answer,
    );
  }

  Widget _buildSection(String title, IconData icon, List<Widget> content) {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: AppTheme.mediumSpacing,
        horizontal: AppTheme.largeSpacing,
      ),
      child: GlassmorphicHelpContainer(
        borderRadius: AppTheme.largeBorderRadius,
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: AppTheme.largeSpacing,
            horizontal: 30,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon,
                      color: AppTheme.accentColor,
                      size: AppTheme.largeIconSize),
                  SizedBox(
                    width: AppTheme.smallSpacing,
                  ),
                  Text(
                    title,
                    style: AppTheme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppTheme.mediumSpacing),
              ...content,
            ],
          ),
        ),
      ),
    );
  }

  void _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw 'Could not launch $url';
    }
  }

  // Show a dialog for future implementation
  void _showFutureImplementationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Feature Coming Soon'),
          content: Text('This feature will be implemented in the future.'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('OK'),
            ),
          ],
        );
      },
    );
  }
}

class _ExpandableFAQItem extends StatefulWidget {
  final String question;
  final String answer;

  const _ExpandableFAQItem(
      {Key? key, required this.question, required this.answer})
      : super(key: key);

  @override
  _ExpandableFAQItemState createState() => _ExpandableFAQItemState();
}

class _ExpandableFAQItemState extends State<_ExpandableFAQItem> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppTheme.smallSpacing),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: Row(
              children: [
                Icon(Icons.question_answer, color: AppTheme.accentColor),
                SizedBox(width: AppTheme.smallSpacing),
                Expanded(
                  child: Text(
                    widget.question,
                    style: AppTheme.textTheme.bodyLarge,
                  ),
                ),
                Icon(
                  _isExpanded ? Icons.expand_less : Icons.expand_more,
                  color: AppTheme.accentColor,
                ),
              ],
            ),
          ),
          if (_isExpanded)
            Padding(
              padding: EdgeInsets.only(
                top: AppTheme.smallSpacing,
                left: AppTheme.largeSpacing, // Additional left padding
              ),
              child: Text(
                widget.answer,
                style: AppTheme.textTheme.bodyLarge,
              ),
            ),
        ],
      ),
    );
  }
}
