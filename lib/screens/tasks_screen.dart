import 'dart:convert';
import 'package:buttons_tabbar/buttons_tabbar.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as path;
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../helper/api_helper.dart';
import '../services/storage_service.dart';
import 'package:intl/intl.dart';
import 'package:easy_localization/easy_localization.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen>
    with SingleTickerProviderStateMixin {
  Database? _database;
  late TabController _tabController;

  final Map<String, List<Map<String, dynamic>>> _data = {
    'photos': [],
    'comments': [],
    'times': [],
    'locations': [],
  };

  final Map<String, Set<int>> _selectedIds = {
    'photos': {},
    'comments': {},
    'times': {},
    'locations': {},
  };

  final api = ApiHelper();
  bool isLoading = false; // Loading indicator flag

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _initialize();
  }

  Future<void> _initialize() async {
    await _initDatabase();
    await _fetchData();
  }

  Future<bool> _hasInternetConnection() async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    return connectivityResult != ConnectivityResult.none;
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

  Future<void> _fetchData() async {
    if (_database == null) return;

    final photosData = await _database!.query(
      'photos',
      where: 'status = ?',
      whereArgs: [0],
    );

    final commentsData = await _database!.query(
      'comments',
      where: 'status = ?',
      whereArgs: [0],
    );

    final timesData = await _database!.query(
      'times',
      where: 'status = ?',
      whereArgs: [0],
    );

    final locationsData = await _database!.query(
      'locations',
      where: 'status = ?',
      whereArgs: [0],
    );

    setState(() {
      _data['photos'] = photosData;
      _data['comments'] = commentsData;
      _data['times'] = timesData;
      _data['locations'] = locationsData;
    });
  }

  Future<void> _handleSend(String tableName) async {
    if (await _hasInternetConnection()) {
      final selectedItems = _selectedIds[tableName]!;
      if (selectedItems.isEmpty) return;

      setState(() => isLoading = true);

      for (var id in selectedItems) {
        final item = _getDataById(tableName, id);

        try {
          http.Response response;

          if (tableName == 'photos') {
            response = await _uploadPhoto(item);
          } else {
            final endpoint = {
              'comments': '/agents/client/${item['clientid']}/comment',
              'times': '/agents/client/${item['clientid']}/time',
              'locations': '/agents/client/${item['clientid']}/location',
            }[tableName]!;
            response = await api.post(endpoint, item);
          }

          if (response.statusCode == 200) {
            await _deleteItemFromDatabase(tableName, id);
          }
        } catch (e) {
          _showSnackBar('Произошла ошибка: $e');
        }
      }

      setState(() {
        isLoading = false;
        _selectedIds[tableName]!.clear();
      });

      await _fetchData();
      _showSnackBar('successful_sent_data'.tr());
    } else {
      _showSnackBar("no_internet_connection".tr());
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<http.Response> _uploadPhoto(Map<String, dynamic> photo) async {
    final filePath = photo['filepath'];
    if (filePath == null || !(await File(filePath).exists())) {
      throw Exception('Файл не существует');
    }

    final base64Image = base64Encode(await File(filePath).readAsBytes());
    final photoWithFile = {
      ...photo,
      'file': base64Image,
      'token': await StorageService().getToken(),
    };

    return await api.post(
      '/agents/client/${photo['clientid']}/photo',
      photoWithFile,
    );
  }

  Future<void> _deleteItemFromDatabase(String tableName, int id) async {
    await _database?.delete(tableName, where: 'id = ?', whereArgs: [id]);
  }

  Map<String, dynamic> _getDataById(String tableName, int id) {
    final tableData = _data[tableName]!;
    return tableData.firstWhere(
      (item) => item['id'] == id,
      orElse: () => <String, dynamic>{},
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildTab(String tableName, List<Map<String, String>> keys) {
    return Column(
      children: [
        Expanded(child: _buildList(tableName, keys)),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _selectedIds[tableName]!.isNotEmpty
                  ? () => _handleSend(tableName)
                  : null, // Disable button if no items are selected
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('send').tr(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildList(String tableName, List<Map<String, String>> keys) {
    final tableData = _data[tableName]!;

    if (tableData.isEmpty) {
      return Center(child: Text('not_send_database_no_data'.tr()));
    }

    return ListView.builder(
      itemCount: tableData.length,
      itemBuilder: (context, index) {
        final item = tableData[index];
        final isSelected = _selectedIds[tableName]!.contains(item['id']);

        return Card(
          margin: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Checkbox(
                value: isSelected,
                onChanged: (checked) {
                  setState(() {
                    if (checked == true) {
                      _selectedIds[tableName]!.add(item['id']);
                    } else {
                      _selectedIds[tableName]!.remove(item['id']);
                    }
                  });
                },
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ...keys.map((keyMap) {
                        final label = keyMap['label']!;
                        var value = item[keyMap['value']];
                        if (keyMap['value'] == 'time' && value != null) {
                          value = DateFormat(
                            'dd.MM.yyyy',
                          ).format(DateTime.parse(value));
                        }
                        return Text('$label: ${value ?? ''}');
                      }),
                      if (tableName == 'photos' && item['filepath'] != null)
                        Image.file(
                          File(item['filepath']),
                          width: double.infinity,
                          height: 200,
                          fit: BoxFit.cover,
                        ),
                    ],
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('unsent_task'.tr()),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Container(
            color: Colors.white,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ButtonsTabBar(
                controller: _tabController,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.white,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.normal,
                  fontSize: 14,
                  color: Colors.black,
                ),
                backgroundColor: Color(0xFF5E4DB2),
                unselectedBackgroundColor: Colors.white,
                radius: 6, //
                elevation: 2,
                tabs: [
                  Tab(text: 'not_send_database_photos'.tr()),
                  Tab(text: 'not_send_database_comments'.tr()),
                  Tab(text: 'not_send_database_time'.tr()),
                  Tab(text: 'not_send_database_location'.tr()),
                ],
              ),
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildTab('photos', [
            {'label': 'Файл', 'value': 'filepath'},
            {'label': 'Дата создания', 'value': 'created_at'},
          ]),
          _buildTab('comments', [
            {'label': 'Комментарий', 'value': 'comment'},
            {'label': 'Дата создания', 'value': 'created_at'},
          ]),
          _buildTab('times', [
            {'label': 'Время', 'value': 'time'},
            {'label': 'Дата создания', 'value': 'created_at'},
          ]),
          _buildTab('locations', [
            {'label': 'Широта', 'value': 'latitude'},
            {'label': 'Долгота', 'value': 'longitude'},
            {'label': 'Дата создания', 'value': 'created_at'},
          ]),
        ],
      ),
    );
  }
}
