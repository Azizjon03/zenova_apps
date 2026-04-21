import 'dart:io';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:legal_mobile/helper/db_helper.dart';
import 'package:legal_mobile/services/check_sync_service.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

// Check Files Upload Dialog Widget
class CheckFilesUploadDialog extends StatefulWidget {
  final int clientId;
  final List<File> selectedImages;
  final List<dynamic> contracts;

  const CheckFilesUploadDialog({
    super.key,
    required this.clientId,
    required this.selectedImages,
    required this.contracts,
  });

  @override
  State<CheckFilesUploadDialog> createState() => _CheckFilesUploadDialogState();
}

class _CheckFilesUploadDialogState extends State<CheckFilesUploadDialog> {
  List<File> _images = [];
  int? _selectedContractId;
  String? _selectedContractNumber;
  String? _selectedPaymentDate;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _images = List.from(widget.selectedImages);
  }

  // Calculate total size of all images
  int _getTotalImagesSize() {
    int totalSize = 0;
    for (var image in _images) {
      totalSize += image.lengthSync();
    }
    return totalSize;
  }

  // Format bytes to readable format (MB)
  String _formatBytes(int bytes) {
    return (bytes / (1024 * 1024)).toStringAsFixed(2);
  }

  // Compress image to reduce size
  Future<File?> _compressImage(File file) async {
    try {
      final dir = await getTemporaryDirectory();
      final targetPath = path.join(
        dir.path,
        'compressed_${DateTime.now().millisecondsSinceEpoch}_${path.basename(file.path)}',
      );

      // Compress with quality 70% and max width 1920px
      final result = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        targetPath,
        quality: 70,
        minWidth: 1920,
        minHeight: 1920,
      );

      if (result == null) {
        debugPrint('Image compression failed, using original');
        return file;
      }

      final compressedFile = File(result.path);
      final originalSize = file.lengthSync();
      final compressedSize = compressedFile.lengthSync();

      debugPrint(
        'Image compressed: ${_formatBytes(originalSize)} MB -> ${_formatBytes(compressedSize)} MB',
      );

      return compressedFile;
    } catch (e) {
      debugPrint('Error compressing image: $e');
      return file; // Return original if compression fails
    }
  }

  Future<void> _pickImages() async {
    try {
      final ImagePicker picker = ImagePicker();
      final List<XFile> images = await picker.pickMultiImage();

      if (images != null && images.isNotEmpty) {
        const int maxTotalSizeInBytes = 10 * 1024 * 1024; // 10 MB total limit
        int currentTotalSize = _getTotalImagesSize();
        List<File> validImages = [];
        int rejectedCount = 0;

        // Show loading indicator
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('${'compressing_images'.tr()}: ${images.length}'),
                ],
              ),
              duration: const Duration(seconds: 30),
            ),
          );
        }

        for (var xFile in images) {
          final file = File(xFile.path);

          // Compress image first
          final compressedFile = await _compressImage(file);

          if (compressedFile == null) {
            rejectedCount++;
            continue;
          }

          final fileSize = compressedFile.lengthSync();

          // Check if adding this image would exceed the total limit
          if (currentTotalSize + fileSize <= maxTotalSizeInBytes) {
            validImages.add(compressedFile);
            currentTotalSize += fileSize;
          } else {
            rejectedCount++;
          }
        }

        // Hide loading indicator
        if (mounted) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
        }

        if (validImages.isNotEmpty) {
          setState(() {
            _images.addAll(validImages);
          });

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '${validImages.length} ${'images_added_successfully'.tr()}',
                ),
                backgroundColor: Colors.green,
                duration: const Duration(seconds: 2),
              ),
            );
          }
        }

        if (rejectedCount > 0 && mounted) {
          final remainingSpace = maxTotalSizeInBytes - _getTotalImagesSize();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                rejectedCount == 1
                    ? '${'image_size_limit_single'.tr()}: ${_formatBytes(remainingSpace)} MB'
                    : '$rejectedCount ${'image_size_limit_multiple'.tr()}: ${_formatBytes(remainingSpace)} MB',
              ),
              backgroundColor: Colors.orange,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('error_occurred'.tr()),
            backgroundColor: Colors.red,
          ),
        );
      }
      debugPrint('Error picking images: $e');
    }
  }

  void _showImagePreview(File image) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      pageBuilder: (context, anim1, anim2) {
        return Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              Center(
                child: InteractiveViewer(
                  child: Image.file(image, fit: BoxFit.contain),
                ),
              ),
              Positioned(
                top: 40,
                right: 20,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: const CircleAvatar(
                    backgroundColor: Colors.black54,
                    child: Icon(Icons.close, color: Colors.white, size: 30),
                  ),
                ),
              ),
              Positioned(
                top: 40,
                left: 20,
                child: GestureDetector(
                  onTap: () {
                    setState(() => _images.remove(image));
                    Navigator.of(context).pop();
                  },
                  child: const CircleAvatar(
                    backgroundColor: Colors.red,
                    child: Icon(Icons.delete, color: Colors.white, size: 30),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showDatePicker() async {
    DateTime? selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (selectedDate != null) {
      setState(() {
        // Save in SQL format yyyy-MM-dd for database
        _selectedPaymentDate = DateFormat('yyyy-MM-dd').format(selectedDate);
      });
    }
  }

  String _formatDisplayDate(String? sqlDate) {
    if (sqlDate == null) return 'select_payment_date'.tr();
    try {
      final date = DateTime.parse(sqlDate);
      return DateFormat('dd.MM.yyyy').format(date);
    } catch (e) {
      return 'select_payment_date'.tr();
    }
  }

  void _showContractPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.5,
          minChildSize: 0.3,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Drag handle
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Text(
                    "select_contract".tr(),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.contracts.length} ${'contracts'.tr()}',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      itemCount: widget.contracts.length,
                      itemBuilder: (context, index) {
                        final contract = widget.contracts[index];
                        final contractNumber =
                            contract['contract_number'] ?? 'N/A';
                        final startDate = contract['start_date'] ?? '';

                        return ListTile(
                          title: Text(contractNumber),
                          subtitle: startDate.isNotEmpty
                              ? Text('${'from'.tr()} ${_formatDate(startDate)}')
                              : null,
                          onTap: () {
                            setState(() {
                              _selectedContractId = contract['id'];
                              _selectedContractNumber = contractNumber;
                            });
                            Navigator.pop(context);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _formatDate(String date) {
    try {
      final dateFormatter = DateFormat('dd.MM.yyyy');
      return dateFormatter.format(DateTime.parse(date));
    } catch (e) {
      return date;
    }
  }

  Future<void> _saveToDatabase() async {
    if (_selectedContractId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('select_contract_required'.tr())));
      return;
    }

    if (_selectedPaymentDate == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('select_date_required'.tr())));
      return;
    }

    if (_images.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('upload_image_required'.tr())));
      return;
    }

    // Check total size limit
    const int maxTotalSizeInBytes = 10 * 1024 * 1024; // 10 MB
    if (_getTotalImagesSize() > maxTotalSizeInBytes) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${'total_size_exceeds_limit'.tr()}: ${_formatBytes(_getTotalImagesSize())} MB',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final dbHelper = DatabaseHelperCheckFiles.instance;
      final createdAt = DateFormat(
        'yyyy-MM-dd HH:mm:ss',
      ).format(DateTime.now());

      // Save each image separately to database
      for (var image in _images) {
        await dbHelper.insertCheckFile({
          'client_id': widget.clientId,
          'contract_id': _selectedContractId,
          'payment_date': _selectedPaymentDate,
          'image_path': image.path,
          'created_at': createdAt,
          'is_synced': 0,
        });
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('check_files_saved'.tr()),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);

        // Start CheckSyncService to upload files
        CheckSyncService().start(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('error_occurred'.tr()),
            backgroundColor: Colors.red,
          ),
        );
      }
      debugPrint('Error saving check files: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'upload_check_files'.tr(),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Contract selection
            GestureDetector(
              onTap: _showContractPicker,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _selectedContractNumber ?? 'select_contract'.tr(),
                      style: TextStyle(
                        fontSize: 14,
                        color: _selectedContractNumber == null
                            ? Colors.grey
                            : Colors.black,
                      ),
                    ),
                    const Icon(Icons.arrow_drop_down, color: Colors.grey),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Payment date selection
            GestureDetector(
              onTap: _showDatePicker,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatDisplayDate(_selectedPaymentDate),
                      style: TextStyle(
                        fontSize: 14,
                        color: _selectedPaymentDate == null
                            ? Colors.grey
                            : Colors.black,
                      ),
                    ),
                    const Icon(
                      Icons.calendar_today,
                      color: Colors.grey,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Total size indicator
            if (_images.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _getTotalImagesSize() > 10 * 1024 * 1024
                        ? Colors.red
                        : Colors.grey.shade300,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${'image_total_size'.tr()}:',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '${_formatBytes(_getTotalImagesSize())} MB / 10.00 MB',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: _getTotalImagesSize() > 10 * 1024 * 1024
                            ? Colors.red
                            : const Color(0xFF5E4DB2),
                      ),
                    ),
                  ],
                ),
              ),
            if (_images.isNotEmpty) const SizedBox(height: 12),

            // Image preview grid with add button
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var image in _images)
                  GestureDetector(
                    onTap: () => _showImagePreview(image),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        image,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                GestureDetector(
                  onTap: _pickImages,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade400),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Icon(Icons.add, size: 32, color: Colors.grey),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Upload button
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saveToDatabase,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF5E4DB2),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(
                        'save_and_upload'.tr(),
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
