import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  // Pick image from gallery
  Future<File?> pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      
      if (pickedFile != null) {
        return File(pickedFile.path);
      }
    } catch (e) {
      print('Error picking image: $e');
    }
    return null;
  }

  // Pick image from camera
  Future<File?> takePhoto() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      
      if (pickedFile != null) {
        return File(pickedFile.path);
      }
    } catch (e) {
      print('Error taking photo: $e');
    }
    return null;
  }

  // Upload shop image to Firebase Storage
  Future<String?> uploadShopImage({
    required File imageFile,
    required String shopId,
    required String shopName,
  }) async {
    try {
      // Create a unique filename
      String fileName = 'shops/${shopId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      
      // Create reference
      Reference ref = _storage.ref().child(fileName);
      
      // Upload file
      UploadTask uploadTask = ref.putFile(
        imageFile,
        SettableMetadata(
          contentType: 'image/jpeg',
          customMetadata: {
            'shopName': shopName,
            'uploadedAt': DateTime.now().toIso8601String(),
          },
        ),
      );

      // Monitor upload progress
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        print('Upload progress: ${snapshot.bytesTransferred}/${snapshot.totalBytes}');
      });

      // Wait for upload to complete
      TaskSnapshot snapshot = await uploadTask;
      
      // Get download URL
      String downloadUrl = await snapshot.ref.getDownloadURL();
      
      return downloadUrl;
    } catch (e) {
      print('Error uploading image: $e');
      return null;
    }
  }

  // Upload multiple shop images
  Future<List<String>> uploadMultipleShopImages({
    required List<File> imageFiles,
    required String shopId,
    required String shopName,
  }) async {
    List<String> downloadUrls = [];
    
    for (int i = 0; i < imageFiles.length; i++) {
      String? url = await uploadShopImage(
        imageFile: imageFiles[i],
        shopId: shopId,
        shopName: '$shopName-$i',
      );
      if (url != null) {
        downloadUrls.add(url);
      }
    }
    
    return downloadUrls;
  }

  // Delete shop image
  Future<bool> deleteShopImage(String imageUrl) async {
    try {
      // Extract the path from the URL
      // This is a simplified approach - you might need more robust parsing
      Reference ref = _storage.refFromURL(imageUrl);
      await ref.delete();
      return true;
    } catch (e) {
      print('Error deleting image: $e');
      return false;
    }
  }

  // Get image download URL
  Future<String?> getImageUrl(String path) async {
    try {
      Reference ref = _storage.ref().child(path);
      return await ref.getDownloadURL();
    } catch (e) {
      print('Error getting image URL: $e');
      return null;
    }
  }
}