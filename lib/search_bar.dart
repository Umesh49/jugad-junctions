import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:lucide_icons/lucide_icons.dart';

import 'config.dart'; // Make sure to import your config file for API URL

class ServiceSearch extends SearchDelegate<String> {
  final List<String> services = [
    'House Cleaning',
    'Plumbing Repair',
    'Electrical Work',
    'Painting',
    'Carpentry',
    'Gardening',
    'Appliance Repair',
    'Pest Control',
  ];

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(LucideIcons.x),
        onPressed: () {
          query = '';
        },
      )
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(LucideIcons.arrowLeft),
      onPressed: () {
        close(context, '');
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final results = services
        .where((service) => service.toLowerCase().contains(query.toLowerCase()))
        .toList();
    return _buildSearchResults(results, context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final suggestions = services
        .where((service) => service.toLowerCase().contains(query.toLowerCase()))
        .toList();
    return _buildSearchResults(suggestions, context);
  }

  // Fetch service details from API
  Future<Map<String, dynamic>> fetchServiceDetails(String serviceName) async {
    try {
      final response =
          await http.get(Uri.parse('${Config.apiUrl}/services/$serviceName'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load service details');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Widget _buildSearchResults(List<String> results, BuildContext context) {
    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        return ListTile(
          title: Text(results[index]),
          onTap: () async {
            // Fetch details of the selected service
            final serviceDetails = await fetchServiceDetails(results[index]);

            // Navigate to service details page with the fetched data
            Navigator.pushNamed(
              context,
              '/service_details',
              arguments: serviceDetails,
            );
          },
        );
      },
    );
  }
}
