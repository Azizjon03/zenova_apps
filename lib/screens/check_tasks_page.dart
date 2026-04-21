import 'dart:convert';
import 'dart:io';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../helper/api_helper.dart';
import '../helper/db_helper.dart';
import '../services/fireBaseNotification.dart';

class CheckTasksPage extends StatefulWidget {
  const CheckTasksPage({super.key});

  @override
  State<CheckTasksPage> createState() => _CheckTasksPageState();
}

class _CheckTasksPageState extends State<CheckTasksPage> {
  late Future<List<Map<String, dynamic>>> _checkFilesList;
  final Map<int, bool> _uploadingStates = {};

  @override
  void initState() {
    super.initState();
    _checkFilesList = DatabaseHelperCheckFiles.instance
        .fetchUnsyncedCheckFiles();
  }

  void _refreshCheckFiles() {
    setState(() {
      _checkFilesList = DatabaseHelperCheckFiles.instance
          .fetchUnsyncedCheckFiles();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("check".tr())),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _checkFilesList,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  SizedBox(height: 16),
                  Text(
                    "not_send_database_no_data".tr(),
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          final checkFiles = snapshot.data!;
          return ListView.builder(
            padding: EdgeInsets.all(12),
            itemCount: checkFiles.length,
            itemBuilder: (context, index) {
              final checkFile = checkFiles[index];
              final imagePath = checkFile['image_path'];
              final paymentDate = checkFile['payment_date'];
              final createdAt = checkFile['created_at'];
              final checkId = checkFile['id'];
              final isUploading = _uploadingStates[checkId] ?? false;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      // Image and info section
                      Padding(
                        padding: EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Image preview
                            Hero(
                              tag: 'check_$checkId',
                              child: Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.grey[300]!,
                                    width: 2,
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: File(imagePath).existsSync()
                                      ? Image.file(
                                          File(imagePath),
                                          fit: BoxFit.cover,
                                        )
                                      : Container(
                                          color: Colors.grey[200],
                                          child: Icon(
                                            Icons.image_not_supported,
                                            color: Colors.grey,
                                            size: 40,
                                          ),
                                        ),
                                ),
                              ),
                            ),
                            SizedBox(width: 16),
                            // Info section
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Check #$checkId",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF5E4DB2),
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  _buildInfoRow(
                                    Icons.person_outline,
                                    "${'client'.tr()} ID",
                                    "${checkFile['client_id']}",
                                  ),
                                  SizedBox(height: 4),
                                  _buildInfoRow(
                                    Icons.description_outlined,
                                    'contract_id'.tr(),
                                    "${checkFile['contract_id']}",
                                  ),
                                  SizedBox(height: 4),
                                  _buildInfoRow(
                                    Icons.calendar_today,
                                    'select_payment_date'.tr(),
                                    _formatDisplayDate(paymentDate),
                                  ),
                                  SizedBox(height: 4),
                                  _buildInfoRow(
                                    Icons.access_time,
                                    'created_at'.tr(),
                                    _formatDateTime(createdAt),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Divider(height: 1),
                      // Send button
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: isUploading
                                ? null
                                : () => _uploadSingleCheck(checkFile),
                            icon: isUploading
                                ? SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : Icon(Icons.cloud_upload, color: Colors.white),
                            label: Text(
                              isUploading ? 'uploading'.tr() : 'send'.tr(),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isUploading
                                  ? Colors.grey
                                  : Color(0xFF5E4DB2),
                              padding: EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: isUploading ? 0 : 2,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        SizedBox(width: 6),
        Expanded(
          child: RichText(
            overflow: TextOverflow.ellipsis,
            text: TextSpan(
              style: TextStyle(fontSize: 13, color: Colors.grey[800]),
              children: [
                TextSpan(
                  text: '$label: ',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                TextSpan(
                  text: value,
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatDisplayDate(String? sqlDate) {
    if (sqlDate == null) return 'N/A';
    try {
      final date = DateTime.parse(sqlDate);
      return DateFormat('dd.MM.yyyy').format(date);
    } catch (e) {
      return sqlDate;
    }
  }

  String _formatDateTime(String? sqlDateTime) {
    if (sqlDateTime == null) return 'N/A';
    try {
      final dateTime = DateTime.parse(sqlDateTime);
      return DateFormat('dd.MM.yyyy HH:mm').format(dateTime);
    } catch (e) {
      return sqlDateTime;
    }
  }

  Future<void> _uploadSingleCheck(Map<String, dynamic> checkFile) async {
    final checkId = checkFile['id'];

    setState(() {
      _uploadingStates[checkId] = true;
    });

    try {
      final imagePath = checkFile['image_path'];
      final file = File(imagePath);

      if (!await file.exists()) {
        throw Exception('File not found: $imagePath');
      }
      // Convert image to base64
      final bytes = await file.readAsBytes();
      final base64Image = base64Encode(bytes);
      final api = ApiHelper();
      final response = await api
          .post('/agents/client/${checkFile['client_id']}/upload_check', {
            'created_at': checkFile['created_at'],
            'contract_id': checkFile['contract_id'],
            'payment_date': checkFile['payment_date'],
            'file': base64Image,
          });

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Successfully uploaded
        print('Check fayl $checkId muvaffaqiyatli yuborildi.');

        // Mark as synced in database
        await DatabaseHelperCheckFiles.instance.markAsSynced(checkId);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text('Check #$checkId ${'successfully_sent'.tr()}'),
                  ),
                ],
              ),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              duration: Duration(seconds: 3),
            ),
          );

          // Refresh list after successful upload
          _refreshCheckFiles();
        }

        showLocalNotification(
          title: "Check yuborildi!",
          body: "Check fayl client ${checkFile['client_id']} uchun yuborildi.",
        );
      } else {
        throw Exception('Server returned status code: ${response.statusCode}');
      }
    } catch (e) {
      print("Check fayl $checkId yuborishda xatolik: $e");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.error_outline, color: Colors.white),
                SizedBox(width: 8),
                Expanded(child: Text('${'error'.tr()}: ${e.toString()}')),
              ],
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            duration: Duration(seconds: 5),
          ),
        );
      }

      showLocalNotification(
        title: "Xatolik!",
        body: "Check fayl $checkId yuborishda xatolik: $e",
      );
    } finally {
      if (mounted) {
        setState(() {
          _uploadingStates[checkId] = false;
        });
      }
    }
  }
}
