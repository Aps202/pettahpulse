import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pettah_pulse/constants/colors.dart';
import 'package:pettah_pulse/providers/auth_provider.dart';
import 'package:pettah_pulse/providers/shop_provider.dart';
import 'package:pettah_pulse/services/storage_service.dart';
import 'package:pettah_pulse/widgets/common/custom_text_field.dart';
import 'package:pettah_pulse/widgets/common/custom_button.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddShopScreen extends StatefulWidget {
  const AddShopScreen({super.key});

  @override
  State<AddShopScreen> createState() => _AddShopScreenState();
}

class _AddShopScreenState extends State<AddShopScreen> {
  // Controllers
  final _formKey = GlobalKey<FormState>();
  final _shopNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _itemsController = TextEditingController();
  final _minPriceController = TextEditingController();
  final _maxPriceController = TextEditingController();

  // State variables
  String? _selectedCategory;
  String? _selectedCategoryId;
  File? _shopImage;
  final List<String> _itemsList = [];
  bool _isLoading = false;
  String? _uploadProgress;

  // Categories list
  final List<Map<String, dynamic>> _categories = const [
    {'id': '1', 'name': 'Electronics'},
    {'id': '2', 'name': 'Fashion'},
    {'id': '3', 'name': 'Grocery'},
    {'id': '4', 'name': 'Hardware'},
    {'id': '5', 'name': 'Jewelry'},
    {'id': '6', 'name': 'Spices'},
    {'id': '7', 'name': 'Kitchen'},
    {'id': '8', 'name': 'Sports'},
  ];

  final StorageService _storageService = StorageService();

  // Generate unique Shop ID
  String _generateShopId(String shopName, String ownerId, String ownerUsername) {
    // Format: SHOP + first 4 letters of shop name + last 6 chars of owner ID + random 4 digits
    final shopPrefix = shopName.length > 3 
        ? shopName.substring(0, 4).toUpperCase() 
        : shopName.toUpperCase();
    final ownerSuffix = ownerId.length > 6 
        ? ownerId.substring(ownerId.length - 6) 
        : ownerId;
    final usernamePrefix = ownerUsername.length > 3 
        ? ownerUsername.substring(0, 3).toUpperCase() 
        : ownerUsername.toUpperCase();
    final random = DateTime.now().millisecondsSinceEpoch.toString().substring(9, 13);
    
    return '${shopPrefix}${usernamePrefix}${ownerSuffix}${random}';
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final shopProvider = Provider.of<ShopProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Add New Shop',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(_uploadProgress ?? 'Uploading...'),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Shop Image Picker
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        width: double.infinity,
                        height: 200,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.borderColor, width: 1),
                        ),
                        child: _shopImage != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(_shopImage!, fit: BoxFit.cover),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_photo_alternate, size: 50, color: AppColors.primary.withValues(alpha: 0.5)),
                                  const SizedBox(height: 8),
                                  Text('Tap to add shop image', style: TextStyle(color: AppColors.textSecondary)),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Shop Name
                    CustomTextField(
                      controller: _shopNameController,
                      labelText: 'Shop Name *',
                      hintText: 'Enter your shop name',
                      prefixIcon: Icons.store,
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Please enter shop name';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Category Dropdown
                    DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      decoration: InputDecoration(
                        labelText: 'Category *',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: const Icon(Icons.category),
                      ),
                      items: _categories.map((category) {
                        return DropdownMenuItem<String>(
                          value: category['name'] as String,
                          child: Text(category['name'] as String),
                        );
                      }).toList(),
                      onChanged: (String? value) {
                        setState(() {
                          _selectedCategory = value;
                          final selectedCat = _categories.firstWhere((c) => c['name'] == value);
                          _selectedCategoryId = selectedCat['id'] as String;
                        });
                      },
                      validator: (value) => value == null || value.isEmpty ? 'Please select a category' : null,
                    ),
                    const SizedBox(height: 16),

                    // Description
                    CustomTextField(
                      controller: _descriptionController,
                      labelText: 'Description *',
                      hintText: 'Describe your shop and what you sell',
                      prefixIcon: Icons.description,
                      maxLines: 3,
                      validator: (value) => value == null || value.isEmpty ? 'Please enter description' : null,
                    ),
                    const SizedBox(height: 16),

                    // Address
                    CustomTextField(
                      controller: _addressController,
                      labelText: 'Address *',
                      hintText: 'Enter complete shop address',
                      prefixIcon: Icons.location_on,
                      maxLines: 2,
                      validator: (value) => value == null || value.isEmpty ? 'Please enter address' : null,
                    ),
                    const SizedBox(height: 16),

                    // Phone
                    CustomTextField(
                      controller: _phoneController,
                      labelText: 'Phone Number *',
                      hintText: 'Enter contact number',
                      prefixIcon: Icons.phone,
                      keyboardType: TextInputType.phone,
                      validator: (value) => value == null || value.isEmpty ? 'Please enter phone number' : null,
                    ),
                    const SizedBox(height: 16),

                    // Email
                    CustomTextField(
                      controller: _emailController,
                      labelText: 'Email Address *',
                      hintText: 'Enter business email',
                      prefixIcon: Icons.email,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Please enter email';
                        if (!value.contains('@') || !value.contains('.')) return 'Enter valid email';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Items Sold
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Items Sold *', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.textPrimary)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(child: CustomTextField(controller: _itemsController, hintText: 'Enter item name')),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.add_circle),
                              color: AppColors.primary,
                              onPressed: _addItem,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _itemsList.map((item) {
                            return Chip(
                              label: Text(item),
                              deleteIcon: const Icon(Icons.close, size: 18),
                              onDeleted: () => _removeItem(item),
                              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Price Range
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: _minPriceController,
                            labelText: 'Min Price (LKR) *',
                            hintText: 'Min',
                            prefixIcon: Icons.attach_money,
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.isEmpty) return 'Required';
                              if (double.tryParse(value) == null) return 'Enter valid number';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomTextField(
                            controller: _maxPriceController,
                            labelText: 'Max Price (LKR) *',
                            hintText: 'Max',
                            prefixIcon: Icons.attach_money,
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.isEmpty) return 'Required';
                              if (double.tryParse(value) == null) return 'Enter valid number';
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    
                    // Important Note about Shop ID
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.info.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.info),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, color: AppColors.info),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'A unique Shop ID will be generated automatically after registration. You will need this ID to manage your shop.',
                              style: TextStyle(fontSize: 12, color: AppColors.info),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 8),
                    Text(
                      'Note: Your shop will be reviewed by admin before going live.',
                      style: TextStyle(fontSize: 11, color: AppColors.warning, fontStyle: FontStyle.italic),
                    ),
                    const SizedBox(height: 24),

                    // Submit Button
                    CustomButton(
                      text: 'Submit Shop',
                      onPressed: _itemsList.isEmpty ? null : () => _submitShop(authProvider, shopProvider),
                      isLoading: _isLoading,
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Future<void> _pickImage() async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () async {
                Navigator.pop(context);
                final file = await _storageService.pickImage();
                setState(() => _shopImage = file);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Take a Photo'),
              onTap: () async {
                Navigator.pop(context);
                final file = await _storageService.takePhoto();
                setState(() => _shopImage = file);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _addItem() {
    if (_itemsController.text.isNotEmpty) {
      setState(() {
        _itemsList.add(_itemsController.text);
        _itemsController.clear();
      });
    }
  }

  void _removeItem(String item) {
    setState(() => _itemsList.remove(item));
  }

  Future<void> _submitShop(AuthProvider authProvider, ShopProvider shopProvider) async {
    if (!_formKey.currentState!.validate()) return;
    if (_itemsList.isEmpty) {
      _showError('Please add at least one item');
      return;
    }

    setState(() => _isLoading = true);

    try {
      String? imageUrl;
      if (_shopImage != null) {
        setState(() => _uploadProgress = 'Uploading image...');
        imageUrl = await _storageService.uploadShopImage(
          imageFile: _shopImage!,
          shopId: DateTime.now().millisecondsSinceEpoch.toString(),
          shopName: _shopNameController.text,
        );
      }

      setState(() => _uploadProgress = 'Saving shop details...');
      
      // Generate unique Shop ID
      final generatedShopId = _generateShopId(
        _shopNameController.text.trim(),
        authProvider.userId,
        authProvider.username,
      );
      
      final shopData = <String, dynamic>{
        'shopId': generatedShopId,
        'name': _shopNameController.text.trim(),
        'ownerId': authProvider.userId,
        'ownerName': authProvider.userName,
        'ownerUsername': authProvider.username,
        'category': _selectedCategory,
        'categoryId': _selectedCategoryId,
        'description': _descriptionController.text.trim(),
        'address': _addressController.text.trim(),
        'phone': _phoneController.text.trim(),
        'email': _emailController.text.trim().toLowerCase(),
        'items': List.from(_itemsList),
        'minPrice': double.parse(_minPriceController.text),
        'maxPrice': double.parse(_maxPriceController.text),
        'imageUrl': imageUrl ?? '',
        'latitude': 6.9271,
        'longitude': 79.8612,
        'createdAt': FieldValue.serverTimestamp(),
        'isApproved': false,
        'rating': 0.0,
        'reviewCount': 0,
        'views': 0,
      };

      final String? shopId = await shopProvider.addShop(shopData);

      if (shopId != null && mounted) {
        // Update the document with the custom shopId field
        await FirebaseFirestore.instance.collection('shops').doc(shopId).update({
          'shopId': generatedShopId,
        });
        
        if (!mounted) return;
        
        // Show Shop ID Dialog with copy option
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: const Text('✅ Shop Registered Successfully!'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 50),
                const SizedBox(height: 16),
                const Text(
                  'Your shop has been registered successfully!',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primary),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        '🔑 YOUR SHOP ID',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SelectableText(
                        generatedShopId,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.copy, size: 18),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Shop ID copied to clipboard!'),
                                  duration: Duration(seconds: 1),
                                ),
                              );
                            },
                            tooltip: 'Copy Shop ID',
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Tap to copy',
                            style: TextStyle(fontSize: 11, color: AppColors.textHint),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, size: 16, color: AppColors.warning),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '⚠️ Please save this Shop ID! You will need it to manage your shop.',
                          style: TextStyle(fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Your shop will be reviewed by admin before going live.',
                  style: TextStyle(fontSize: 11),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      } else {
        _showError('Failed to submit shop. Please try again.');
      }
    } catch (e) {
      _showError('Error: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _uploadProgress = null;
        });
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating),
    );
  }

  @override
  void dispose() {
    _shopNameController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _itemsController.dispose();
    _minPriceController.dispose();
    _maxPriceController.dispose();
    super.dispose();
  }
}