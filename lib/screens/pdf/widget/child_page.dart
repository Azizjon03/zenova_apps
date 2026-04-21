import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:legal_mobile/helper/api_helper.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:http/http.dart' as http;

class ChildPdfPage extends StatefulWidget {
  final String uid;
  final String name;
  const ChildPdfPage({super.key, required this.uid, required this.name});

  @override
  State<ChildPdfPage> createState() => _ChildPdfPageState();
}

class _ChildPdfPageState extends State<ChildPdfPage> {
  String? localPdfPath;
  bool isLoading = true;
  bool isError = false;

  @override
  void initState() {
    super.initState();
    _loadPdf();
  }

  Future<void> _loadPdf() async {
    setState(() {
      isLoading = true;
      isError = false;
      isError = false;
    });

    try {
      final String dataBaseUrl = ApiHelper.fileUrl;
      final pdfUrl = '$dataBaseUrl/doc/${widget.uid}.pdf';
      final tempDir = await getTemporaryDirectory();
      final filePath = '${tempDir.path}/temp.pdf';

      final response = await http.get(Uri.parse(pdfUrl));
      print("status code 123");
      print(pdfUrl);
      print(response.body);
      print(response.statusCode);

      if (response.statusCode == 200) {
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);

        setState(() {
          localPdfPath = filePath;
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
          isError = true;
        });
        print("PDF yuklab olishda xatolik: ${response.statusCode}");
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        isError = true;
      });
      print("PDF yuklab olishda xatolik: $e");
    }
  }

  Future<void> _downloadPdf() async {
    final status = await Permission.storage.request();

    if (status.isGranted) {
      try {
        final String fileUrl = ApiHelper.fileUrl;
        print("fileUrl");
        print(fileUrl);

        final pdfUrl = '$fileUrl/doc/${widget.uid}.pdf';
        final response = await http.get(Uri.parse(pdfUrl));

        if (response.statusCode == 200) {
          final directory = await getExternalStorageDirectory();
          final downloadDir = Directory('${directory?.path}/Download');

          if (!downloadDir.existsSync()) {
            downloadDir.createSync(recursive: true);
          }

          final fileName =
              'downloaded_pdf_${DateTime.now().millisecondsSinceEpoch}.pdf';
          final savedPath = '${downloadDir.path}/$fileName';
          final file = File(savedPath);

          await file.writeAsBytes(response.bodyBytes);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("${'pdf_downloaded'.tr()}: $savedPath")),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                "${'pdf_download_error'.tr()}: ${response.statusCode}",
              ),
            ),
          );
        }
      } catch (e) {
        print("Yuklab olishda xatolik: $e");
      }
    } else {
      final newStatus = await Permission.storage.request();
      if (newStatus.isGranted) {
        _downloadPdf();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("download_permission_denied".tr())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.name),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.download), onPressed: _downloadPdf),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : isError
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "pdf_error_text".tr(),
                    style: TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadPdf,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      'pdf_error_button'.tr(),
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),
            )
          : localPdfPath != null
          ? PDFView(
              filePath: localPdfPath,
              enableSwipe: true,
              swipeHorizontal: true,
              autoSpacing: false,
              pageFling: false,
              onError: (error) {
                print(error.toString());
              },
              onPageError: (page, error) {
                print('$page: ${error.toString()}');
              },
            )
          : Center(child: Text("pdf_error".tr())),
    );
  }
}
