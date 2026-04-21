import 'dart:convert';

import 'package:auto_route/annotations.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:legal_mobile/helper/colors.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite/sqlite_api.dart';
import 'package:path/path.dart' as path;

import '../../../helper/api_helper.dart';
import '../../district_screen.dart';

@RoutePage()
class ContractPage extends StatefulWidget {
  const ContractPage({super.key});

  @override
  _ContractPageState createState() => _ContractPageState();
}

class _ContractPageState extends State<ContractPage> {
  bool isLoading = true;
  List<Map<String, dynamic>> districts = [];

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    districts = await fetchDistricts();
    setState(() {
      isLoading = false;
    });
  }

  Future<Database> _initializeDb() async {
    return openDatabase(
      path.join(await getDatabasesPath(), 'api_log.db'),
      onCreate: (db, version) {
        return db.execute(
          "CREATE TABLE api_log(id INTEGER PRIMARY KEY, content TEXT, created_at TEXT, document_type TEXT)",
        );
      },
      version: 1,
    );
  }

  Future<void> _insertDistricts(Database db, String content) async {
    await db.delete(
      'api_log',
      where: 'document_type = ?',
      whereArgs: ['district'],
    );
    await db.insert('api_log', {
      'content': content,
      'created_at': DateTime.now().toIso8601String(),
      'document_type': 'district',
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> _getDistrictsFromDb(Database db) async {
    final List<Map<String, dynamic>> maps = await db.query(
      'api_log',
      where: 'document_type = ?',
      whereArgs: ['district'],
    );
    if (maps.isNotEmpty) {
      String content = maps.first['content'];
      List<dynamic> data = jsonDecode(content);
      return data.map((district) => district as Map<String, dynamic>).toList();
    } else {
      return [];
    }
  }

  Future<bool> _isConnected() async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    return connectivityResult != ConnectivityResult.none;
  }

  Future<List<Map<String, dynamic>>> fetchDistricts() async {
    final api = ApiHelper();
    final db = await _initializeDb();

    if (await _isConnected()) {
      try {
        final response = await api.get('/agents/client/agents');
        if (response.statusCode == 200) {
          String content = response.body;
          List<dynamic> data = jsonDecode(content);
          List<Map<String, dynamic>> districts = data
              .map((district) => district as Map<String, dynamic>)
              .toList();
          await _insertDistricts(db, content);
          return districts;
        } else {
          throw Exception('Информация не найдено');
        }
      } catch (e) {
        return await _getDistrictsFromDb(db);
      }
    } else {
      return await _getDistrictsFromDb(db);
    }
  }

  Widget _buildContractList(String filter) {
    return ListView.builder(
      itemCount: districts.length,
      itemBuilder: (context, index) {
        final district = districts[index];
        return _buildRegionCard(district);
      },
    );
  }

  Widget _buildRegionCard(Map<String, dynamic> district) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                DistrictScreen(districtid: district["district_id"]),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16.0),
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              district["district_name"]!,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8.0),
            _buildInfoRow(
              "Количество договоров",
              "${district["total"]!} ${"pcs".tr()}.",
            ),
            _buildInfoRow(
              "processed".tr(),
              "${district["accepted_count"]}  ${"pcs".tr()}.",
            ),
            _buildInfoRow(
              "not_processed".tr(),
              "${district["no_accepted_count"]}  ${"pcs".tr()}.",
            ),
            _buildInfoRow(
              "total_debt".tr(),
              "${_formatNumber(district["total_overdue_amount"]!)}  ${"sum".tr()}",
            ),
          ],
        ),
      ),
    );
  }

  String _formatNumber(String number) {
    final formatter = NumberFormat('#,##0.00', 'ru_RU');
    return formatter.format(double.parse(number));
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.mainBackColor,
        appBar: AppBar(
          backgroundColor: AppColors.mainBackColor,
          elevation: 0,
          toolbarHeight: 56.0,
          title: const Text(
            'Регионы',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          actions: [
            IconButton(icon: const Icon(Icons.filter_list), onPressed: () {}),
          ],
        ),
        body:
            isLoading // Show loader if loading
            ? const Center(child: CircularProgressIndicator())
            : _buildContractList('all'),
      ),
    );
  }
}
