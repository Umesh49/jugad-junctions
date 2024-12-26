import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../components/edit_text_field.dart';
import '../config.dart';
import '../models/Address.dart';
import '../theme/theme.dart';

class AddressPage extends StatefulWidget {
  final int userId;
  const AddressPage({Key? key, required this.userId}) : super(key: key);

  @override
  _AddressPageState createState() => _AddressPageState();
}

class _AddressPageState extends State<AddressPage> {
  List<Address> addresses = [];
  bool isLoading = false;

  String get apiUrl => '${Config.apiUrl}/users/${widget.userId}/addresses';

  @override
  void initState() {
    super.initState();
    _fetchAddresses();
  }

  // General function for showing SnackBars
  void _showSnackBar(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: backgroundColor,
    ));
  }

  // Fetch addresses with centralized error handling
  Future<void> _fetchAddresses() async {
    setState(() => isLoading = true);
    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['addresses'];
        setState(() {
          addresses = data.map((item) => Address.fromJson(item)).toList();
        });
      } else {
        _showSnackBar(
            'Failed to load addresses: ${response.statusCode}', Colors.red);
      }
    } catch (e) {
      _showSnackBar('Error fetching addresses: $e', Colors.red);
    } finally {
      setState(() => isLoading = false);
    }
  }

  // API call function for adding, editing, or deleting addresses
  Future<void> _handleApiRequest(String method, Address address,
      [int? addressId]) async {
    final url = addressId == null ? apiUrl : '$apiUrl/$addressId';
    final Map<String, dynamic> body = {
      'street': address.street,
      'city': address.city,
      'state': address.state,
      'postalCode': address.postalCode,
      'country': address.country,
    };

    try {
      final response = await (method == 'POST'
          ? http.post(Uri.parse(url),
              headers: {"Content-Type": "application/json"},
              body: json.encode(body))
          : method == 'PUT'
              ? http.put(Uri.parse(url),
                  headers: {"Content-Type": "application/json"},
                  body: json.encode(body))
              : http.delete(Uri.parse(url),
                  headers: {"Content-Type": "application/json"}));

      if (response.statusCode == 200 || response.statusCode == 201) {
        _showSnackBar('Operation successful', Colors.green);
        _fetchAddresses();
      } else {
        _showSnackBar(
            'Failed to ${method == 'POST' ? 'add' : method == 'PUT' ? 'update' : 'delete'} address',
            Colors.red);
      }
    } catch (e) {
      _showSnackBar('Error performing action: $e', Colors.red);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        foregroundColor: Colors.white,
        title: const Text('Manage Addresses'),
        backgroundColor: AppTheme.primaryColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AddressDialog(
                    onSave: (address) => _handleApiRequest('POST', address)),
              );
            },
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : addresses.isEmpty
              ? const Center(child: Text('No addresses found'))
              : ListView.builder(
                  itemCount: addresses.length,
                  itemBuilder: (context, index) {
                    final address = addresses[index];
                    return Card(
                      margin: const EdgeInsets.all(8.0),
                      child: ListTile(
                        title: Text(address.street,
                            style: TextStyle(color: AppTheme.textColor)),
                        subtitle: Text(
                          '${address.city}, ${address.state}\n${address.postalCode}, ${address.country}',
                          style: TextStyle(
                            color: AppTheme.textColor.withValues(
                                alpha: (AppTheme.textColor.a * 0.7).toDouble()),
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(Icons.edit,
                                  color: AppTheme.primaryColor),
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AddressDialog(
                                    address: address,
                                    onSave: (updatedAddress) =>
                                        _handleApiRequest('PUT', updatedAddress,
                                            address.addressId),
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              icon: Icon(Icons.delete,
                                  color: AppTheme.primaryColor),
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Delete Address'),
                                    content: const Text(
                                        'Are you sure you want to delete this address?'),
                                    actions: [
                                      TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context),
                                          child: const Text('Cancel')),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(context);
                                          _handleApiRequest('DELETE', address,
                                              address.addressId);
                                        },
                                        child: const Text('Delete'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

class AddressDialog extends StatefulWidget {
  final Address? address;
  final void Function(Address) onSave;

  const AddressDialog({Key? key, this.address, required this.onSave})
      : super(key: key);

  @override
  _AddressDialogState createState() => _AddressDialogState();
}

class _AddressDialogState extends State<AddressDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _streetController;
  late TextEditingController _cityController;
  late TextEditingController _stateController;
  late TextEditingController _postalCodeController;
  late TextEditingController _countryController;

  @override
  void initState() {
    super.initState();
    _streetController =
        TextEditingController(text: widget.address?.street ?? '');
    _cityController = TextEditingController(text: widget.address?.city ?? '');
    _stateController = TextEditingController(text: widget.address?.state ?? '');
    _postalCodeController =
        TextEditingController(text: widget.address?.postalCode ?? '');
    _countryController =
        TextEditingController(text: widget.address?.country ?? '');
  }

  @override
  void dispose() {
    _streetController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _postalCodeController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  String? _validateField(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  void _handleSubmit() {
    if (_formKey.currentState?.validate() ?? false) {
      final newAddress = Address(
        addressId: widget.address?.addressId,
        street: _streetController.text.trim(),
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
        postalCode: _postalCodeController.text.trim(),
        country: _countryController.text.trim(),
      );
      widget.onSave(newAddress);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(16),
        constraints: const BoxConstraints(maxWidth: 400),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.address == null ? 'Add New Address' : 'Edit Address',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppTheme.textColor,
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                EditTextField(
                  label: 'Street',
                  hint: 'Enter street address',
                  controller: _streetController,
                  validator: (value) => _validateField(value, 'Street'),
                  prefixIcon: const Icon(Icons.home),
                  keyboardType: TextInputType.streetAddress,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                EditTextField(
                  label: 'City',
                  hint: 'Enter city',
                  controller: _cityController,
                  validator: (value) => _validateField(value, 'City'),
                  prefixIcon: const Icon(Icons.location_city),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                EditTextField(
                  label: 'State',
                  hint: 'Enter state',
                  controller: _stateController,
                  validator: (value) => _validateField(value, 'State'),
                  prefixIcon: const Icon(Icons.map),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                EditTextField(
                  label: 'Postal Code',
                  hint: 'Enter postal code',
                  controller: _postalCodeController,
                  validator: (value) => _validateField(value, 'Postal code'),
                  prefixIcon: const Icon(Icons.pin),
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                EditTextField(
                  label: 'Country',
                  hint: 'Enter country',
                  controller: _countryController,
                  validator: (value) => _validateField(value, 'Country'),
                  prefixIcon: const Icon(Icons.flag),
                  textInputAction: TextInputAction.done,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    backgroundColor: AppTheme.primaryColor,
                  ),
                  child: Text(
                      widget.address == null ? 'Add Address' : 'Save Changes'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
