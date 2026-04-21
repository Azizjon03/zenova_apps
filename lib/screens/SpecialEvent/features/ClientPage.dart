import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:legal_mobile/helper/api_helper.dart';
import 'package:legal_mobile/helper/colors.dart';
import 'package:legal_mobile/screens/SpecialEvent/features/bloc/form_event.dart';
import 'package:legal_mobile/screens/SpecialEvent/features/bloc/form_state.dart';
import 'package:legal_mobile/screens/SpecialEvent/model/form_model.dart';
import 'package:legal_mobile/screens/contract_screen.dart';
import 'package:legal_mobile/services/storage_service.dart';
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as path;
import 'package:location/location.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:io';
import 'package:legal_mobile/services/TextStyle.dart';
import 'package:flutter/services.dart';

import '../../../Common/constant_message/constant_message.dart';
import '../../../helper/db_helper.dart';
import '../../internet_check/internet_bloc.dart';
import '../../internet_check/internet_state.dart';
import 'bloc/form_bloc.dart';

class ClientPage extends StatefulWidget {
  final int clientid;

  const ClientPage({super.key, required this.clientid});

  @override
  _ClientScreenState createState() => _ClientScreenState();
}

class _ClientScreenState extends State<ClientPage>
    with SingleTickerProviderStateMixin {
  Map<String, dynamic>? clientData;
  List<dynamic>? detourData = [];
  TabController? _tabController;
  final NumberFormat _numberFormat = NumberFormat('#,##0.00', 'ru_RU');
  final ImagePicker _picker = ImagePicker();
  Database? _database;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    fetchClient();
    fetchDetour();
    _initDatabase();
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  Future<void> fetchClient() async {
    final api = ApiHelper();
    final response = await api.get('/agents/client/events/${widget.clientid}');

    if (response.statusCode == 200) {
      setState(() {
        clientData = jsonDecode(response.body);
      });
    } else {
      throw Exception('Failed to load client');
    }
  }

  Future<void> fetchDetour() async {
    final api = ApiHelper();
    final response = await api.get(
      '/agents/client/${widget.clientid}/log_data',
    );

    if (response.statusCode == 200) {
      setState(() {
        detourData = jsonDecode(response.body);
        print('info log $detourData');
      });
    } else {
      throw Exception('Failed to load client');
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

  Future<void> _addPhoto() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      final directory = await getApplicationDocumentsDirectory();
      final fileName = path.basename(pickedFile.path);
      final savedPath = path.join(directory.path, fileName);
      await pickedFile.saveTo(savedPath);

      final id = await _database?.insert('photos', {
        'clientid': widget.clientid,
        'filepath': savedPath, // Corrected column name
        'created_at': DateTime.now().toIso8601String(), // Corrected column name
        'status': 0, // Corrected column name
      }, conflictAlgorithm: ConflictAlgorithm.replace);

      if (id != null) {
        final List<Map<String, dynamic>> result = await _database!.query(
          'photos',
          where: 'id = ?',
          whereArgs: [id],
        );

        if (result.isNotEmpty) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('nice_photo'.tr())));

          if (await _hasInternetConnection()) {
            final response = await _uploadPhoto(result.first, savedPath);
            if (response.statusCode == 200) {
              await _database?.update(
                'photos',
                {'status': 1},
                where: 'id = ?',
                whereArgs: [id],
              );
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('server_got'.tr())));
            }
          }
        } else {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('error_photo'.tr())));
        }
      }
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

        // Отправка на сервер при наличии интернета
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

  void _addPhoneNumber() {
    showDialog(
      context: context,
      builder: (context) {
        final TextEditingController phoneController = TextEditingController();
        String newPhoneName = '';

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
              ),
              TextField(
                decoration: InputDecoration(labelText: 'name'.tr()),
                onChanged: (value) {
                  newPhoneName = value;
                },
              ),
            ],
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
                final api = ApiHelper();
                final response = await api.post('/clients/add_phone', {
                  'phone': phoneController.text,
                  'name': newPhoneName,
                  'client_id': widget.clientid,
                  'contract_id': clientData!['contracts'][0]['id'],
                  'company_id': clientData!['contracts'][0]['company_id'],
                  'contract_number':
                      clientData!['contracts'][0]['contract_number'],
                });

                if (response.statusCode == 200) {
                  if (!mounted) return;
                  setState(() {
                    clientData!['phones'].add({
                      'phone': phoneController.text,
                      'name': newPhoneName,
                    });
                  });
                  if (!mounted) return;
                  Navigator.of(context).pop();
                } else {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('send_phone_error'.tr())),
                  );
                }
              },
              child: const Text('Добавить'),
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

  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    context.locale;
    return Scaffold(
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
                  // F.I.O va telefon raqami
                  Row(
                    children: [
                      const SizedBox(width: 8.0),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                SizedBox(
                                  width: 250,
                                  child: Text(
                                    clientData!['full_name'] ?? 'no_data'.tr(),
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
                  // Passport, PINFL va boshqa ma'lumotlar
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
                            value: clientData!['passport'] ?? 'no_data'.tr(),
                          ),
                          const SizedBox(height: 8.0),
                          RichTextWidget(
                            label: 'pinfl_title'.tr(),
                            value: clientData!['pinfl'] ?? 'no_data'.tr(),
                          ),
                          const SizedBox(height: 8.0),
                          RichTextWidget(
                            label: 'adress'.tr(),
                            value: clientData!['address'] ?? 'no_data'.tr(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  // Telefon raqam header
                  Text(
                    'client_phone_number'.tr(),
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8.0),
                  // Telefon raqamlar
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
                    onTap: () => _showBottomSheet(context),
                    child: Container(
                      height: 40,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.white,
                        border: Border.all(width: 1, color: Color(0xFFDCDFE4)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "fill_out_form".tr(),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textColorBlack,
                            ),
                          ),
                          Icon(Icons.navigate_next),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16.0),
                  // Shartnomalar
                  Text(
                    'contracts'.tr(),
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8.0),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    margin: const EdgeInsets.only(top: 10),
                    child: ClientListItem(client: clientData!),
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
      bottomNavigationBar: BottomNavigationBar(
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.add_a_photo, color: Colors.black),
            label: 'phote'.tr(),
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.comment, color: Colors.black),
            label: 'comments'.tr(),
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.access_time, color: Colors.black),
            label: 'time'.tr(),
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_location_alt, color: Colors.black),
            label: 'location'.tr(),
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.black,
        selectedLabelStyle: TextStyle(color: Colors.black),
        unselectedLabelStyle: TextStyle(color: Colors.black),
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });

          switch (index) {
            case 0:
              _addPhoto();
              break;
            case 1:
              showCommit();
              break;
            case 2:
              _showTimeDialog();
              break;
            case 3:
              _getCurrentLocation();
              break;
            default:
              print('Неизвестная вкладка выбрана');
          }
        },
      ),
    );
  }

  void _showBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return _FormBottomSheet(id: widget.clientid);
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
            IconButton(
              icon: const Icon(Icons.telegram, color: Colors.blue),
              onPressed: () => _openTelegram(phoneNumber),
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
}

class _FormBottomSheet extends StatefulWidget {
  final int id;

  const _FormBottomSheet({super.key, required this.id});

  @override
  State<_FormBottomSheet> createState() => _FormBottomSheetState();
}

class _FormBottomSheetState extends State<_FormBottomSheet> {
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;
  final List<File> _images = [];
  String? _selectedStatus;
  int? _selectedStatusId;
  bool isLoading = false;
  final TextEditingController _eventdataconroller = TextEditingController();
  final TextEditingController _eventCommentaryconroller =
      TextEditingController();
  final DatabaseHelperThree _databaseHelper = DatabaseHelperThree.instance;

  final List<Map<String, dynamic>> _statusList = [
    {'id': 0, 'name': 'promises_to_pay'.tr()},
    {'id': 1, 'name': 'client_died'.tr()},
    {'id': 2, 'name': 'not_client_died'.tr()},
    {'id': 3, 'name': 'not_house'.tr()},
  ];

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    });
  }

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

  @override
  void dispose() {
    _focusNode.dispose();
    DatabaseHelperThree.instance.closeDatabase();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.camera,
    );

    if (pickedFile != null) {
      setState(() {
        _images.add(File(pickedFile.path));
      });
    }
  }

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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "fill_form".tr(),
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          /// Status tanlash
          GestureDetector(
            onTap: _showStatusDialog,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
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

          /// Sana tanlash
          if (_selectedStatusId == 0) _buildDatePickers(_eventdataconroller),

          const SizedBox(height: 16),

          /// Kommentariya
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

          Flexible(
            child: TextField(
              focusNode: _focusNode,
              maxLines: 4,
              controller: _eventCommentaryconroller,
              decoration: InputDecoration(
                hintText: "write_comment...".tr(),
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
          ),
          const SizedBox(height: 16),

          /// Rasmlar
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
                onTap: _pickImage,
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
                              setState(() {
                                isLoading = true;
                              });

                              Location location = Location();
                              bool serviceEnabled;
                              PermissionStatus permissionGranted;
                              LocationData locationData;

                              serviceEnabled = await location.serviceEnabled();
                              if (!serviceEnabled) {
                                serviceEnabled = await location
                                    .requestService();
                                if (!serviceEnabled) {
                                  setState(() {
                                    isLoading = false;
                                  });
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
                                  return;
                                }
                              }

                              locationData = await location.getLocation();

                              String submittedAt = DateFormat(
                                'yyyy-MM-dd',
                              ).format(DateTime.now());
                              List<String> base64Images =
                                  await convertImagesToBase64(_images);
                              List<String> imagePaths = _images
                                  .map((image) => image.path)
                                  .toList();

                              final internetCubit = context
                                  .read<InternetCubit>();

                              if (internetCubit.state is InternetConnected) {
                                print(
                                  "Internet mavjud, API ga jo'natilmoqda...",
                                );

                                context.read<FormBloc>().add(
                                  FormButtonProfiles(
                                    statusId: int.parse(
                                      _selectedStatusId.toString(),
                                    ),
                                    images: base64Images,
                                    commentary: _eventCommentaryconroller.text,
                                    latitude: locationData.latitude!,
                                    longitude: locationData.longitude!,
                                    eventDate: _eventdataconroller.text,
                                    submittedAt: submittedAt,
                                    id: widget.id,
                                  ),
                                );

                                setState(() {
                                  isLoading = false;
                                });
                              } else {
                                print(
                                  "Internet yo'q, Local Database'ga saqlanmoqda...",
                                );

                                await _databaseHelper.insertForm(
                                  FormlocalModel(
                                    // statusId:
                                    //     int.parse(_selectedStatusId.toString()),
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
                                  ),
                                );
                                print(imagePaths);

                                if (context.mounted) {
                                  SuccessMessage.show(
                                    context,
                                    "succes_message_form_local".tr(),
                                  );
                                  _databaseHelper.checkDatabase();
                                }

                                setState(() {
                                  isLoading = false;
                                });
                                Navigator.pop(context);
                              }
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
              _buildDateField(startDateController, context),
            ],
          ),
        ),
      ],
    );
  }

  void _showImagePreview(File image) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      pageBuilder: (context, animation1, animation2) {
        return Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              // Rasmni to'liq ekran rejimida ko'rsatamiz
              Center(
                child: InteractiveViewer(
                  child: Image.file(image, fit: BoxFit.contain),
                ),
              ),

              // X tugmasi - orqaga qaytish
              Positioned(
                top: 40,
                right: 20,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(8),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ),
              ),

              Positioned(
                top: 40,
                left: 20,
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _images.remove(image);
                    });
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(8),
                    child: const Icon(
                      Icons.delete,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDateField(
    TextEditingController controller,
    BuildContext context,
  ) {
    return GestureDetector(
      onTap: () => _showDatePicker(context, controller),
      child: AbsorbPointer(
        child: TextField(
          controller: controller,
          readOnly: true,
          decoration: InputDecoration(
            hintText: "ДД / ММ / ГГГГ",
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

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        Locale pickerLocale = context.locale.languageCode == 'uk'
            ? const Locale('uz')
            : context.locale;

        return Localizations.override(
          context: context,
          locale: pickerLocale,
          child: SizedBox(
            height: 350,
            child: Column(
              children: [
                const SizedBox(height: 10),
                Text(
                  "write_date".tr(),
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
                InkWell(
                  onTap: () {
                    String formattedDate;
                    formattedDate = DateFormat(
                      'dd MMMM yyyy',
                    ).format(selectedDate); // Default

                    controller.text = formattedDate;
                    Navigator.pop(context);
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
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
                          style: TextStyle(fontSize: 17, color: Colors.white),
                        ),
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
  }
}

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
        return dateFormatter.format(DateTime.parse(date));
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
                            print('work');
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
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    FullScreenImage(imageUrl: detour["data1"]),
                              ),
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

class FullScreenImage extends StatelessWidget {
  final String imageUrl;

  const FullScreenImage({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(child: Image.network(imageUrl)),
    );
  }
}

class ClientListItem extends StatelessWidget {
  final Map<String, dynamic> client;

  const ClientListItem({super.key, required this.client});

  Widget _buildContractCard(
    Map<String, dynamic> contract,

    NumberFormat formatter,
    DateFormat dateFormatter,
    BuildContext context,
  ) {
    String buildContractNumberText(Map<String, dynamic> contract) {
      final contractNumber = contract["contract_number"] ?? '';
      final startDate = contract["start_date"] ?? '';

      if (contractNumber.isNotEmpty && startDate.isNotEmpty) {
        // Tilni aniqlash
        final currentLocale = context.locale.languageCode;

        if (currentLocale == 'uz' || currentLocale == 'uk') {
          // O'zbek tillarida (lotin va kirill) - oxirida
          return "$contractNumber  ${_formatDate(startDate)}   ${'from'.tr()} ";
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

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                ContractScreen(contractId: contract["id"] ?? 'N/A'),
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
              Text(
                buildContractNumberText(contract),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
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
              _buildInfoRow(
                "need_to_pay".tr(),
                "${_formatNumber(contract["balance_amount"]!)} ${"sum".tr()}",
              ),
              _buildInfoRow(
                "delay_days".tr(),
                "${contract["overdue_time"]} ${"day".tr()}",
              ),
              _buildInfoRow(
                "sud".tr(),
                contract["is_sud"] == 1 ? "yes".tr() : "no".tr(),
              ),
              if (contract["is_sud"] == 1)
                _buildInfoRow(
                  "sud_costs".tr(),
                  "${contract["costs"]}  ${"sum".tr()}",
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
    final dateFormatter = DateFormat('dd/MM/yyyy'); // Sana formati
    final contracts = client['contracts'] ?? []; // Telefonga tekshiruv

    // Agar shartnomalar mavjud bo'lmasa, xabar chiqaradi
    if (contracts.isEmpty) {
      return const Card(
        color: Colors.white,
        margin: EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            'Mijozning shartnomalari mavjud emas.',
            style: TextStyle(fontSize: 16.0, color: Colors.grey),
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

  Widget _buildInfoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 14, color: Colors.black54),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
