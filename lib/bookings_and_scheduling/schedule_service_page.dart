import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:jugad_junction/payments_and_orders/payment_confirmation_page.dart';
import 'package:jugad_junction/theme/theme.dart';
import 'package:jugad_junction/user_section/address_page.dart';

import '../components/premium_button.dart';
import '../components/premium_card.dart';
import '../config.dart';
import '../models/Address.dart';

class ScheduleServicePage extends StatefulWidget {
  final int serviceId;
  final int userId;
  final int providerId;

  const ScheduleServicePage({
    super.key,
    required this.serviceId,
    required this.userId,
    required this.providerId,
  });

  @override
  State<ScheduleServicePage> createState() => _ScheduleServicePageState();
}

class _ScheduleServicePageState extends State<ScheduleServicePage> {
  List<Address> addresses = [];
  DateTime selectedDate = DateTime.now();
  TimeOfDay? selectedTime;
  int? selectedAddressId;
  final _formKey = GlobalKey<FormState>();

  List<bool> availableSchedules = [];
  bool isLoading = false;
  int? scheduleId;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() {
      isLoading = true;
    });

    await Future.wait([
      _fetchAvailableSchedules(),
      _fetchAddresses(),
    ]);

    setState(() {
      isLoading = false;
    });
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  Future<void> _fetchAddresses() async {
    try {
      final response = await http
          .get(Uri.parse('${Config.apiUrl}/users/${widget.userId}/addresses'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        setState(() {
          addresses = (data['addresses'] as List)
              .map((item) => Address.fromJson(item))
              .toList();
        });
        print('Fetched addresses: $addresses');
      } else {
        _showErrorSnackBar('Failed to load addresses: ${response.statusCode}');
      }
    } catch (e) {
      _showErrorSnackBar('Error fetching addresses: $e');
      print('Error fetching addresses: $e');
    }
  }

  Future<void> _fetchAvailableSchedules() async {
    try {
      final response = await http.get(Uri.parse(
          '${Config.apiUrl}/schedules?providerId=${widget.providerId}&date=${_formatDate(selectedDate)}'));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);

        if (data.isNotEmpty) {
          final schedule = data[0];
          setState(() {
            scheduleId = schedule['scheduleId'];
            availableSchedules = List<bool>.from(schedule['slots']);
          });
          print('Fetched schedules: $availableSchedules');
        } else {
          setState(() {
            scheduleId = null;
            availableSchedules = List.filled(12, false);
          });
          print('No available schedules found.');
        }
      } else {
        throw Exception('Failed to load schedules');
      }
    } catch (e) {
      _showErrorSnackBar('Error fetching schedules: $e');
      print('Error fetching schedules: $e');
    }
  }

  Future<void> _createSchedule() async {
    print('Debug values:');
    print('Selected Address ID: $selectedAddressId');
    print('Selected Time: $selectedTime');
    print('Schedule ID: $scheduleId');
    print('Selected Date: $selectedDate');

    if (selectedAddressId == null) {
      _showErrorSnackBar('Please select an address');
      return;
    }

    if (selectedTime == null) {
      _showErrorSnackBar('Please select a time slot');
      return;
    }

    if (scheduleId == null) {
      _showErrorSnackBar('No schedule available for selected date');
      return;
    }

    final slotIndex = selectedTime!.hour - 9;

    if (slotIndex < 0 || slotIndex >= availableSchedules.length) {
      _showErrorSnackBar('Invalid time slot selected');
      return;
    }

    if (availableSchedules[slotIndex]) {
      _showErrorSnackBar(
          'This time slot is already booked. Please select another slot.');
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('${Config.apiUrl}/book-slot'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'scheduleId': scheduleId,
          'slotIndex': slotIndex,
        }),
      );

      print('Schedule response status: ${response.statusCode}');
      print('Schedule response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);

        // Handle null values and update slots safely
        final updatedSlots = responseData['updatedSlots'];
        if (updatedSlots != null) {
          setState(() {
            availableSchedules = List<bool>.from(updatedSlots);
          });
        }

        // Ensure data passed to the PaymentConfirmationPage is non-null
        if (selectedAddressId != null && scheduleId != null) {
          print('Navigating to PaymentConfirmationPage with values: '
              'AddressId: $selectedAddressId, ScheduleId: $scheduleId');
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PaymentConfirmationPage(
                serviceId: widget.serviceId,
                userId: widget.userId,
                providerId: widget.providerId,
                date: _formatDate(selectedDate),
                time: selectedTime!.format(context),
                addressId: selectedAddressId!,
                scheduleId: scheduleId!,
              ),
            ),
          );
        } else {
          _showErrorSnackBar('Error: Missing address or schedule details.');
        }
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to create schedule');
      }
    } catch (e) {
      _showErrorSnackBar('Error creating schedule: ${e.toString()}');
      print('Error creating schedule: ${e.toString()}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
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
              const SliverAppBar(
                foregroundColor: Colors.white,
                backgroundColor: Colors.transparent,
                title: Text('Schedule Service'),
                floating: true,
                elevation: 4,
              ),
              SliverToBoxAdapter(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(AppTheme.mediumSpacing),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Schedule Service',
                                style: AppTheme.textTheme.headlineSmall
                                    ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: AppTheme.mediumSpacing),
                              _buildDatePicker(),
                              const SizedBox(height: AppTheme.mediumSpacing),
                              _buildTimePicker(),
                              const SizedBox(height: AppTheme.mediumSpacing),
                              _buildAddressPicker(),
                            ],
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16.0),
        color: const Color(0xFF2563EB),
        child: PremiumButton(
          text: 'Proceed to Payment',
          onPressed: (selectedTime != null &&
                  selectedAddressId != null &&
                  scheduleId != null &&
                  !isLoading)
              ? () {
                  _createSchedule();
                }
              : () {}, // Provide an empty function if the condition is not met
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  Widget _buildTimeSlotButton(int index) {
    final isBooked = availableSchedules[index];
    final isSelected = selectedTime?.hour == index + 9;
    final isAvailable = !isBooked;

    return GestureDetector(
      onTap: !isAvailable
          ? null
          : () {
              setState(() {
                selectedTime = TimeOfDay(hour: index + 9, minute: 0);
              });
            },
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: !isAvailable
              ? Colors.red.shade400 // Booked slot
              : isSelected
                  ? Colors.blue.shade600 // Selected slot
                  : Colors.green.shade400, // Available slot
          borderRadius: BorderRadius.circular(10),
          border: isSelected ? Border.all(color: Colors.white, width: 2) : null,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            "${index + 9}:00",
            style: AppTheme.textTheme.bodyMedium?.copyWith(
              color: Colors.white,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimePicker() {
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Time Slot',
            style:
                AppTheme.textTheme.titleLarge?.copyWith(color: Colors.black87),
          ),
          const SizedBox(height: AppTheme.smallSpacing),
          availableSchedules.isNotEmpty
              ? GridView.builder(
                  shrinkWrap: true,
                  physics:
                      const NeverScrollableScrollPhysics(), // Disable scrolling
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3, // Three slots per row
                    crossAxisSpacing: 5.0, // Space between columns
                    mainAxisSpacing: 5.0, // Space between rows
                    childAspectRatio: 2.5, // Adjust height-to-width ratio
                  ),
                  itemCount: availableSchedules.length,
                  itemBuilder: (context, index) {
                    return _buildTimeSlotButton(index);
                  },
                )
              : const Center(child: Text('No available time slots')),
        ],
      ),
    );
  }

  Widget _buildAddressPicker() {
    return PremiumCard(
      child: addresses.isNotEmpty
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select Address',
                  style: AppTheme.textTheme.titleLarge
                      ?.copyWith(color: Colors.black87),
                ),
                const SizedBox(height: AppTheme.smallSpacing),
                DropdownButtonFormField<int?>(
                  value: selectedAddressId,
                  items: [
                    const DropdownMenuItem<int?>(
                        value: null, child: Text('Select an address')),
                    ...addresses.map((address) {
                      return DropdownMenuItem<int?>(
                        value: address.addressId,
                        child: Text('${address.street}, ${address.city}'),
                      );
                    }).toList(),
                  ],
                  onChanged: (value) {
                    setState(() {
                      selectedAddressId = value;
                      print('Selected Address ID: $selectedAddressId');
                    });
                  },
                  decoration: const InputDecoration(
                    contentPadding:
                        EdgeInsets.symmetric(vertical: 10.0, horizontal: 12.0),
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            )
          : Column(
              children: [
                const Text(
                    'No addresses found. Please add an address to proceed.',
                    style: TextStyle(color: Colors.black54)),
                const SizedBox(height: AppTheme.mediumSpacing),
                PremiumButton(
                  text: 'Add Address',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            AddressPage(userId: widget.userId),
                      ),
                    );
                  },
                ),
              ],
            ),
    );
  }

  Widget _buildDatePicker() {
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Select Date',
              style: AppTheme.textTheme.titleLarge
                  ?.copyWith(color: Colors.black87)),
          const SizedBox(height: AppTheme.smallSpacing),
          InkWell(
            onTap: () async {
              final DateTime? picked = await showDatePicker(
                context: context,
                initialDate: selectedDate,
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              if (picked != null && picked != selectedDate) {
                setState(() {
                  selectedDate = picked;
                });
                print('Selected Date: $selectedDate');
                await _fetchAvailableSchedules(); // Fetch new schedules
              }
            },
            child: Container(
              width: double.infinity, // Full width
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
              decoration: BoxDecoration(
                color: Colors.blue.shade400,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                _formatDate(selectedDate),
                style: AppTheme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
