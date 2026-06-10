import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pettah_pulse/constants/colors.dart';
import 'package:pettah_pulse/providers/shop_provider.dart';
import 'package:pettah_pulse/widgets/common/custom_text_field.dart';
import 'package:pettah_pulse/widgets/common/custom_button.dart';
import 'package:pettah_pulse/services/storage_service.dart';

class ManageShopsScreen extends StatefulWidget {
  final Map<String, dynamic>? shop;
  final bool isVerified; // New parameter
  
  const ManageShopsScreen({
    super.key, 
    this.shop,
    this.isVerified = false,
  });

  @override
  State<ManageShopsScreen> createState() => _ManageShopsScreenState();
}

class _ManageShopsScreenState extends State<ManageShopsScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _addressController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _minPriceController;
  late TextEditingController _maxPriceController;
  late String _selectedCategory;
  late String _selectedShopId;
  
  bool _isLoading = false;
  File? _selectedImage;
  String? _currentImageUrl;
  bool _isImageUploading = false;
  
  Map<String, dynamic>? _selectedShopData;

  // Category list
  final List<String> _categories = const [
    'Electronics',
    'Fashion',
    'Grocery',
    'Hardware',
    'Jewelry',
    'Spices',
    'Other'
  ];

  @override
  void initState() {
    super.initState();
    
    if (widget.isVerified && widget.shop != null) {
      // Already verified from verification screen
      _selectedShopId = widget.shop!['id'];
      _selectedShopData = widget.shop;
      _initializeControllersWithShop(widget.shop!);
    } else {
      // Not verified - should not happen, but handle gracefully
      _selectedShopId = '';
      _selectedShopData = null;
      _initializeEmptyControllers();
      
      // Show message that verification is needed
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please verify your shop first'),
            backgroundColor: AppColors.warning,
          ),
        );
      });
    }
  }

  void _initializeControllersWithShop(Map<String, dynamic> shop) {
    _nameController = TextEditingController(text: shop['name'] ?? '');
    _descriptionController = TextEditingController(text: shop['description'] ?? '');
    _addressController = TextEditingController(text: shop['address'] ?? '');
    _phoneController = TextEditingController(text: shop['phone'] ?? '');
    _emailController = TextEditingController(text: shop['email'] ?? '');
    _minPriceController = TextEditingController(text: shop['minPrice']?.toString() ?? '');
    _maxPriceController = TextEditingController(text: shop['maxPrice']?.toString() ?? '');
    _selectedCategory = shop['category'] ?? 'Electronics';
    _currentImageUrl = shop['imageUrl'];
  }

  void _initializeEmptyControllers() {
    _nameController = TextEditingController();
    _descriptionController = TextEditingController();
    _addressController = TextEditingController();
    _phoneController = TextEditingController();
    _emailController = TextEditingController();
    _minPriceController = TextEditingController();
    _maxPriceController = TextEditingController();
    _selectedCategory = 'Electronics';
    _currentImageUrl = null;
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    
    if (image != null && mounted) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  Future<void> _takePhoto() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.camera);
    
    if (image != null && mounted) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  Future<String?> _uploadImage() async {
    if (_selectedImage == null) return _currentImageUrl;
    
    if (mounted) {
      setState(() {
        _isImageUploading = true;
      });
    }
    
    try {
      final storageService = StorageService();
      final imageUrl = await storageService.uploadShopImage(
        imageFile: _selectedImage!,
        shopId: _selectedShopId,
        shopName: _nameController.text.trim(),
      );
      return imageUrl;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to upload image: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return null;
    } finally {
      if (mounted) {
        setState(() {
          _isImageUploading = false;
        });
      }
    }
  }

  Future<void> _updateShop() async {
    if (_selectedShopId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No shop verified'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }
    
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      final imageUrl = await _uploadImage();
      
      final updates = {
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'address': _addressController.text.trim(),
        'phone': _phoneController.text.trim(),
        'email': _emailController.text.trim(),
        'category': _selectedCategory,
        'minPrice': double.parse(_minPriceController.text),
        'maxPrice': double.parse(_maxPriceController.text),
        'updatedAt': FieldValue.serverTimestamp(),
        if (imageUrl != null) 'imageUrl': imageUrl,
      };
      
      final shopProvider = Provider.of<ShopProvider>(context, listen: false);
      final success = await shopProvider.updateShop(_selectedShopId, updates);
      
      if (mounted) {
        setState(() => _isLoading = false);
        
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Shop updated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to update shop'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  Future<void> _deleteShop() async {
    if (_selectedShopId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No shop verified'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }
    
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Shop'),
        content: Text(
          'Are you sure you want to delete "${_nameController.text}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    
    if (shouldDelete == true) {
      setState(() => _isLoading = true);
      
      final shopProvider = Provider.of<ShopProvider>(context, listen: false);
      final success = await shopProvider.deleteShop(_selectedShopId);
      
      if (mounted) {
        setState(() => _isLoading = false);
        
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Shop deleted successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          // Go back to verification screen
          Navigator.pushReplacementNamed(context, '/shop-verification');
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to delete shop'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  void _showImageOptions() {
    if (_selectedShopId.isEmpty) return;
    
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library, color: AppColors.primary),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage();
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: AppColors.primary),
              title: const Text('Take a Photo'),
              onTap: () {
                Navigator.pop(context);
                _takePhoto();
              },
            ),
            if (_currentImageUrl != null || _selectedImage != null)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Remove Current Image', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    _selectedImage = null;
                    _currentImageUrl = null;
                  });
                },
              ),
          ],
        ),
      ),
    );
  }

  bool _isValidCategory(String category) {
    return _categories.contains(category);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isVerified && _selectedShopId.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Manage Shop'),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.security, size: 80, color: AppColors.warning),
              const SizedBox(height: 16),
              const Text(
                'Verification Required',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Please verify your shop first',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushReplacementNamed(context, '/shop-verification');
                },
                icon: const Icon(Icons.verified),
                label: const Text('Go to Verification'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ],
          ),
        ),
      );
    }
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Shop'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _selectedShopId.isEmpty ? null : _deleteShop,
            tooltip: 'Delete Shop',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Verification Success Banner
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.verified, color: Colors.green),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Shop Verified!',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                                Text(
                                  'Managing: ${_nameController.text}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Shop Image
                    GestureDetector(
                      onTap: _showImageOptions,
                      child: Container(
                        width: double.infinity,
                        height: 200,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          image: _selectedImage != null
                              ? DecorationImage(
                                  image: FileImage(_selectedImage!),
                                  fit: BoxFit.cover,
                                )
                              : (_currentImageUrl != null && _currentImageUrl!.isNotEmpty
                                  ? DecorationImage(
                                      image: NetworkImage(_currentImageUrl!),
                                      fit: BoxFit.cover,
                                    )
                                  : null),
                        ),
                        child: (_selectedImage == null && (_currentImageUrl == null || _currentImageUrl!.isEmpty))
                            ? const Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_photo_alternate, size: 50, color: AppColors.primary),
                                    SizedBox(height: 8),
                                    Text('Tap to add/change image', style: TextStyle(color: AppColors.primary)),
                                  ],
                                ),
                              )
                            : Stack(
                                children: [
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(alpha: 0.6),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: const Padding(
                                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.edit, size: 16, color: Colors.white),
                                            SizedBox(width: 4),
                                            Text('Edit', style: TextStyle(color: Colors.white, fontSize: 12)),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (_isImageUploading)
                                    const Center(child: CircularProgressIndicator()),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Shop Name
                    CustomTextField(
                      controller: _nameController,
                      labelText: 'Shop Name',
                      hintText: 'Enter shop name',
                      prefixIcon: Icons.store,
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Please enter shop name';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Category Dropdown
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.borderColor),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DropdownButtonFormField<String>(
                        value: _isValidCategory(_selectedCategory) ? _selectedCategory : _categories.first,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          labelText: 'Category',
                          prefixIcon: Icon(Icons.category),
                        ),
                        items: _categories.map((category) {
                          return DropdownMenuItem<String>(
                            value: category,
                            child: Text(category),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) setState(() => _selectedCategory = value);
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Description
                    CustomTextField(
                      controller: _descriptionController,
                      labelText: 'Description',
                      hintText: 'Describe your shop',
                      prefixIcon: Icons.description,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    
                    // Address
                    CustomTextField(
                      controller: _addressController,
                      labelText: 'Address',
                      hintText: 'Enter shop address',
                      prefixIcon: Icons.location_on,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),
                    
                    // Phone
                    CustomTextField(
                      controller: _phoneController,
                      labelText: 'Phone Number',
                      hintText: 'Enter phone number',
                      prefixIcon: Icons.phone,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    
                    // Email
                    CustomTextField(
                      controller: _emailController,
                      labelText: 'Email Address',
                      hintText: 'Enter email',
                      prefixIcon: Icons.email,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value != null && value.isNotEmpty && !value.contains('@')) {
                          return 'Enter valid email';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Price Range
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: _minPriceController,
                            labelText: 'Min Price (LKR)',
                            hintText: 'Min',
                            prefixIcon: Icons.attach_money,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomTextField(
                            controller: _maxPriceController,
                            labelText: 'Max Price (LKR)',
                            hintText: 'Max',
                            prefixIcon: Icons.attach_money,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    
                    // Status
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: (_selectedShopData?['isApproved'] == true)
                            ? AppColors.success.withValues(alpha: 0.1)
                            : AppColors.warning.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _selectedShopData?['isApproved'] == true ? Icons.check_circle : Icons.pending,
                            color: _selectedShopData?['isApproved'] == true ? AppColors.success : AppColors.warning,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _selectedShopData?['isApproved'] == true ? 'Shop is Approved' : 'Pending Approval',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Update Button
                    CustomButton(
                      text: 'Update Shop',
                      onPressed: _isLoading ? null : _updateShop,
                      isLoading: _isLoading,
                    ),
                    
                    const SizedBox(height: 12),
                    
                    // Delete Button
                    CustomButton(
                      text: 'Delete Shop',
                      onPressed: _isLoading ? null : _deleteShop,
                      isLoading: false,
                      color: AppColors.error,
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _minPriceController.dispose();
    _maxPriceController.dispose();
    super.dispose();
  }
}