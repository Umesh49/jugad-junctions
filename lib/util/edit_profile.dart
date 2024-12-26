import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:jugad_junction/theme/theme.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../components/glassmorphic_container.dart';
import '../components/premium_button.dart';
import '../components/premium_card.dart';
import '../config.dart';
import '../models/User.dart';

class EditProfilePage extends StatefulWidget {
  final int userId;
  const EditProfilePage({super.key, required this.userId});

  @override
  _EditProfilePageState createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late String name, email, phone, imageUrl;
  late User user;
  late bool isImageUpdated;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    isImageUpdated = false;
    _fetchUserProfile();
  }

  Future<void> _fetchUserProfile() async {
    final response =
        await http.get(Uri.parse('${Config.apiUrl}/users/${widget.userId}'));
    if (response.statusCode == 200) {
      final userJson = json.decode(response.body);
      setState(() {
        user = User.fromJson(userJson);
        name = user.name;
        email = user.email;
        phone = user.phone ?? '';
        imageUrl = user.imageUrl ?? '';
      });
    } else {}
  }

  Future<void> _updateProfile() async {
    final response = await http.put(
      Uri.parse('${Config.apiUrl}/users/${widget.userId}'),
      body: json.encode({
        'name': name,
        'email': email,
        'phone': phone,
        'imageUrl': imageUrl,
      }),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      Navigator.pop(context); // Go back to the previous page after update
    } else {
      // Handle error (could show an error message)
    }
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        imageUrl = pickedFile.path;
        isImageUpdated = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GlassmorphicContainer(
        width: double.infinity,
        height: MediaQuery.of(context).size.height,
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.mediumSpacing),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppTheme.largeSpacing),
                  _buildHeader(),
                  const SizedBox(height: AppTheme.largeSpacing),
                  _buildEditProfileForm(),
                  const SizedBox(height: AppTheme.largeSpacing),
                  _buildFooter(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Edit Profile',
          style: AppTheme.textTheme.displaySmall?.copyWith(color: Colors.white),
        ),
        const SizedBox(height: AppTheme.smallSpacing),
        Text(
          'Update your details',
          style: AppTheme.textTheme.titleMedium
              ?.copyWith(color: Colors.white.withOpacity(0.7)),
        ),
      ],
    );
  }

  Widget _buildEditProfileForm() {
    return PremiumCard(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: GestureDetector(
                onTap: _pickImage,
                child: CircleAvatar(
                  radius: 50,
                  backgroundImage:
                      imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
                  child: imageUrl.isEmpty
                      ? const Icon(LucideIcons.camera, color: Colors.white)
                      : null,
                ),
              ),
            ),
            const SizedBox(height: AppTheme.mediumSpacing),
            Text(
              name,
              style:
                  AppTheme.textTheme.titleLarge?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: AppTheme.mediumSpacing),
            _buildEditableField(
              label: 'Phone Number',
              hint: 'Enter your phone number',
              prefixIcon:
                  const Icon(LucideIcons.phone, color: AppTheme.primaryColor),
              initialValue: phone,
              onChanged: (value) => phone = value,
            ),
            const SizedBox(height: AppTheme.mediumSpacing),
            _buildEditableField(
              label: 'Email',
              hint: 'Enter your email',
              prefixIcon:
                  const Icon(LucideIcons.mail, color: AppTheme.primaryColor),
              initialValue: email,
              onChanged: (value) => email = value,
            ),
            const SizedBox(height: AppTheme.largeSpacing),
            PremiumButton(
              text: 'SAVE CHANGES',
              onPressed: () {
                if (_formKey.currentState?.validate() ?? false) {
                  _updateProfile();
                }
              },
            ),
            const SizedBox(height: AppTheme.mediumSpacing),
          ],
        ),
      ),
    );
  }

  Widget _buildEditableField({
    required String label,
    required String hint,
    required Icon prefixIcon,
    required String initialValue,
    required ValueChanged<String> onChanged,
  }) {
    return TextFormField(
      initialValue: initialValue,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: prefixIcon,
        filled: true,
        fillColor: AppTheme.inputDecorationTheme.fillColor,
        border: AppTheme.inputDecorationTheme.border,
        enabledBorder: AppTheme.inputDecorationTheme.enabledBorder,
        focusedBorder: AppTheme.inputDecorationTheme.focusedBorder,
      ),
      style: AppTheme.textTheme.bodyLarge,
      onChanged: onChanged,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'This field is required';
        }
        return null;
      },
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Don't want to edit? ",
          style: AppTheme.textTheme.bodyMedium?.copyWith(color: Colors.white),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Text(
            'Cancel',
            style: AppTheme.textTheme.bodyMedium
                ?.copyWith(color: AppTheme.secondaryColor),
          ),
        ),
      ],
    );
  }
}
