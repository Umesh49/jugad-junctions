import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../components/premium_card.dart';
import '../components/premium_textfield.dart';
import '../config.dart';
import '../models/User.dart';
import '../theme/theme.dart';
import 'UserProfileService.dart';

class UserProfilePage extends StatefulWidget {
  final int userId;
  const UserProfilePage({Key? key, required this.userId}) : super(key: key);

  @override
  _UserProfilePageState createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage>
    with SingleTickerProviderStateMixin {
  final _userProfileService = UserProfileService(baseUrl: Config.apiUrl);
  late User _user;
  bool _isLoading = true;
  bool _isSaving = false;
  bool _showConfirmDialog = false;

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimation();
    _loadUserData();
  }

  void _setupAnimation() {
    _animationController = AnimationController(
      vsync: this,
      duration: AppTheme.mediumAnimationDuration,
    );
    _fadeAnimation =
        Tween<double>(begin: 0.0, end: 1.0).animate(_animationController);
  }

  Future<void> _loadUserData() async {
    try {
      setState(() => _isLoading = true);
      final user = await _userProfileService.getUserById(widget.userId);
      setState(() {
        _user = user;
        _nameController.text = user.name;
        _emailController.text = user.email;
        _phoneController.text = user.phone ?? '';
        _isLoading = false;
      });
      _animationController.forward();
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorMessage('Failed to load user data: $e');
    }
  }

  Future<void> _saveUserData() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _showConfirmDialog = true);
  }

  Future<void> _handleConfirmUpdate() async {
    try {
      setState(() => _isSaving = true);

      final updatedUser = User(
        userId: _user.userId,
        name: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        imageUrl: _user.imageUrl,
      );

      await _userProfileService.updateUser(_user.userId!, updatedUser);

      setState(() {
        _user = updatedUser;
        _isSaving = false;
        _showConfirmDialog = false;
      });
      _showSuccessMessage('Profile updated successfully');
    } catch (e) {
      setState(() => _isSaving = false);
      if (e.toString().contains('401')) {
        _showErrorMessage('Unauthorized access: Please check your session.');
        print('Unauthorized access attempt: 401');
      } else {
        _showErrorMessage('Failed to update profile: $e');
        print('Error: $e');
      }
    }
  }

  Future<void> _uploadProfileImage() async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      if (image == null) return;

      setState(() => _isSaving = true);
      final imageUrl = await _userProfileService.uploadProfileImage(image);

      final updatedUser = User(
        userId: _user.userId,
        name: _user.name,
        email: _user.email,
        phone: _user.phone,
        imageUrl: imageUrl,
      );

      await _userProfileService.updateUser(_user.userId!, updatedUser);

      setState(() {
        _user = updatedUser;
        _isSaving = false;
      });
      _showSuccessMessage('Profile picture updated successfully');
    } catch (e) {
      setState(() => _isSaving = false);
      if (e.toString().contains('401')) {
        _showErrorMessage('Unauthorized access: Please check your session.');
        print('Unauthorized access attempt: 401');
      } else {
        _showErrorMessage('Failed to upload profile picture: $e');
        print('Error: $e');
      }
    }
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Stack(
      children: [
        Scaffold(
          backgroundColor: AppTheme.primaryColor,
          appBar: AppBar(
            title: Text('Profile',
                style: AppTheme.textTheme.titleLarge
                    ?.copyWith(color: Colors.white)),
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppTheme.largeSpacing),
              child: Form(
                key: _formKey,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildProfileImage(),
                      const SizedBox(height: AppTheme.largeSpacing),
                      _buildUserForm(),
                      const SizedBox(height: AppTheme.largeSpacing),
                      _buildSaveButton(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_showConfirmDialog)
          Container(
            padding: EdgeInsets.all(16.0),
            color: Colors.black54,
            child: Center(
              child: PremiumCard(
                useGlassmorphism: false,
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.largeSpacing),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Confirm Update',
                        style: AppTheme.textTheme.headlineSmall?.copyWith(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 24, // Increased font size for title
                        ),
                      ),
                      const SizedBox(height: AppTheme.mediumSpacing),
                      Text(
                        'Are you sure you want to update your profile?',
                        textAlign: TextAlign.center,
                        style: AppTheme.textTheme.bodyLarge?.copyWith(
                          color: AppTheme.secondaryColor,
                          fontSize:
                              16, // Adjusted font size for the description
                        ),
                      ),
                      const SizedBox(height: AppTheme.largeSpacing),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          OutlinedButton(
                            onPressed: () {
                              setState(() => _showConfirmDialog = false);
                            },
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24.0,
                                  vertical: 12.0), // Increased padding
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                    12.0), // Larger radius for rounded corners
                              ),
                              minimumSize:
                                  Size(140, 50), // Increased button size
                            ),
                            child: Text(
                              'Cancel',
                              style: AppTheme.textTheme.labelLarge?.copyWith(
                                fontSize:
                                    18, // Adjusted font size for the button text
                                fontWeight:
                                    FontWeight.w600, // Slightly bolder text
                              ),
                            ),
                          ),
                          ElevatedButton(
                            onPressed: _isSaving ? null : _handleConfirmUpdate,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24.0,
                                  vertical: 12.0), // Increased padding
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                    12.0), // Larger radius for rounded corners
                              ),
                              minimumSize:
                                  Size(140, 50), // Increased button size
                            ),
                            child: _isSaving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          Colors.white),
                                    ),
                                  )
                                : Text(
                                    'Confirm',
                                    style:
                                        AppTheme.textTheme.labelLarge?.copyWith(
                                      fontSize:
                                          18, // Adjusted font size for the button text
                                      fontWeight: FontWeight
                                          .w600, // Slightly bolder text
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildProfileImage() {
    return Center(
      child: Stack(
        children: [
          CircleAvatar(
            backgroundColor: Colors.white,
            radius: 60,
            foregroundImage:
                _user.imageUrl != null && _user.imageUrl!.isNotEmpty
                    ? NetworkImage('${Config.apiUrl}/${_user.imageUrl!}')
                    : const AssetImage('assets/images/default_profile.png')
                        as ImageProvider,
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: GestureDetector(
              onTap: _uploadProfileImage,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.accentColor,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  LucideIcons.camera,
                  color: Colors.white,
                  size: AppTheme.smallIconSize,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserForm() {
    return PremiumCard(
      useGlassmorphism: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Personal Details',
            style: AppTheme.textTheme.titleLarge?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: AppTheme.mediumSpacing),
          PremiumTextField(
            label: 'Name',
            controller: _nameController,
            validator: (value) {
              if (value?.isEmpty ?? true) return 'Name is required';
              return null;
            },
          ),
          const SizedBox(height: AppTheme.mediumSpacing),
          PremiumTextField(
            label: 'Email',
            controller: _emailController,
            validator: (value) {
              if (value?.isEmpty ?? true) return 'Email is required';
              if (!value!.contains('@')) return 'Invalid email format';
              return null;
            },
          ),
          const SizedBox(height: AppTheme.mediumSpacing),
          PremiumTextField(
            label: 'Phone',
            controller: _phoneController,
            validator: (value) {
              if (value?.isEmpty ?? true) return 'Phone is required';
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return Align(
      alignment: Alignment.centerRight,
      child: ElevatedButton(
        onPressed: _isSaving ? null : _saveUserData,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(
            vertical: 16,
            horizontal: 32,
          ),
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isSaving
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                ),
              )
            : Text(
                'Save Changes',
                style: AppTheme.textTheme.bodyLarge?.copyWith(
                  color: AppTheme.primaryColor,
                ),
              ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _animationController.dispose();
    super.dispose();
  }
}
