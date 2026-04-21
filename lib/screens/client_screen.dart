import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:legal_mobile/Common/constant/constants.dart';
import 'package:legal_mobile/helper/api_helper.dart';
import 'package:legal_mobile/screens/contract_screen.dart';
import 'package:legal_mobile/services/background_audio_recorder.dart';
import 'package:legal_mobile/services/audio_recorder_service.dart';
import 'package:legal_mobile/services/storage_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as path;
import 'package:location/location.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:io';
import 'package:legal_mobile/services/TextStyle.dart';
import 'package:flutter/services.dart';
import 'package:android_intent_plus/android_intent.dart';
import '../Common/constant_message/constant_message.dart';
import '../helper/colors.dart';
import '../helper/db_helper.dart';
import '../services/SyncService.dart';
import '../services/fireBaseNotification.dart';
import 'SpecialEvent/features/bloc/form_bloc.dart';
import 'SpecialEvent/features/bloc/form_state.dart';
import 'SpecialEvent/model/form_model.dart';
import 'SpecialEvent/model/result_model.dart';
import 'SpecialEvent/widget/camera_widget.dart';
import 'check_files_upload_dialog.dart';
import 'package:legal_mobile/services/check_sync_service.dart';
import 'package:file_picker/file_picker.dart';
import '../Common/widgets/full_screen_image_viewer.dart';
import 'package:legal_mobile/services/audio_upload_service.dart';
import 'package:legal_mobile/screens/audios/audio_list_page.dart';
import 'package:legal_mobile/screens/tree_actions/page/tree_actions_bottom_sheet.dart';

class ClientScreen extends StatefulWidget {
  final int clientid;
  const ClientScreen({super.key, required this.clientid});

  @override
  _ClientScreenState createState() => _ClientScreenState();
}

class _ClientScreenState extends State<ClientScreen>
    with SingleTickerProviderStateMixin {
  Map<String, dynamic>? clientData;
  List<dynamic>? detourData = [];
  TabController? _tabController;
  List<dynamic> companies = [];
  final NumberFormat _numberFormat = NumberFormat('#,##0.00', 'ru_RU');
  // final ImagePicker _picker = ImagePicker();
  Database? _database;
  bool _isDetour = false;
  bool showRecordingConfirmation = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    fetchClient();
    fetchDetour();
    _initDatabase();
    _checkDeviceTime();
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  Future<void> fetchClient() async {
    try {
      final api = ApiHelper();
      final response = await api.get('/agents/client/${widget.clientid}');

      if (response.statusCode == 200) {
        setState(() {
          clientData = jsonDecode(response.body);
          _checkAudioRequired();
          print("client id :${widget.clientid}");

        });
        checkDetourStatus();
      } else {
        throw Exception('Failed to load client');
      }
    } catch (e) {
      debugPrint('Error fetching client: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('error_occurred'.tr())));
    }
  }

  Future<void> fetchDetour() async {
    try {
      final api = ApiHelper();
      final response = await api.get(
        '/agents/client/${widget.clientid}/log_data',
      );

      if (response.statusCode == 200) {
        setState(() {
          detourData = jsonDecode(response.body);
        });
      } else {
        throw Exception('Failed to load client');
      }
    } catch (e) {
      debugPrint('Error fetching detour data: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('error_occurred'.tr())));
    }
  }

  Future<void> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final pathToDb = path.join(dbPath, 'client_data.db');
    _database = await openDatabase(
      pathToDb,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE photos(id INTEGER PRIMARY KEY, clientid INTEGER, filepath TEXT, created_at TEXT, status INTEGER DEFAULT 0)',
        );
        await db.execute(
          'CREATE TABLE comments(id INTEGER PRIMARY KEY, clientid INTEGER, comment TEXT, created_at TEXT, status INTEGER DEFAULT 0)',
        );
        await db.execute(
          'CREATE TABLE times(id INTEGER PRIMARY KEY, clientid INTEGER, time TEXT, created_at TEXT, status INTEGER DEFAULT 0)',
        );
        await db.execute(
          'CREATE TABLE locations(id INTEGER PRIMARY KEY, clientid INTEGER, latitude REAL, longitude REAL, created_at TEXT, status INTEGER DEFAULT 0)',
        );
      },
    );
  }

  Future<void> _sendFileToServer(String filePath) async {
    final ApiHelper api = ApiHelper();
    final file = File(filePath);
    final base64Image = base64Encode(await file.readAsBytes());

    final response = await api.post('/agents/client/${widget.clientid}/photo', {
      'file': base64Image,
    });

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('file_sent_to_server_success'.tr())),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('file_sent_to_server_error'.tr())));
    }
  }

  Future<http.Response> _uploadPhoto(
    Map<String, dynamic> photo,
    String savedPath,
  ) async {
    ApiHelper api = ApiHelper();
    final file = File(savedPath);
    final base64Image = base64Encode(await file.readAsBytes());
    final photoWithFile = Map<String, dynamic>.from(
      photo,
    ); // Создание копии объекта
    photoWithFile['file'] = base64Image;
    photoWithFile['token'] = await StorageService().getToken();
    return await api.post(
      '/agents/client/${widget.clientid}/photo',
      photoWithFile,
    );
  }

  Future<void> _addComment(String comment) async {
    final id = await _database?.insert('comments', {
      'clientid': widget.clientid,
      'comment': comment,
      'created_at': DateTime.now().toIso8601String(),
      'status': 0,
    }, conflictAlgorithm: ConflictAlgorithm.replace);

    if (id != null) {
      final List<Map<String, dynamic>> result = await _database!.query(
        'comments',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (result.isNotEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('right_comment'.tr())));

        if (await _hasInternetConnection()) {
          final response = await _uploadComment(result.first);
          if (response.statusCode == 200) {
            await _database?.update(
              'comments',
              {'status': 1},
              where: 'id = ?',
              whereArgs: [id],
            );
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('right_comment_succes'.tr())),
            );
          }
        }
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('error_comment'.tr())));
      }
    }
  }

  Future<http.Response> _uploadComment(Map<String, dynamic> comment) async {
    ApiHelper api = ApiHelper();
    return await api.post('/agents/client/${widget.clientid}/comment', comment);
  }

  Future<void> _addTime(String time) async {
    await _database?.insert('times', {
      'clientid': widget.clientid,
      'time': time,
      'created_at': DateTime.now().toIso8601String(),
      'status': 0,
    }, conflictAlgorithm: ConflictAlgorithm.replace);

    final List<Map<String, dynamic>> result = await _database!.query(
      'times',
      where: 'time = ?',
      whereArgs: [time],
    );

    if (result.isNotEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('promise_message'.tr())));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('promise_error_message'.tr())));
    }
    if (await _hasInternetConnection()) {
      final response = await _uploadTime(time);
      if (response.statusCode == 200) {
        await _database?.update(
          'times',
          {'status': 1},
          where: 'time = ?',
          whereArgs: [time],
        );
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('promise_message_server'.tr())));
      }
    }
  }

  Future<http.Response> _uploadTime(String time) async {
    ApiHelper api = ApiHelper();
    final response = await api.post('/agents/client/${widget.clientid}/time', {
      'clientid': widget.clientid,
      'time': time,
      'created_at': DateTime.now().toIso8601String(),
      'status': 0,
    });

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('promise_message_server_two'.tr())),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('promise_message_time'.tr())));
    }
    return response;
  }

  Future<void> _addLocation(double latitude, double longitude) async {
    final id = await _database?.insert('locations', {
      'clientid': widget.clientid,
      'latitude': latitude,
      'longitude': longitude,
      'created_at': DateTime.now().toIso8601String(),
      'status': 0,
    }, conflictAlgorithm: ConflictAlgorithm.replace);

    if (id != null) {
      final List<Map<String, dynamic>> result = await _database!.query(
        'locations',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (result.isNotEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('location_added'.tr())));
        // Отправка на сервер при наличии интернета
        if (await _hasInternetConnection()) {
          final response = await _uploadLocation(result.first);
          if (response.statusCode == 200) {
            await _database?.update(
              'locations',
              {'status': 1},
              where: 'id = ?',
              whereArgs: [id],
            );
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('location_sent_server'.tr())),
            );
          }
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('location_sent_error_server'.tr())),
        );
      }
    }
  }

  Future<http.Response> _uploadLocation(Map<String, dynamic> location) async {
    ApiHelper api = ApiHelper();
    return await api.post(
      '/agents/client/${widget.clientid}/location',
      location,
    );
  }

  Future<void> _uploadCheckFiles() async {
    // Show bottom sheet with empty initial state
    if (mounted) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        builder: (context) {
          return CheckFilesUploadDialog(
            clientId: widget.clientid,
            selectedImages: const [], // Empty initially
            contracts: clientData?['contracts'] ?? [],
          );
        },
      );
    }
  }

  Future<bool> _hasInternetConnection() async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    return connectivityResult != ConnectivityResult.none;
  }

  void _makePhoneCall(String phoneNumber) async {
    final launchUri = Uri.parse('tel:$phoneNumber');
    await launchUrl(launchUri);
  }

  String formatPhoneNumber(String phoneNumber) {
    String cleanPhoneNumber = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanPhoneNumber.length == 12) {
      return '+998 (${cleanPhoneNumber.substring(3, 5)}) ${cleanPhoneNumber.substring(5, 8)}-${cleanPhoneNumber.substring(8, 10)}-${cleanPhoneNumber.substring(10, 12)}';
    }
    return phoneNumber;
  }

  Future<void> _hasRequiredAudio() async {
    try {
      final api = ApiHelper();
      final response = await api.get('/agents/client/upload-audio-is-required');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        companies = data['result']['companies'] ?? [];
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> _checkDeviceTime() async {
    try {
      final api = ApiHelper();
      final response = await api.get('/reference/times/get_current_time');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final serverTimeStr = data['result']['now'];
        final serverTime = DateTime.parse(serverTimeStr);
        final deviceTime = DateTime.now();
        final difference = deviceTime.difference(serverTime).inMinutes.abs();
        if (difference > 5 && mounted) {
          _showTimeWarningDialog();
        }
      }
    } catch (e) {
      debugPrint('Error checking device time: $e');
    }
  }

  void _showTimeWarningDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('attention'.tr()),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.access_time, size: 48, color: Colors.orange),
              const SizedBox(height: 16),
              Text(
                'time_sync_warning'.tr(),
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text('time_sync_instruction'.tr(), textAlign: TextAlign.center),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                if (Platform.isAndroid) {
                  final intent = AndroidIntent(
                    action: 'android.settings.DATE_SETTINGS',
                  );
                  await intent.launch();
                } else if (Platform.isIOS) {
                  await launchUrl(
                    Uri.parse('App-Prefs:root=General&path=DATE_AND_TIME'),
                  );
                }
              },
              child: Text('settings'.tr()),
            ),
          ],
        );
      },
    );
  }

  // String formatPhoneNumber(String phoneNumber) {
  //   String cleanPhoneNumber = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
  //   if (cleanPhoneNumber.length == 12) {
  //     return '+998 (${cleanPhoneNumber.substring(3, 5)}) ${cleanPhoneNumber.substring(5, 8)}-${cleanPhoneNumber.substring(8, 10)}-${cleanPhoneNumber.substring(10, 12)}';
  //   }
  //   return phoneNumber;
  // }

  void _addPhoneNumber() {
    final phoneController = TextEditingController();
    final nameController = TextEditingController();
    final maskFormatter = MaskTextInputFormatter(
      mask: '(##) ### ## ##',
      filter: {"#": RegExp(r'[0-9]')},
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('send_phone_succes'.tr()),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: phoneController,
                decoration: InputDecoration(
                  labelText: 'login_phone_title'.tr(),
                  prefixText: '+998 ',
                ),
                keyboardType: TextInputType.phone,
                inputFormatters: [maskFormatter],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: nameController,
                decoration: InputDecoration(labelText: 'name'.tr()),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('delete_button_cancel'.tr()),
            ),
            TextButton(
              onPressed: () async {
                final phone = phoneController.text.trim();
                final name = nameController.text.trim();

                if (phone.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('phone_required'.tr())),
                  );
                  return;
                }
                if (name.isEmpty) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('name_required'.tr())));
                  return;
                }

                // Telefon raqami mavjudligini tekshirish
                final cleanPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');
                final exists = (clientData?['phones'] as List).any(
                  (p) =>
                      (p['phone'] ?? '').replaceAll(RegExp(r'[^0-9]'), '') ==
                      cleanPhone,
                );

                if (exists) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("phone_already_added".tr())),
                  );
                  return;
                }

                try {
                  final api = ApiHelper();
                  final contract = clientData?['contracts']?[0];
                  if (contract == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('send_phone_error'.tr())),
                    );
                    return;
                  }

                  final response = await api.post('/clients/add_phone', {
                    'phone': phone.replaceAll(RegExp(r'[^0-9]'), ''),
                    'name': name,
                    'client_id': widget.clientid,
                    'contract_id': contract['id'],
                    'company_id': contract['company_id'],
                    'contract_number': contract['contract_number'],
                  });

                  if (!mounted) return;

                  if (response.statusCode == 200) {
                    setState(() {
                      clientData!['phones'].add({'phone': phone, 'name': name});
                    });
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('phone_added_successfully'.tr()),
                        backgroundColor: Colors.green,
                      ),
                    );
                  } else {
                    final responseBody = jsonDecode(response.body);
                    final error = responseBody['error'];
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          error == 'Phone number already exists'
                              ? "Telefon raqami avval qo'shilgan"
                              : 'send_phone_error'.tr(),
                        ),
                      ),
                    );
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('send_phone_error'.tr())),
                  );
                }
              },
              child: Text('add'.tr()),
            ),
          ],
        );
      },
    );
  }

  void showCommit() {
    final TextEditingController commitController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('add_comment'.tr()),
          content: TextField(
            controller: commitController,
            decoration: InputDecoration(hintText: 'write_comment'.tr()),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('delete_button_cancel'.tr()),
            ),
            TextButton(
              onPressed: () async {
                final commitMessage = commitController.text;
                Navigator.of(context).pop();
                if (commitMessage.isNotEmpty) {
                  await _addComment(commitMessage);
                }
              },
              child: Text('language_button'.tr()),
            ),
          ],
        );
      },
    );
  }

  Future<String?> _showTimeDialog() async {
    DateTime? selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2026),
    );

    if (selectedDate != null) {
      _addTime(DateFormat('yyyy-MM-dd').format(selectedDate));
    }
    return null;
  }

  Future<void> _getCurrentLocation() async {
    Location location = Location();

    bool serviceEnabled;
    PermissionStatus permissionGranted;
    LocationData locationData;

    // Check if location services are enabled
    serviceEnabled = await location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await location.requestService();
      if (!serviceEnabled) {
        return;
      }
    }

    // Check for location permissions
    permissionGranted = await location.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await location.requestPermission();
      if (permissionGranted != PermissionStatus.granted) {
        return;
      }
    }

    // Get the current location
    locationData = await location.getLocation();

    // Use the location data (latitude and longitude)
    _addLocation(locationData.latitude!, locationData.longitude!);
  }

  final int _selectedIndex = 0;
  String formatPassportSeria(String? input) {
    if (input == null) {
      return 'no_data'.tr(); // Null bo‘lsa, "Нет данных" qaytarish
    }

    final regex = RegExp(r'^([A-Z]{2})(\d{7})$'); // 2 ta harf + 7 ta raqam
    final match = regex.firstMatch(input);

    if (match != null) {
      return '${match.group(1)} ${match.group(2)}'; // "AA 1234567" formatiga o‘tkazish
    }

    return 'no_data'.tr(); // Default return value if no match is found
  }

  Future<void> deletePhoneNumber(BuildContext context, String phoneId) async {
    final TextEditingController commentController = TextEditingController();

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("attention".tr()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("delete_phone".tr()),
            const SizedBox(height: 16),
            TextField(
              controller: commentController,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: "comment".tr(),
                border: OutlineInputBorder(),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 10,
                ),
              ),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text("no".tr()),
          ),
          TextButton(
            onPressed: () {
              if (commentController.text.trim().isEmpty) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(content: Text("comment_required".tr())),
                );
                return;
              }
              Navigator.of(ctx).pop(true);
            },
            child: Text("yes".tr()),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final api = ApiHelper();

      final body = {
        "client_id": widget.clientid,
        "phone_number": phoneId.replaceAll(RegExp(r'[+\s]+'), '').substring(3),
        "comment": commentController.text.trim(),
      };

      final response = await api.post('/reference/phone/delete_requests', body);

      Navigator.of(context).pop();

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("phone_delete_request_sent".tr())),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("${'error_code'.tr()}: ${response.statusCode}"),
          ),
        );
      }
    } catch (e) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("${'error_occurred'.tr()}: $e")));
    }
  }

  void checkDetourStatus() {
    clientData?.forEach((key, value) {
      // Har bir balance_amount ni number formatga o'tkazib, yig'indisini hisoblash
      double totalBalance = 0;
      if (key == 'contracts' && value is List) {
        for (var contract in value) {
          final balance =
              double.tryParse(contract['balance_amount'].toString()) ?? 0;
          totalBalance += balance;
        }

        if (totalBalance == 0.0) {
          setState(() {
            _isDetour = true;
          });
        }
      }
    });
  }

  Future<void> _checkAudioRequired() async {
    // contracts ro'yxatini oling
    final contracts = clientData?['contracts'] ?? [];
    print('contracts');
    print(clientData);
    final companyIds = contracts
        .map<int>((c) => c['company_id'] as int)
        .toList();
    showRecordingConfirmation = await CheckSyncService()
        .fetchAudioRequiredStatus(companyIds);
    print('test ');
    print(showRecordingConfirmation);
    setState(() {});
  }

  Future<void> _showAudioSavedDialog(String filePath) async {
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(Icons.check_circle, color: Colors.green, size: 48),
        title: Text(
          'audio_saved_successfully'.tr(),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Send to server button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  Navigator.pop(dialogContext);

                  // Show loading
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (ctx) =>
                        Center(child: CircularProgressIndicator()),
                  );

                  // Upload audio
                  final file = File(filePath);
                  final success = await AudioUploadService().uploadAudio(
                    file,
                    clientId: widget.clientid,
                  );

                  if (!mounted) return;
                  Navigator.pop(context); // Close loading

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success
                            ? 'audio_upload_success'.tr()
                            : 'audio_upload_error'.tr(),
                      ),
                      backgroundColor: success ? Colors.green : Colors.red,
                    ),
                  );
                },
                icon: Icon(Icons.cloud_upload),
                label: Text('send_to_server'.tr()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            SizedBox(height: 12),

            // Go to audio list button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => AudioListPage()),
                  );
                },
                icon: Icon(Icons.list),
                label: Text('go_to_audio_list'.tr()),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            SizedBox(height: 12),

            // Close button
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text('close'.tr()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndSaveAudioFile() async {
    try {
      // Use file picker to select any audio file from device
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['mp3', 'wav', 'ogg', 'm4a', 'aac', 'flac'],
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) {
        // User cancelled the picker
        return;
      }

      final pickedFile = result.files.first;

      // Validate file size (max 10 MB)
      const maxSizeInBytes = 10 * 1024 * 1024; // 10 MB
      if (pickedFile.size > maxSizeInBytes) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${'audio_file_too_large'.tr()} (${(pickedFile.size / (1024 * 1024)).toStringAsFixed(2)} MB)',
            ),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Validate file extension
      final allowedExtensions = ['mp3', 'wav', 'ogg', 'm4a', 'aac', 'flac'];
      final fileExtension = pickedFile.extension?.toLowerCase();

      if (fileExtension == null || !allowedExtensions.contains(fileExtension)) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('invalid_audio_format'.tr()),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Convert to File object
      final sourceFile = File(pickedFile.path!);

      if (!await sourceFile.exists()) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('audio_file_not_found'.tr()),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Save to recordings directory with proper naming
      final dir = await getApplicationDocumentsDirectory();
      final recordingsDir = Directory('${dir.path}/recordings');

      if (!await recordingsDir.exists()) {
        await recordingsDir.create(recursive: true);
      }

      // Create filename: ClientName_ClientID_timestamp.extension
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final clientName =
          clientData?['full_name']?.replaceAll(' ', '_') ?? 'Unknown';
      final newFileName =
          '${clientName}_${widget.clientid}_$timestamp.$fileExtension';
      final destFile = File('${recordingsDir.path}/$newFileName');

      // Copy file to recordings directory
      await sourceFile.copy(destFile.path);

      // Save to database
      final dbHelper = DatabaseHelperFour.instance;
      await dbHelper.insertAudio({
        'file_path': destFile.path,
        'file_name': newFileName,
        'client_id': widget.clientid,
        'client_name': clientName,
        'file_size': pickedFile.size,
        'file_extension': fileExtension,
        'created_at': DateTime.now().toIso8601String(),
        'status': 0, // 0 = not uploaded
      });

      if (!mounted) return;

      // Show dialog with 3 buttons
      await _showAudioSavedDialog(destFile.path);
    } catch (e) {
      debugPrint('Error saving audio file: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('audio_save_error'.tr()),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return ValueListenableBuilder<bool>(
      valueListenable: BackgroundAudioRecorder.isRecordingNotifier,
      builder: (context, isRecording, child) {
        return PopScope(
          canPop: false, // Always intercept back button
          onPopInvokedWithResult: (didPop, result) async {
            if (didPop) return;
            if (!mounted) return;

            // If recording is active, show confirmation dialog
            if (isRecording) {
              final shouldSave = await _showStopRecordingDialog(context);
              if (shouldSave == true && mounted) {
                // Stop and save recording (same as tapping floating indicator and saving)
                final recorderService = AudioRecorderService();
                await recorderService.stopRecording();
                await BackgroundAudioRecorder.cancelRecording();

                if (mounted && Navigator.canPop(context)) {
                  Navigator.of(context).pop();
                }
              }
            } else {
              // No recording, allow navigation
              if (mounted && Navigator.canPop(context)) {
                Navigator.of(context).pop();
              }
            }
          },
          child: child!,
        );
      },
      child: Scaffold(
        backgroundColor: Colors.grey.shade100,
        appBar: AppBar(
          title: Text(
            'user_information'.tr(),
            style: TextStyle(fontWeight: FontWeight.w500),
          ),
          centerTitle: true,
        ),
        body: clientData == null
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const SizedBox(width: 8.0),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  SizedBox(
                                    width: 250,
                                    child: Text(
                                      clientData!['full_name'] ??
                                          'no_data'.tr(),
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      softWrap: true,
                                      overflow: TextOverflow.visible,
                                    ),
                                  ),
                                  const SizedBox(width: 8.0),
                                  CircleAvatar(
                                    radius: 30,
                                    backgroundColor: Color(0xFFDCDFE4),
                                    child: Text(
                                      _getInitials(clientData!['full_name']),
                                      style: const TextStyle(
                                        color: Color(0xFF172B4D),
                                        fontSize: 20,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16.0),
                    Padding(
                      padding: const EdgeInsets.all(5),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            RichTextWidget(
                              label: 'passport_title'.tr(),
                              value:
                                  formatPassportSeria(
                                    clientData?['passport_seria'],
                                  ) ??
                                  'no_data'.tr(),
                            ),
                            const SizedBox(height: 8.0),
                            RichTextWidget(
                              label: 'pinfl_title'.tr(),
                              value: clientData?['pinfl'] ?? 'no_data'.tr(),
                            ),
                            const SizedBox(height: 8.0),
                            RichTextWidget(
                              label: 'adress'.tr(),
                              value: clientData?['address'] ?? 'no_data'.tr(),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      'client_phone_number'.tr(),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      margin: const EdgeInsets.only(top: 10),
                      child: Column(
                        children: [
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: clientData!['phones'].length,
                            itemBuilder: (context, index) {
                              final phone = clientData!['phones'][index];
                              return _buildPhoneNumberRow(
                                '+998${phone['phone']}',
                                phone['name'] ?? 'no_data'.tr(),
                              );
                            },
                          ),
                          TextButton(
                            onPressed: _addPhoneNumber,
                            child: Text('add_new_phone_number'.tr()),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18.0),
                    InkWell(
                      onTap: _isDetour
                          ? null
                          : () {
                              final phones = (clientData?['phones'] ?? []);
                              _showBottomSheet(context, phones);
                            },
                      child: Column(
                        children: [
                          // Birinchi button - Form to'ldirish
                          InkWell(
                            onTap: _isDetour
                                ? null
                                : () {
                                    _showBottomSheet(
                                      context,
                                      clientData!['phones'],
                                    );
                                    // Navigator.push(context, MaterialPageRoute(builder: (context) => FormPage()));
                                  },
                            borderRadius: BorderRadius.circular(12),
                            splashColor: Colors.blue.withOpacity(0.1),
                            highlightColor: Colors.blue.withOpacity(0.05),
                            child: Container(
                              height: 40,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: _isDetour
                                    ? Colors.grey.shade300
                                    : Colors.white,
                                border: Border.all(
                                  width: 1,
                                  color: Color(0xFFDCDFE4),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "fill_out_form".tr(),
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      color: _isDetour
                                          ? Colors.grey
                                          : AppColors.textColorBlack,
                                    ),
                                  ),
                                  Icon(
                                    Icons.navigate_next,
                                    color: _isDetour
                                        ? Colors.grey
                                        : AppColors.textColorBlack,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          SizedBox(height: 12),

                          // Ikkinchi button - Audio yozish
                          if (showRecordingConfirmation)
                            InkWell(
                              onTap: _isDetour
                                  ? null
                                  : () async {
                                      // Show confirmation dialog and start background recording
                                      await BackgroundAudioRecorder.showRecordingConfirmation(
                                        context,
                                        clientName: clientData!['full_name'],
                                        clientId: widget.clientid,
                                      );
                                    },
                              borderRadius: BorderRadius.circular(12),
                              splashColor: Colors.red.withOpacity(0.1),
                              highlightColor: Colors.red.withOpacity(0.05),
                              child: Container(
                                height: 40,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  color: _isDetour
                                      ? Colors.grey.shade300
                                      : Colors.white,
                                  border: Border.all(
                                    width: 1,
                                    color: Color(0xFFDCDFE4),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.mic,
                                      color: _isDetour
                                          ? Colors.grey
                                          : Colors.red,
                                      size: 20,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      "audio_record"
                                          .tr(), // Yoki "Ovozli xabar"
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w500,
                                        color: _isDetour
                                            ? Colors.grey
                                            : AppColors.textColorBlack,
                                      ),
                                    ),
                                    Icon(
                                      Icons.navigate_next,
                                      color: _isDetour
                                          ? Colors.grey
                                          : AppColors.textColorBlack,
                                      size: 20,
                                    ),
                                  ],
                                ),
                              ),
                            ),

                          SizedBox(height: 12),

                          // Uchinchi button - Audio yuklash (telefon xotirasidan)
                          // InkWell(
                          //   onTap: () async {
                          //     await _pickAndSaveAudioFile();
                          //   },
                          //   borderRadius: BorderRadius.circular(12),
                          //   splashColor: Colors.orange.withValues(alpha: 0.1),
                          //   highlightColor: Colors.orange.withValues(
                          //     alpha: 0.05,
                          //   ),
                          //   child: Container(
                          //     height: 40,
                          //     width: double.infinity,
                          //     decoration: BoxDecoration(
                          //       borderRadius: BorderRadius.circular(12),
                          //       color: Colors.white,
                          //       border: Border.all(
                          //         width: 1,
                          //         color: Color(0xFFDCDFE4),
                          //       ),
                          //     ),
                          //     child: Row(
                          //       mainAxisAlignment: MainAxisAlignment.center,
                          //       children: [
                          //         Icon(
                          //           Icons.audio_file,
                          //           color: Colors.orange,
                          //           size: 20,
                          //         ),
                          //         SizedBox(width: 8),
                          //         Text(
                          //           "select_audio_file".tr(),
                          //           style: TextStyle(
                          //             fontSize: 15,
                          //             fontWeight: FontWeight.w500,
                          //             color: AppColors.textColorBlack,
                          //           ),
                          //         ),
                          //         Icon(
                          //           Icons.navigate_next,
                          //           color: AppColors.textColorBlack,
                          //           size: 20,
                          //         ),
                          //       ],
                          //     ),
                          //   ),
                          // ),

                          SizedBox(height: 12),

                          // To'rtinchi button - Check yuklash
                          InkWell(
                            onTap: () async {
                              await _uploadCheckFiles();
                            },
                            borderRadius: BorderRadius.circular(12),
                            splashColor: AppColors.primaryColor.withOpacity(
                              0.1,
                            ),
                            highlightColor: AppColors.primaryColor.withOpacity(
                              0.05,
                            ),
                            child: Container(
                              height: 40,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: Colors.white,
                                border: Border.all(
                                  width: 1,
                                  color: Color(0xFFDCDFE4),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.file_upload_outlined,
                                    color: AppColors.primaryColor,
                                    size: 20,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    "check_loading".tr(),
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textColorBlack,
                                    ),
                                  ),
                                  Icon(
                                    Icons.navigate_next,
                                    color: AppColors.textColorBlack,
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          SizedBox(height: 12),

                          // Beshinchi button - Tree Actions
                          InkWell(
                            onTap: () {
                              TreeActionsBottomSheet.show(
                                context,
                                clientId: widget.clientid,
                                contractId:
                                    clientData?['contracts']?.isNotEmpty == true
                                    ? clientData!['contracts'][0]['id']
                                    : null,
                                contractNumber:
                                    clientData?['contracts']?.isNotEmpty == true
                                    ? clientData!['contracts'][0]['contract_number']
                                    : null,
                                companyId:
                                    clientData?['contracts']?.isNotEmpty == true
                                    ? (clientData!['contracts'][0]['company_id'] ??
                                          0)
                                    : 0,
                              );
                            },
                            borderRadius: BorderRadius.circular(12),
                            splashColor: Colors.purple.withOpacity(0.1),
                            highlightColor: Colors.purple.withOpacity(0.05),
                            child: Container(
                              height: 40,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: Colors.white,
                                border: Border.all(
                                  width: 1,
                                  color: Color(0xFFDCDFE4),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.account_tree_outlined,
                                    color: Colors.purple,
                                    size: 20,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    """tree_actions""".tr(),
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textColorBlack,
                                    ),
                                  ),
                                  Icon(
                                    Icons.navigate_next,
                                    color: AppColors.textColorBlack,
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16.0),
                    // Shartnomalar
                    Text(
                      'contracts'.tr(),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      margin: const EdgeInsets.only(top: 10),
                      child: ClientListItem(
                        client: clientData!,
                        clientId: widget.clientid,
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    if (detourData != null && detourData!.isNotEmpty) ...[
                      Text(
                        'traversal_history'.tr(),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8.0),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        margin: const EdgeInsets.only(top: 10),
                        child: DetourListItem(detour: detourData!),
                      ),
                    ],
                  ],
                ),
              ),
      ),
    );
  }

  void _showBottomSheet(BuildContext context, List<dynamic> phone) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return _FormBottomSheet(id: widget.clientid, phoneNumber: phone);
      },
    );
  }

  Widget _buildPhoneNumberRow(String phoneNumber, String name) {
    return GestureDetector(
      onTap: () => _makePhoneCall(phoneNumber),
      child: Container(
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(0),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              blurRadius: 0,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formatPhoneNumber(phoneNumber),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.blueAccent,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.telegram, color: Colors.blue),
                  onPressed: () => _openTelegram(phoneNumber),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.blue),
                  onPressed: () => deletePhoneNumber(context, phoneNumber),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _openTelegram(String phoneNumber) async {
    final telegramUrl = Uri.parse('https://t.me/$phoneNumber');

    if (await canLaunchUrl(telegramUrl)) {
      await launchUrl(telegramUrl, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch $telegramUrl';
    }
  }

  String _getInitials(String? fullName) {
    if (fullName == null) return '';
    final names = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((n) => n.isNotEmpty)
        .toList();
    if (names.isEmpty) return '';
    if (names.length == 1) return names[0][0].toUpperCase();
    return '${names[0][0]}${names[1][0]}'.toUpperCase();
  }

  Future<bool?> _showStopRecordingDialog(BuildContext dialogContext) async {
    if (!mounted) return false;

    return showDialog<bool>(
      context: dialogContext,
      builder: (context) => AlertDialog(
        icon: Icon(Icons.save_rounded, color: AppColors.primaryColor, size: 48),
        title: Text('audio_recording_active'.tr(), textAlign: TextAlign.center),
        content: Text(
          'save_recording_to_navigate'.tr(),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (Navigator.canPop(context)) {
                Navigator.pop(context, false);
              }
            },
            child: Text('cancel'.tr()),
          ),
          FilledButton.icon(
            onPressed: () {
              if (Navigator.canPop(context)) {
                Navigator.pop(context, true);
              }
            },
            icon: const Icon(Icons.check_rounded, size: 20),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
            ),
            label: Text('save_and_exit'.tr()),
          ),
        ],
      ),
    );
  }
}

class _FormBottomSheet extends StatefulWidget {
  final int id;
  List<dynamic> phoneNumber;

  _FormBottomSheet({super.key, required this.id, required this.phoneNumber});

  @override
  State<_FormBottomSheet> createState() => _FormBottomSheetState();
}

class _FormBottomSheetState extends State<_FormBottomSheet> {
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;
  String? _selectedStatus;
  String? _selectedPhone;
  String? _selectedStatusId;
  bool isLoading = false;
  final TextEditingController _eventdataconroller = TextEditingController();
  final TextEditingController _eventCommentaryconroller =
      TextEditingController();
  final DatabaseHelperThree _databaseHelper = DatabaseHelperThree.instance;
  final List<File> _images = [];
  ResultModel? clientResult;
  final _eventnameController = TextEditingController();
  final _eventphonenumberController = TextEditingController();

  final List<Map<String, dynamic>> _statusList = [
    {'id': 0, 'name': 'promises_to_pay'.tr()},
    {'id': 1, 'name': 'client_died'.tr()},
    {'id': 2, 'name': 'not_client_died'.tr()},
    {'id': 3, 'name': 'not_house'.tr()},
  ];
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

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    });
    // fetchResult();
  }
  // Future<void> fetchResult() async {
  //   final api = ApiHelper();
  //   final response = await api.get('/calls/tasks/types?origin=hard');
  //
  //   if (response.statusCode == 200) {
  //     final data = jsonDecode(response.body);
  //     final homeModel = ResultModel.fromJson(data);
  //
  //     setState(() {
  //       clientResult = homeModel;
  //     });
  //
  //   } else {
  //     throw Exception('Failed to load client');
  //   }
  // }

  void _showStatusDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "select_status".tr(),
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ..._statusList.map((status) {
                return ListTile(
                  title: Text(status['name']),
                  onTap: () {
                    setState(() {
                      _selectedStatus = status['name'];
                      _selectedStatusId = status['id'];
                    });
                    Navigator.pop(context);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _showPhoneDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "select_phone".tr(),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ListView.builder(
                shrinkWrap: true,
                itemCount: widget.phoneNumber.length,
                itemBuilder: (context, index) {
                  final rawPhone =
                      widget.phoneNumber[index]['phone']; // "901234567"

                  final phone = formatPhone(rawPhone);

                  return ListTile(
                    title: Text(phone),
                    onTap: () {
                      setState(() {
                        _selectedPhone = phone;
                      });
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showResultDialog() async {
    String? storedLanguage = await getLanguage();

    String matchLocale;
    switch (storedLanguage) {
      case 'uz':
        matchLocale = 'uz';
        break;
      case 'uk':
        matchLocale = 'uz_cyrl';
        break;
      case 'ru':
        matchLocale = 'ru';
        break;
      case 'en':
      default:
        matchLocale = 'ru';
    }

    final translations = await DatabaseStatusHelper.instance
        .fetchTranslationsByLocale(matchLocale);

    if (translations.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("data_not_found".tr())));
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        final maxHeight = MediaQuery.of(context).size.height * 0.8;

        return Padding(
          padding: MediaQuery.of(context).viewInsets,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxHeight),
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "select_status".tr(),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Flexible(
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: translations.length,
                          itemBuilder: (context, index) {
                            final item = translations[index];
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ListTile(
                                  title: Text(item.description),
                                  onTap: () {
                                    setState(() {
                                      _selectedStatus = item.description;
                                      _selectedStatusId = item.taskTypeName;
                                    });
                                    Navigator.pop(context);
                                  },
                                ),
                                const Divider(thickness: 1, height: 5),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _focusNode.dispose();
    DatabaseHelperThree.instance.closeDatabase();
    super.dispose();
  }

  final maskFormatter = MaskTextInputFormatter(
    mask: '(##) ### ## ##',
    filter: {"#": RegExp(r'[0-9]')},
  );

  Future<List<String>> convertImagesToBase64(List<File> images) async {
    List<String> base64Images = [];

    for (File image in images) {
      File file = File(image.path);
      List<int> imageBytes = await file.readAsBytes();
      String base64String = base64Encode(imageBytes);
      base64Images.add(base64String);
    }

    return base64Images;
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
              "fill_form".tr(),
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            GestureDetector(
              onTap: () async {
                final translations = await DatabaseStatusHelper.instance
                    .fetchTranslations();

                if (translations.isNotEmpty) {
                  _showResultDialog();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("data_not_found".tr())),
                  );
                }
              },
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
                      _selectedStatus ?? "select_status".tr(),
                      style: TextStyle(
                        fontSize: 14,
                        color: _selectedStatus == null
                            ? Colors.grey
                            : Colors.black,
                      ),
                    ),
                    const Icon(Icons.arrow_drop_down, color: Colors.grey),
                  ],
                ),
              ),
            ),
            SizedBox(height: 8),
            if (_selectedStatusId == "promised_payment" ||
                _selectedStatusId == "client_dead")
              _buildTextField("form_name".tr(), _eventnameController),
            SizedBox(height: 8),
            if (_selectedStatusId == "promised_payment" ||
                _selectedStatusId == "client_dead")
              _buildTextPhoneField(_eventphonenumberController),

            if (_selectedStatusId == "promised_payment")
              _buildDatePickers(_eventdataconroller),

            const SizedBox(height: 16),

            Row(
              children: [
                Text(
                  "comment".tr(),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const Text(
                  "*",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            TextField(
              focusNode: _focusNode,
              maxLines: 4,
              controller: _eventCommentaryconroller,
              decoration: InputDecoration(
                hintText: "write_comment".tr(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: _isFocused ? Colors.blue : Colors.grey.shade400,
                    width: 1,
                  ),
                ),
              ),
              onTapOutside: (event) {
                FocusManager.instance.primaryFocus?.unfocus();
              },
            ),
            const SizedBox(height: 16),

            /// Rasmlar
            ///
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
                  onTap: () async {
                    final File? newImage = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const FullScreenCameraPage(),
                      ),
                    );

                    if (newImage != null) {
                      setState(() {
                        _images.add(newImage);
                      });
                    }
                  },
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

            /// Button
            BlocListener<FormBloc, FormAddState>(
              listener: (context, state) async {
                if (state is FormFailure) {
                  setState(() {
                    isLoading = false;
                  });
                  ErrorMessage.show(context, state.error);
                } else if (state is FormLoading) {
                  setState(() {
                    isLoading = true;
                  });
                } else if (state is FormSuccess) {
                  setState(() {
                    isLoading = false;
                  });
                  SuccessMessage.show(context, "succes_message_form".tr());
                  showLocalNotification(
                    title: "Diqqat!",
                    body: "✅ Obxod ${widget.id} serverga yuborildi.",
                  );
                  Navigator.pop(context);
                }
              },
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF5E4DB2),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: isLoading
                            ? null
                            : () async {
                                if (_selectedStatusId == "promised_payment" ||
                                    _selectedStatusId == "client_dead") {
                                  if (_eventphonenumberController
                                      .text
                                      .isEmpty) {
                                    ErrorMessage.show(
                                      context,
                                      "form_phone_required".tr(),
                                    );
                                    return;
                                  }
                                  if (_eventnameController.text.isEmpty) {
                                    ErrorMessage.show(
                                      context,
                                      "form_name_required".tr(),
                                    );
                                    return;
                                  }
                                }

                                if (_selectedStatusId == 0 &&
                                    (_eventdataconroller.text.trim().isEmpty)) {
                                  ErrorMessage.show(
                                    context,
                                    "select_date_massage".tr(),
                                  );
                                  return;
                                }

                                if (_eventCommentaryconroller.text
                                    .trim()
                                    .isEmpty) {
                                  ErrorMessage.show(
                                    context,
                                    "comment_required".tr(),
                                  );
                                  return;
                                }

                                if (_images.isEmpty) {
                                  ErrorMessage.show(
                                    context,
                                    "upload_image_required".tr(),
                                  );
                                  return;
                                }

                                setState(() {
                                  isLoading = true;
                                });

                                Location location = Location();
                                bool serviceEnabled;
                                PermissionStatus permissionGranted;
                                LocationData locationData;

                                try {
                                  serviceEnabled = await location
                                      .serviceEnabled();
                                  if (!serviceEnabled) {
                                    serviceEnabled = await location
                                        .requestService();
                                    if (!serviceEnabled) {
                                      setState(() {
                                        isLoading = false;
                                      });
                                      ErrorMessage.show(
                                        context,
                                        "location_service_disabled".tr(),
                                      );
                                      return;
                                    }
                                  }

                                  permissionGranted = await location
                                      .hasPermission();
                                  if (permissionGranted ==
                                      PermissionStatus.denied) {
                                    permissionGranted = await location
                                        .requestPermission();
                                    if (permissionGranted !=
                                        PermissionStatus.granted) {
                                      setState(() {
                                        isLoading = false;
                                      });
                                      ErrorMessage.show(
                                        context,
                                        "location_permission_denied".tr(),
                                      );
                                      return;
                                    }
                                  }

                                  locationData = await location
                                      .getLocation()
                                      .timeout(
                                        Duration(seconds: 30),
                                        onTimeout: () {
                                          throw Exception("Location timeout");
                                        },
                                      );
                                } catch (e) {
                                  setState(() {
                                    isLoading = false;
                                  });
                                  ErrorMessage.show(
                                    context,
                                    "location_error".tr(),
                                    duration: Duration(seconds: 10),
                                  );
                                  return;
                                }
                                String cleanPhoneNumber(String input) {
                                  return input.replaceAll(
                                    RegExp(r'[^0-9]'),
                                    '',
                                  );
                                }

                                String submittedAt = DateFormat(
                                  'yyyy-MM-dd HH:mm:ss',
                                ).format(DateTime.now());
                                List<String> base64Images =
                                    await convertImagesToBase64(_images);
                                List<String> imagePaths = _images
                                    .map((image) => image.path)
                                    .toList();

                                DateTime? parsedDate;

                                await _databaseHelper.insertForm(
                                  FormlocalModel(
                                    // statusId: int.parse(_selectedStatusId.toString()),
                                    images: _images
                                        .map((image) => image.path)
                                        .toList(),
                                    commentary: _eventCommentaryconroller.text,
                                    latitude: locationData.latitude!,
                                    longitude: locationData.longitude!,
                                    eventDate: _eventdataconroller.text,
                                    submittedAt: submittedAt,
                                    id: widget.id,
                                    isfailed: 0,
                                    phone: cleanPhoneNumber(
                                      _eventphonenumberController.text,
                                    ),
                                    name: _selectedStatusId,
                                    user_name: _eventnameController.text,
                                  ),
                                );

                                if (context.mounted) {
                                  SuccessMessage.show(
                                    context,
                                    "succes_message_form_local".tr(),
                                  );
                                  _databaseHelper.checkDatabase();
                                  SyncServiceThree().start(context);
                                  print("time:$submittedAt");
                                }
                                setState(() {
                                  isLoading = false;
                                });
                                Navigator.pop(context);
                                // }
                              },
                        child: Text(
                          "form_button_text".tr(),
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String hintText, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: TextField(
        controller: controller,
        // inputFormatters: [
        //   FilteringTextInputFormatter.digitsOnly,
        //   LengthLimitingTextInputFormatter(9),
        //   maskFormatter,
        // ],
        keyboardType: TextInputType.text,
        style: TextStyle(
          color: Color(0xFF171717),
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(
          border: InputBorder.none,
          fillColor: Colors.white,
          prefixIconConstraints: BoxConstraints(minWidth: 0, minHeight: 0),
          hintText: hintText,
          hintStyle: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            fontFamily: "Inter",
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade400),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Color(0xFF5E4DB2)),
          ),
        ),
        onChanged: (text) {
          // When 9 characters are entered, move to the next field
          if (text.length == 14) {
            // FocusScope.of(context).requestFocus(_eventDescriptionFocusNode);
          }
        },
      ),
    );
  }

  Widget _buildTextPhoneField(TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: TextField(
        controller: controller,
        // inputFormatters: [
        //   FilteringTextInputFormatter.digitsOnly,
        //   LengthLimitingTextInputFormatter(9),
        //   maskFormatter,
        // ],
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(9),
          maskFormatter,
        ],
        keyboardType: TextInputType.phone,
        style: TextStyle(
          color: Color(0xFF171717),
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(
          border: InputBorder.none,
          fillColor: Colors.white,
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 15, right: 4),
            child: Text(
              "+998",
              style: TextStyle(
                color: Color(0xFF737373),
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          prefixIconConstraints: BoxConstraints(minWidth: 0, minHeight: 0),
          // hintText: hintText,
          hintStyle: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            fontFamily: "Inter",
          ),

          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade400),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Color(0xFF5E4DB2)),
          ),
        ),
        onChanged: (text) {
          // When 9 characters are entered, move to the next field
          if (text.length == 14) {
            // FocusScope.of(context).requestFocus(_eventDescriptionFocusNode);
          }
        },
      ),
    );
  }

  Widget _buildDatePickers(TextEditingController startDateController) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "act_filter_date".tr(),
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 4),
              _buildDateField(startDateController),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDateField(TextEditingController controller) {
    return GestureDetector(
      onTap: () => _showDatePicker(context, controller),
      child: AbsorbPointer(
        child: TextField(
          controller: controller,
          readOnly: true,
          decoration: InputDecoration(
            hintText: "data_picker_placeholder".tr(),
            hintStyle: TextStyle(
              fontFamily: "Inter",
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(width: 1),
            ),
            border: InputBorder.none,
          ),
        ),
      ),
    );
  }

  void _showDatePicker(BuildContext context, TextEditingController controller) {
    DateTime selectedDate = DateTime.now();
    Locale currentLocale = context.locale;
    String languageCode = currentLocale.languageCode;

    String pickerLanguageCode = languageCode == 'uk' ? 'ru' : languageCode;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      isDismissible: false,
      enableDrag: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return WillPopScope(
          onWillPop: () async => false,
          child: Localizations.override(
            context: context,
            locale: Locale(pickerLanguageCode),
            child: Builder(
              builder: (context) {
                return SizedBox(
                  height: 350,
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const SizedBox(width: 48),
                          Text(
                            "write_date".tr(),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: Icon(Icons.close),
                          ),
                        ],
                      ),
                      Expanded(
                        child: CupertinoDatePicker(
                          mode: CupertinoDatePickerMode.date,
                          initialDateTime: selectedDate,
                          onDateTimeChanged: (DateTime newDate) {
                            selectedDate = newDate;
                          },
                        ),
                      ),
                      Ink(
                        child: InkWell(
                          onTap: () {
                            String formattedDate = DateFormat(
                              'yyyy-MM-dd',
                              pickerLanguageCode,
                            ).format(selectedDate);
                            controller.text = formattedDate;
                            Navigator.pop(context);
                          },
                          child: Padding(
                            padding: const EdgeInsets.only(
                              left: 16.0,
                              right: 16,
                              bottom: 10,
                            ),
                            child: Container(
                              height: 40,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: Colors.red,
                              ),
                              child: Center(
                                child: Text(
                                  "language_button".tr(),
                                  style: TextStyle(
                                    fontSize: 17,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  String formatDateToUzbek(DateTime date) {
    List<String> uzbekMonths = [
      "Yanvar",
      "Fevral",
      "Mart",
      "Aprel",
      "May",
      "Iyun",
      "Iyul",
      "Avgust",
      "Sentabr",
      "Oktabr",
      "Noyabr",
      "Dekabr",
    ];

    return "${date.day.toString().padLeft(2, '0')} ${uzbekMonths[date.month - 1]} ${date.year}";
  }
}

/// Dialog to select audio file for upload
class DetourListItem extends StatelessWidget {
  final List<dynamic> detour;

  const DetourListItem({super.key, required this.detour});

  Widget _buildDetourCard(
    Map<String, dynamic> detour,
    NumberFormat formatter,
    DateFormat dateFormatter,
    BuildContext context,
    bool isLastItem,
  ) {
    IconData getIcon(String type) {
      switch (type) {
        case 'location':
          return Icons.location_on;
        case 'comment':
          return Icons.comment;
        case 'photo':
          return Icons.photo;
        case 'time':
          return Icons.access_time;
        default:
          return Icons.info;
      }
    }

    Future<void> openLocation(String latitude, String longitude) async {
      final url = 'https://yandex.uz/maps/?text=$latitude,$longitude';
      final location = Uri.parse(url);

      if (await canLaunchUrl(location)) {
        await launchUrl(location, mode: LaunchMode.externalApplication);
      } else {
        throw 'Could not launch $location';
      }
    }

    String formatDate(String? date) {
      if (date == null || date.isEmpty) {
        return '';
      }
      try {
        return DateFormat('dd.MM.yyyy HH:mm').format(DateTime.parse(date));
      } catch (e) {
        return '';
      }
    }

    Map<String, String> typeTranslations = {
      'location': 'location'.tr(),
      'comment': 'comment'.tr(),
      'photo': 'phote'.tr(),
      'time': 'time'.tr(),
      'default': 'info'.tr(),
    };
    String translete(String? title) {
      return typeTranslations[title] ?? 'Информация';
    }

    return GestureDetector(
      child: Container(
        color: Colors.white,
        margin: const EdgeInsets.symmetric(vertical: 8.0),
        child: Padding(
          padding: const EdgeInsets.all(1.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  CircleAvatar(
                    radius: 20,
                    child: Icon(getIcon(detour["type"]), color: Colors.black),
                  ),
                  if (!isLastItem)
                    Align(
                      alignment: Alignment.center,
                      child: Container(
                        margin: EdgeInsets.only(top: 10),
                        width: 2,
                        height: detour["type"] == "photo" ? 50 : 20,
                        color: Colors.grey,
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      translete(detour["type"]),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      formatDate(detour["updated_at"]),
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                    if (detour["type"] == "location")
                      GestureDetector(
                        onTap: () {
                          final latitude = detour["data1"];
                          final longitude = detour["data2"];
                          if (latitude != null && longitude != null) {
                            openLocation(latitude, longitude);
                          }
                        },
                        child: Text(
                          "${detour["data1"] ?? ''} - ${detour["data2"] ?? ''}",
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.blue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    if (detour["type"] == "photo")
                      GestureDetector(
                        onTap: () {
                          if (detour["data1"] != null) {
                            FullScreenImageViewer.show(
                              context,
                              imageUrl: detour["data1"],
                            );
                          }
                        },
                        child: Image.network(
                          detour["data1"] ?? '',
                          width: 100,
                          height: 50,
                          fit: BoxFit.cover,
                        ),
                      ),
                    if (detour["type"] == "comment")
                      Text(
                        detour["data1"] ?? 'No data available',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                    if (detour["type"] == "time")
                      Text(
                        DateFormat(
                              'dd.MM.yyyy',
                            ).format(DateTime.parse(detour["data1"] ?? '')) ??
                            'No data available',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black54,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat('#,##0.00', 'ru_RU');
    final dateFormatter = DateFormat('dd.MM.yyyy HH:MM');

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: detour.length,
      itemBuilder: (context, index) {
        final detourItem = detour[index];
        final isLastItem = index == detour.length - 1;

        return _buildDetourCard(
          detourItem,
          formatter,
          dateFormatter,
          context,
          isLastItem,
        );
      },
    );
  }
}

class ClientListItem extends StatelessWidget {
  final Map<String, dynamic> client;
  final int? clientId;

  const ClientListItem({super.key, required this.client, this.clientId});

  String _buildContractNumberText(
    Map<String, dynamic> contract,
    BuildContext context,
  ) {
    final contractNumber = contract["contract_number"] ?? '';
    final startDate = contract["start_date"] ?? '';

    if (contractNumber.isNotEmpty && startDate.isNotEmpty) {
      // Tilni aniqlash
      final currentLocale = context.locale.languageCode;

      if (currentLocale == 'uz' || currentLocale == 'uk') {
        // O'zbek tillarida (lotin va kirill) - oxirida
        return "${_formatDate(startDate)} ${'from'.tr()} $contractNumber";
      } else {
        // Rus va ingliz tillarida - o'rtada
        return "$contractNumber ${'from'.tr()} ${_formatDate(startDate)}";
      }
    } else if (contractNumber.isNotEmpty) {
      return contractNumber;
    } else if (startDate.isNotEmpty) {
      return _formatDate(startDate);
    } else {
      return '';
    }
  }

  // Har bir shartnomani formatlash uchun yordamchi funksiya
  Widget _buildContractCard(
    Map<String, dynamic> contract,
    NumberFormat formatter,
    DateFormat dateFormatter,
    BuildContext context,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ContractScreen(
              contractId: contract["id"] ?? 'N/A',
              clientId: clientId,
            ),
          ),
        );
      },
      child: Card(
        color: Colors.white,
        margin: const EdgeInsets.symmetric(vertical: 8.0),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      _buildContractNumberText(contract, context),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _buildInfoRow(
                "sum_of_contract".tr(),
                "${_formatNumber(contract["contract_amount"]!)} ${"sum".tr()}",
              ),
              _buildInfoRow(
                "current_delay".tr(),
                "${_formatNumber(contract["current_balance_amount"]!)} ${"sum".tr()}",
              ),
              _buildInfoRow(
                "paid_today_status".tr(),
                "${_formatNumber(contract["total_paid_amount"]!)} ${"sum".tr()}",
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        "need_to_pay".tr(),
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        "${_formatNumber(contract["balance_amount"]!)} ${"sum".tr()}",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                        textAlign: TextAlign.right,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              _buildInfoRow(
                "delay_days".tr(),
                "${contract["overdue_time"]} ${"day".tr()}",
              ),
              _buildInfoRow(
                "sud".tr(),
                contract["is_sud"] == 1 ? "yes".tr() : "no".tr(),
              ),
              if (contract["contract_bank_mfo"] != null &&
                  contract["external_contract_id"] != null)
                GestureDetector(
                  onTap: () {
                    Clipboard.setData(
                      ClipboardData(
                        text:
                            "${contract["contract_bank_mfo"]}${contract["external_contract_id"]}",
                      ),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('bank_account_copied'.tr()),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          "bank_account".tr(),
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black54,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Flexible(
                              child: Text(
                                "${contract["contract_bank_mfo"]}${contract["external_contract_id"]}",
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.right,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(Icons.copy, size: 16, color: Colors.blue),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              if (contract["is_sud"] == 1)
                _buildInfoRow(
                  "sud_costs".tr(),
                  "${contract["costs"]}  ${"sum".tr()}",
                ),
              if (contract['contract_costs'] != null)
                ...contract['contract_costs'].map<Widget>((item) {
                  final num amount = num.tryParse(item['amount']) ?? 0;
                  final num paid = num.tryParse((item['paid_amount'])) ?? 0;
                  final num remaining = amount - paid;
                  final String title = item['name'] == 'mail'
                      ? "remaining_cost"
                      : "court_costs";

                  return _buildInfoRow(
                    title.tr(),
                    "${_formatNumberCost(remaining)} ${"sum".tr()}",
                  );
                }).toList(),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat('#,##0.00', 'ru_RU');
    final dateFormatter = DateFormat('dd/MM/yyyy'); // Sana formati
    final contracts = client['contracts'] ?? []; // Telefonga tekshiruv

    // Agar shartnomalar mavjud bo'lmasa, xabar chiqaradi
    if (contracts.isEmpty) {
      return Card(
        color: Colors.white,
        margin: EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            'no_data'.tr(),
            style: const TextStyle(fontSize: 16.0, color: Colors.grey),
          ),
        ),
      );
    }

    // Har bir shartnomani alohida ko‘rsatish
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: contracts.length,
      itemBuilder: (context, index) {
        final contract = contracts[index];
        return _buildContractCard(contract, formatter, dateFormatter, context);
      },
    );
  }

  String _formatDate(String date) {
    final dateFormatter = DateFormat('dd.MM.yyyy');
    return dateFormatter.format(DateTime.parse(date));
  }

  String _formatNumber(String number) {
    final formatter = NumberFormat('#,##0.00', 'ru_RU');
    return formatter.format(double.parse(number));
  }

  String _formatNumberCost(num number) {
    final formatter = NumberFormat('#,##0.00', 'ru_RU');
    return formatter.format(number);
  }

  Widget _buildInfoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 14, color: Colors.black54),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
