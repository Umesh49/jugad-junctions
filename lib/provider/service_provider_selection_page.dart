import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:jugad_junction/components/premium_card.dart';
import 'package:jugad_junction/provider/service_provider_profile_page.dart';
import 'package:jugad_junction/theme/theme.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../bookings_and_scheduling/schedule_service_page.dart';
import '../components/premium_button.dart';
import '../config.dart';
import '../models/ServiceProvider.dart';

class ServiceProviderSelectionPage extends StatefulWidget {
  final int serviceId;
  final int userId;

  const ServiceProviderSelectionPage({
    Key? key,
    required this.serviceId,
    required this.userId,
  }) : super(key: key);

  @override
  State<ServiceProviderSelectionPage> createState() =>
      _ServiceProviderSelectionPageState();
}

class _ServiceProviderSelectionPageState
    extends State<ServiceProviderSelectionPage> {
  List<ServiceProvider> providers = [];
  ServiceProvider? selectedProvider;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchServiceProviders();
  }

  Future<Map<String, dynamic>> _fetchProviderDetails(int providerId) async {
    final response = await http.get(
      Uri.parse('${Config.apiUrl}/service_providers/$providerId'),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to fetch provider details');
    }
  }

  Future<void> fetchServiceProviders() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      // Fetch the service providers data
      final response = await http.get(Uri.parse(
          '${Config.apiUrl}/service_providers?serviceId=${widget.serviceId}'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as List;
        setState(() {
          providers =
              data.map((json) => ServiceProvider.fromJson(json)).toList();
        });

        // Fetch ratings/reviews
        final ratingsResponse = await http.get(Uri.parse(
            '${Config.apiUrl}/provider_ratings?serviceId=${widget.serviceId}'));

        if (ratingsResponse.statusCode == 200) {
          final ratingsData = json.decode(ratingsResponse.body) as List;

          // Map ratings/reviews to providers
          for (var i = 0; i < providers.length; i++) {
            final ratingData = ratingsData.firstWhere(
              (rating) => rating['providerId'] == providers[i].providerId,
              orElse: () => {},
            );

            if (ratingData.isNotEmpty) {
              setState(() {
                providers[i].averageRating =
                    ratingData['averageRating']?.toDouble();
                providers[i].reviewCount = ratingData['totalReviews'];
              });
            }
          }
        }
      } else {
        setState(() {
          errorMessage = 'Failed to load providers. Please try again later.';
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'An error occurred: $e';
      });
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.primaryColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Service Providers',
          style: AppTheme.textTheme.titleLarge?.copyWith(color: Colors.white),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? _buildErrorMessage()
              : providers.isEmpty
                  ? const Center(
                      child: Text('No providers available for this service.'),
                    )
                  : _buildProviderList(),
      bottomNavigationBar: _buildFixedButton(),
    );
  }

  Widget _buildErrorMessage() => Center(
        child: Text(
          errorMessage!,
          style: AppTheme.textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
      );

  Widget _buildProviderList() => ListView.builder(
        padding: const EdgeInsets.all(AppTheme.mediumSpacing),
        itemCount: providers.length,
        itemBuilder: (context, index) =>
            _buildProviderCard(context, providers[index]),
      );

  Widget _buildFixedButton() => Container(
        padding: const EdgeInsets.all(AppTheme.mediumSpacing),
        decoration: BoxDecoration(
          color: Colors.transparent,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                red: Colors.black.r,
                green: Colors.black.g,
                blue: Colors.black.b,
                alpha: (Colors.black.a * 0.1),
              ),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: PremiumButton(
          text: 'Schedule Service',
          onPressed: selectedProvider != null
              ? () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ScheduleServicePage(
                        serviceId: widget.serviceId,
                        userId: widget.userId,
                        providerId: selectedProvider!.providerId!,
                      ),
                    ),
                  )
              : () {}, // No-op when no provider is selected
        ),
      );

  Widget _buildProviderTile(ServiceProvider provider, bool isSelected) =>
      ListTile(
        leading: CircleAvatar(
          backgroundColor: AppTheme.primaryColor.withValues(
            red: AppTheme.primaryColor.a,
            green: AppTheme.primaryColor.g,
            blue: AppTheme.primaryColor.b,
            alpha: (AppTheme.primaryColor.a * 0.1),
          ),
          child: Text(
            provider.name[0],
            style: const TextStyle(color: AppTheme.primaryColor),
          ),
        ),
        title: Text(
          provider.name,
          style: AppTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(LucideIcons.star, color: Colors.amber, size: 16),
                const SizedBox(width: 4),
                Text(
                  '${provider.averageRating?.toStringAsFixed(1) ?? 'No rating'} (${provider.reviewCount ?? 0} reviews)',
                  style: AppTheme.textTheme.bodyMedium,
                ),
              ],
            ),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(
              vertical: 4, horizontal: AppTheme.smallSpacing),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: isSelected
                ? AppTheme.primaryColor.withValues(
                    red: AppTheme.primaryColor.r,
                    green: AppTheme.primaryColor.g,
                    blue: AppTheme.primaryColor.b,
                    alpha: (AppTheme.primaryColor.a * 0.2),
                  )
                : Colors.transparent,
          ),
          child: Text(
            '\$${provider.price ?? 0}/hr',
            style: AppTheme.textTheme.titleMedium
                ?.copyWith(color: AppTheme.secondaryColor),
          ),
        ),
      );

  Widget _buildRatingInfo(double rating, int reviewCount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(LucideIcons.star, color: Colors.amber, size: 16),
        const SizedBox(width: 4),
        Text(
          '$rating ($reviewCount reviews)',
          style: AppTheme.textTheme.bodyMedium?.copyWith(color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildInfoChips(ServiceProvider provider) => Padding(
        padding: const EdgeInsets.all(AppTheme.smallSpacing),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildInfoChip(
                LucideIcons.award, '${provider.experience ?? 0} years exp.'),
            _buildInfoChip(LucideIcons.calendar, 'Available today'),
            _buildInfoChip(LucideIcons.phone, provider.phone ?? 'No phone'),
          ],
        ),
      );

  Widget _buildActionButtons(ServiceProvider provider, bool isSelected) =>
      Padding(
        padding: const EdgeInsets.all(AppTheme.smallSpacing),
        child: Row(
          children: [
            Expanded(
              child: PremiumButton(
                text: 'View Profile',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ServiceProviderProfilePage(
                      providerId: provider.providerId ?? 0,
                    ),
                  ),
                ),
                isOutlined: true,
              ),
            ),
            const SizedBox(width: AppTheme.smallSpacing),
            Expanded(
              child: PremiumButton(
                text: isSelected ? 'Deselect' : 'Select',
                onPressed: () {
                  setState(() {
                    selectedProvider = isSelected ? null : provider;
                  });
                },
              ),
            ),
          ],
        ),
      );

  Widget _buildProviderCard(BuildContext context, ServiceProvider provider) {
    bool isSelected = selectedProvider?.providerId == provider.providerId;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.mediumSpacing),
      child: PremiumCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProviderTile(provider, isSelected),
            _buildInfoChips(provider),
            _buildActionButtons(provider, isSelected),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) => Row(
        children: [
          Icon(icon, size: 16, color: AppTheme.primaryColor),
          const SizedBox(width: 4),
          Text(label, style: AppTheme.textTheme.bodySmall),
        ],
      );
}
