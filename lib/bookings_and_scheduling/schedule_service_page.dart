import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:jugad_junction/payments_and_orders/payment_confirmation_page.dart';
import 'package:jugad_junction/theme/theme.dart';
import 'package:jugad_junction/user_section/address_page.dart';
import 'package:lucide_icons/lucide_icons.dart';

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

  List<dynamic> availableSchedules = [];
  List<dynamic> providerBookings = [];
  bool isLoading = false;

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
      _fetchProviderBookings(),
      _fetchAddresses()
    ]);

    setState(() {
      isLoading = false;
    });
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  Future<void> _fetchAvailableSchedules() async {
    try {
      final response = await http.get(Uri.parse(
          '${Config.apiUrl}/schedules?providerId=${widget.providerId}&date=${_formatDate(selectedDate)}'));

      if (response.statusCode == 200) {
        setState(() {
          availableSchedules = json.decode(response.body);
        });
      } else {
        throw Exception('Failed to load schedules');
      }
    } catch (e) {
      print("Error fetching schedules: $e");
    }
  }

  Future<void> _fetchProviderBookings() async {
    try {
      final response = await http.get(Uri.parse(
          '${Config.apiUrl}/bookings?providerId=${widget.providerId}'));

      if (response.statusCode == 200) {
        setState(() {
          providerBookings = json.decode(response.body);
        });
      } else {
        throw Exception('Failed to load bookings');
      }
    } catch (e) {
      print("Error fetching bookings: $e");
    }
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
      } else {
        _showErrorSnackBar('Failed to load addresses: ${response.statusCode}');
      }
    } catch (e) {
      _showErrorSnackBar('Error fetching addresses: $e');
    }
  }

  Future<void> _createBooking() async {
    if (selectedAddressId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please select an address to proceed.')));
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('${Config.apiUrl}/bookings'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'userId': widget.userId,
          'serviceId': widget.serviceId,
          'providerId': widget.providerId,
          'addressId': selectedAddressId,
          'bookingDate':
              "${_formatDate(selectedDate)} ${selectedTime!.format(context)}",
          'status': 'confirmed',
          'totalPrice': 1000,
        }),
      );

      if (response.statusCode == 201) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PaymentConfirmationPage(
              serviceId: widget.serviceId,
              userId: widget.userId,
              providerId: widget.providerId,
              date: _formatDate(selectedDate),
              time: selectedTime!.format(context),
            ),
          ),
        );
      } else {
        throw Exception('Failed to create booking');
      }
    } catch (e) {
      print("Error creating booking: $e");
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Failed to create booking. Please try again.')));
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
                    ? Center(child: CircularProgressIndicator())
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(AppTheme.mediumSpacing),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Booking Service',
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
        color: Color(0xFF2563EB),
        child: PremiumButton(
          text: 'Proceed to Payment',
          onPressed: selectedTime != null && selectedAddressId != null
              ? _createBooking
              : () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text("Please select time and address.")));
                },
        ),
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
                    DropdownMenuItem<int?>(
                        value: null, child: Text('Select an address')),
                    ...addresses.map((address) {
                      return DropdownMenuItem<int?>(
                          value: address.addressId,
                          child: Text('${address.street}, ${address.city}'));
                    }).toList(),
                  ],
                  onChanged: (value) {
                    setState(() {
                      selectedAddressId = value;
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
                Text(
                  'No addresses found. Please add an address to proceed.',
                  style: AppTheme.textTheme.bodyLarge
                      ?.copyWith(color: Colors.black54),
                ),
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

  String _formatDate(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  Widget _buildDatePicker() {
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Date',
            style:
                AppTheme.textTheme.titleLarge?.copyWith(color: Colors.black87),
          ),
          const SizedBox(height: AppTheme.smallSpacing),
          InkWell(
            onTap: () async {
              final DateTime? picked = await showDatePicker(
                context: context,
                initialDate: selectedDate,
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 30)),
              );
              if (picked != null && picked != selectedDate) {
                setState(() {
                  selectedDate = picked;
                  _fetchData();
                });
              }
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                    '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                    style: AppTheme.textTheme.titleMedium),
                const Icon(LucideIcons.calendar, color: AppTheme.primaryColor),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimePicker() {
    List<TimeOfDay> timeSlots =
        List.generate(13, (index) => TimeOfDay(hour: 9 + index, minute: 0));

    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Select Time',
              style: AppTheme.textTheme.titleLarge
                  ?.copyWith(color: Colors.black87)),
          const SizedBox(height: AppTheme.smallSpacing),
          Wrap(
            spacing: 8.0,
            runSpacing: 8.0,
            children: timeSlots.map((slotTime) {
              return Padding(
                padding: const EdgeInsets.all(4.0),
                child: ChoiceChip(
                  label: Text(slotTime.format(context),
                      style: TextStyle(
                          color: _isSlotAvailable(slotTime)
                              ? Colors.white
                              : Colors.black)),
                  selected: selectedTime == slotTime,
                  onSelected: (isSelected) {
                    setState(() {
                      selectedTime = isSelected ? slotTime : null;
                    });
                  },
                  selectedColor: _isSlotAvailable(slotTime)
                      ? AppTheme.primaryColor
                      : Colors.grey.shade400,
                  disabledColor: Colors.grey.shade300,
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0)),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  bool _isSlotAvailable(TimeOfDay slotTime) {
    final formattedSlotTime = _formatTime(slotTime);

    return availableSchedules.any((schedule) {
      String? status = schedule['status'];
      String? availableDate = schedule['availableDate'];
      String? startTime = schedule['startTime'];

      if (status == null || availableDate == null || startTime == null) {
        print("Found null or empty field: $schedule");
        return false;
      }

      DateTime scheduleTime = DateTime.parse("$availableDate $startTime");
      TimeOfDay availableTime = TimeOfDay.fromDateTime(scheduleTime);

      bool isSlotAvailable = status == 'available' &&
          formattedSlotTime == _formatTime(availableTime) &&
          !providerBookings.any((booking) {
            String? bookingDateStr = booking['bookingDate'];
            String? bookingStartTimeStr = booking['startTime'];

            if (bookingDateStr == null || bookingStartTimeStr == null) {
              print("Found null or empty field in booking: $booking");
              return false;
            }

            DateTime bookingDate = DateTime.parse(bookingDateStr);
            DateTime bookingStartTime = DateTime.parse(bookingStartTimeStr);

            return bookingDate.isAtSameMomentAs(selectedDate) &&
                _formatTime(availableTime) ==
                    _formatTime(TimeOfDay.fromDateTime(bookingStartTime));
          });

      return isSlotAvailable;
    });
  }

  String _formatTime(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}
