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

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _fetchAddresses() async {
    setState(() => isLoading = true);
    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        setState(() {
          addresses = (data['addresses'] as List)
              .map((item) => Address.fromJson(item))
              .toList();
        });
      } else if (response.statusCode == 404) {
        setState(() => addresses = []);
      } else {
        _showErrorSnackBar('Failed to load addresses: ${response.statusCode}');
      }
    } catch (e) {
      _showErrorSnackBar('Error fetching addresses: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _addAddress(Address newAddress) async {
    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          'street': newAddress.street,
          'city': newAddress.city,
          'state': newAddress.state,
          'postalCode': newAddress.postalCode,
          'country': newAddress.country,
        }),
      );

      if (response.statusCode == 201) {
        _showSuccessSnackBar('Address added successfully');
        _fetchAddresses();
      } else {
        _showErrorSnackBar('Failed to add address: ${response.statusCode}');
      }
    } catch (e) {
      _showErrorSnackBar('Error adding address: $e');
    }
  }

  Future<void> _editAddress(Address updatedAddress) async {
    final String editUrl = '$apiUrl/${updatedAddress.addressId}';

    try {
      final response = await http.put(
        Uri.parse(editUrl),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          'street': updatedAddress.street,
          'city': updatedAddress.city,
          'state': updatedAddress.state,
          'postalCode': updatedAddress.postalCode,
          'country': updatedAddress.country,
        }),
      );

      if (response.statusCode == 200) {
        _showSuccessSnackBar('Address updated successfully');
        _fetchAddresses();
      } else {
        _showErrorSnackBar('Failed to update address: ${response.statusCode}');
      }
    } catch (e) {
      _showErrorSnackBar('Error editing address: $e');
    }
  }

  Future<void> _deleteAddress(int addressId) async {
    final String deleteUrl = '$apiUrl/$addressId';

    try {
      final response = await http.delete(
        Uri.parse(deleteUrl),
        headers: {"Content-Type": "application/json"},
      );

      if (response.statusCode == 200) {
        _showSuccessSnackBar('Address deleted successfully');
        setState(() {
          addresses.removeWhere((address) => address.addressId == addressId);
        });
      } else {
        _showErrorSnackBar('Failed to delete address: ${response.statusCode}');
      }
    } catch (e) {
      _showErrorSnackBar('Error deleting address: $e');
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
                builder: (context) => AddressDialog(onSave: _addAddress),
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
                        title: Text(
                          address.street,
                          style: TextStyle(color: AppTheme.textColor),
                        ),
                        subtitle: Text(
                          '${address.city}, ${address.state}\n${address.postalCode}, ${address.country}',
                          style: TextStyle(
                              color: AppTheme.textColor.withOpacity(0.7)),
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
                                    onSave: _editAddress,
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
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text('Cancel'),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(context);
                                          _deleteAddress(address.addressId!);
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

  const AddressDialog({
    Key? key,
    this.address,
    required this.onSave,
  }) : super(key: key);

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
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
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
                  onFieldSubmitted: (_) => _handleSubmit(),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(
                        'Cancel',
                        style: TextStyle(color: AppTheme.textColor),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _handleSubmit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                      child: Text(widget.address == null ? 'Add' : 'Save'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
