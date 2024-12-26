import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:jugad_junction/provider/service_provider_selection_page.dart';

import 'config.dart';
import 'models/Service.dart';

class ServiceDetailsPage extends StatefulWidget {
  final int serviceId;
  final int userId;

  const ServiceDetailsPage({
    Key? key,
    required this.serviceId,
    required this.userId,
  }) : super(key: key);

  @override
  _ServiceDetailsPageState createState() => _ServiceDetailsPageState();
}

class _ServiceDetailsPageState extends State<ServiceDetailsPage> {
  late Future<Service> _serviceFuture;

  @override
  void initState() {
    super.initState();
    _serviceFuture = fetchServiceDetails();
  }

  Future<Service> fetchServiceDetails() async {
    try {
      debugPrint('Fetching service details for ID: ${widget.serviceId}');

      final serviceUrl =
          Uri.parse('${Config.apiUrl}/services/${widget.serviceId}');

      debugPrint('Service URL: $serviceUrl');

      final response = await http.get(serviceUrl);

      debugPrint('Service Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        debugPrint('Service Response Body: ${response.body}');

        final serviceData = json.decode(response.body);
        return Service.fromJson(serviceData);
      } else {
        throw Exception(
            'Failed to load service details. Status: ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      debugPrint('Error fetching service details: $e');
      debugPrint('Stack trace: $stackTrace');
      throw Exception('An error occurred while fetching service details: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        foregroundColor: Colors.white,
        title: const Text(
          'Service Details',
        ),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: FutureBuilder<Service>(
        future: _serviceFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          } else if (snapshot.hasData) {
            final service = snapshot.data!;
            return _buildServiceDetailsPage(context, service);
          } else {
            return const Center(child: Text('No data available'));
          }
        },
      ),
      bottomNavigationBar:
          _buildSelectProviderButton(context), // Corrected this line
    );
  }

  Widget _buildServiceDetailsPage(BuildContext context, Service service) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildServiceImage(service),
            const SizedBox(height: 16),
            _buildServiceDetails(service),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceImage(Service service) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        service.imageUrl ?? 'https://via.placeholder.com/400x200',
        fit: BoxFit.cover,
        height: 250,
        width: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          debugPrint('Error loading image: $error');
          return Image.asset(
            'assets/images/default.jpg',
            fit: BoxFit.cover,
            height: 250,
            width: double.infinity,
          );
        },
      ),
    );
  }

  Widget _buildServiceDetails(Service service) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          service.name,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          'Price: \$${service.price.toStringAsFixed(2)}',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          service.description ?? 'No description available.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        Text(
          'Features:',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        ...service.features.map((feature) => Padding(
              padding: const EdgeInsets.only(left: 16, top: 4),
              child: Row(
                children: [
                  Icon(Icons.check,
                      size: 16, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(child: Text(feature)),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildSelectProviderButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () {
            // Replace with correct navigation logic
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => ServiceProviderSelectionPage(
                  serviceId: widget.serviceId, // Use widget.serviceId
                  userId: widget.userId,
                ),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
          child: const Text(
            'Select Service Provider',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
