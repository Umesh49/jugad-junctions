import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:jugad_junction/components/premium_card.dart';
import 'package:jugad_junction/theme/theme.dart';
import 'package:jugad_junction/user_section/user_profile.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../config.dart';
import '../models/User.dart';
import '../util/login_page.dart';
import 'address_page.dart';
import 'help_support_page.dart';
import 'notifications_page.dart';

class ProfilePage extends StatefulWidget {
  final int userId;
  const ProfilePage({Key? key, required this.userId}) : super(key: key);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<User> _userFuture;

  @override
  void initState() {
    super.initState();
    _userFuture = fetchUserProfile(widget.userId);
  }

  Future<User> fetchUserProfile(int userId) async {
    final url = Uri.parse('${Config.apiUrl}/users/$userId');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return User.fromJson(data);
    } else {
      throw Exception('Failed to load profile');
    }
  }

  Future<void> _refreshUserProfile() async {
    setState(() {
      _userFuture = fetchUserProfile(widget.userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<User>(
        future: _userFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          final user = snapshot.data!;
          return RefreshIndicator(
            onRefresh: _refreshUserProfile,
            child: Container(
              decoration: const BoxDecoration(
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
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.transparent,
                      title: const Text(
                        'Profile',
                      ),
                      floating: true,
                      actions: [
                        IconButton(
                          icon: const Icon(LucideIcons.logOut),
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const LoginPage()),
                            );
                          },
                        ),
                      ],
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(AppTheme.mediumSpacing),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 30),
                            _buildProfileHeader(user),
                            const SizedBox(height: AppTheme.largeSpacing),
                            _buildProfileSection('Personal Information', () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      UserProfilePage(userId: widget.userId),
                                ),
                              );
                            }),
                            _buildProfileSection('Address', () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        AddressPage(userId: widget.userId)),
                              );
                            }),
                            _buildProfileSection('Notifications', () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const NotificationsPage()),
                              );
                            }),
                            _buildProfileSection('Help & Support', () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const HelpSupportPage()),
                              );
                            }),
                            const SizedBox(height: AppTheme.largeSpacing),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileHeader(User user) {
    return Row(
      children: [
        CircleAvatar(
          radius: 50,
          backgroundColor: AppTheme.secondaryColor,
          foregroundImage: user.imageUrl != null
              ? NetworkImage('${Config.apiUrl}/${user.imageUrl!}')
              : const AssetImage('assets/images/user.jpeg') as ImageProvider,
          child: user.imageUrl == null
              ? const Icon(LucideIcons.user,
                  size: 50, color: AppTheme.primaryColor)
              : null,
        ),
        const SizedBox(width: AppTheme.mediumSpacing),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(user.name,
                  style: AppTheme.textTheme.headlineSmall
                      ?.copyWith(color: Colors.white)),
              const SizedBox(height: AppTheme.smallSpacing),
              Text(user.email,
                  style: AppTheme.textTheme.bodyMedium
                      ?.copyWith(color: Colors.white.withOpacity(0.7))),
              const SizedBox(height: AppTheme.smallSpacing),
              Text(user.phone ?? 'Phone not available',
                  style: AppTheme.textTheme.bodyMedium
                      ?.copyWith(color: Colors.white.withOpacity(0.7))),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProfileSection(String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.mediumSpacing),
      child: PremiumCard(
        child: ListTile(
          title: Text(title,
              style: AppTheme.textTheme.titleMedium
                  ?.copyWith(color: AppTheme.primaryColor)),
          trailing: const Icon(LucideIcons.chevronRight,
              color: AppTheme.primaryColor),
          onTap: onTap,
        ),
      ),
    );
  }
}
