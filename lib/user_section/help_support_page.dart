import 'package:flutter/material.dart';
import 'package:glassmorphism/glassmorphism.dart';
import 'package:jugad_junction/theme/theme.dart';

class HelpSupportPage extends StatelessWidget {
  const HelpSupportPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppTheme.backgroundColor, AppTheme.surfaceColor],
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              const SliverAppBar(
                floating: true,
                snap: true,
                backgroundColor: Colors.transparent,
                elevation: 0,
                title: Text(
                  'Help & Support',
                  style: TextStyle(
                    color: AppTheme.textColor,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildListDelegate([
                  _buildSection(
                      'Frequently Asked Questions', Icons.question_answer, [
                    _buildFAQItem('How can I cancel a booking?'),
                    _buildFAQItem('What if the service provider is late?'),
                    _buildFAQItem('How do I update my profile information?'),
                  ]),
                  _buildSection('Contact Support', Icons.contact_support, [
                    const Text('Email: support@example.com',
                        style: TextStyle(color: AppTheme.textColor)),
                    const SizedBox(height: 10),
                    const Text('Phone: +1 234 567 890',
                        style: TextStyle(color: AppTheme.textColor)),
                  ]),
                  _buildSection('Track Complaints', Icons.assignment, [
                    const Text(
                        'View the status of your complaints and updates directly in this section.',
                        style: TextStyle(color: AppTheme.textColor)),
                  ]),
                  _buildSection('Give Feedback', Icons.feedback, [
                    const Text(
                        'We value your feedback! Let us know how we can improve our services.',
                        style: TextStyle(color: AppTheme.textColor)),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () {
                        // TODO: Navigate to feedback form
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                        textStyle: const TextStyle(fontSize: 14),
                      ),
                      child: const Text('Submit Feedback'),
                    ),
                  ]),
                  _buildSection('User Guides', Icons.book, [
                    const Text(
                        'Learn how to use the platform effectively with our detailed guides.',
                        style: TextStyle(color: AppTheme.textColor)),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () {
                        // TODO: Navigate to guides section
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                        textStyle: const TextStyle(fontSize: 14),
                      ),
                      child: const Text('View Guides'),
                    ),
                  ]),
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
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          const Icon(Icons.question_answer, color: AppTheme.primaryColor),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              question,
              style: const TextStyle(color: AppTheme.textColor, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, IconData icon, List<Widget> content) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 20.0),
      child: GlassmorphicFlexContainer(
        borderRadius: 20,
        blur: 20,
        border: 2,
        linearGradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.1),
            Colors.white.withOpacity(0.05),
          ],
        ),
        borderGradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.5),
            Colors.white.withOpacity(0.5),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: AppTheme.primaryColor, size: 28),
                  const SizedBox(width: 10),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ...content,
            ],
          ),
        ),
      ),
    );
  }
}
