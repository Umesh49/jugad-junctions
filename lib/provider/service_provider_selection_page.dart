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

  Future<void> fetchServiceProviders() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      // Fetch service providers data
      final response = await http.get(Uri.parse(
          '${Config.apiUrl}/service_providers?serviceId=${widget.serviceId}'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as List;

        // Log the data to ensure the response structure is correct
        print('Response data: $data');

        setState(() {
          providers = data.map((json) {
            // Ensure that your API response contains the necessary fields
            return ServiceProvider.fromJson(json);
          }).toList();
        });
      } else {
        // Log response error message
        print(
            'Failed to load providers, status: ${response.statusCode}, body: ${response.body}');

        setState(() {
          errorMessage = 'Failed to load providers. Please try again later.';
        });
      }
    } catch (e) {
      // Log the actual error
      print('Error fetching providers: $e');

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
              red: AppTheme.primaryColor.r,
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
              '₹${provider.price ?? 0}/hr', // Changed to ₹ symbol
              style: AppTheme.textTheme.titleMedium
                  ?.copyWith(color: AppTheme.secondaryColor),
            ),
          ));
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
