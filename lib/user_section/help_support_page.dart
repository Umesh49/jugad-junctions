import 'package:flutter/material.dart';
import 'package:jugad_junction/theme/theme.dart';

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
                    'Frequently Asked Questions',
                    Icons.question_answer,
                    [
                      _buildFAQItem('How can I cancel a booking?'),
                      _buildFAQItem('What if the service provider is late?'),
                      _buildFAQItem('How do I update my profile information?'),
                    ],
                  ),
                  _buildSection(
                    'Contact Support',
                    Icons.contact_support,
                    [
                      Text('Email: support@example.com',
                          style: AppTheme.textTheme.bodyLarge),
                      SizedBox(height: AppTheme.smallSpacing),
                      Text('Phone: +1 234 567 890',
                          style: AppTheme.textTheme.bodyLarge),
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
                          // TODO: Navigate to feedback form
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
                          // TODO: Navigate to guides section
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

  Widget _buildFAQItem(String question) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppTheme.smallSpacing),
      child: Row(
        children: [
          Icon(Icons.question_answer, color: AppTheme.accentColor),
          SizedBox(width: AppTheme.smallSpacing),
          Expanded(
            child: Text(
              question,
              style: AppTheme.textTheme.bodyLarge,
            ),
          ),
        ],
      ),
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
        blur: 20,
        border: 2,
        child: Padding(
          padding: EdgeInsets.all(AppTheme.largeSpacing),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon,
                      color: AppTheme.accentColor,
                      size: AppTheme.largeIconSize),
                  SizedBox(width: AppTheme.smallSpacing),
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
}
