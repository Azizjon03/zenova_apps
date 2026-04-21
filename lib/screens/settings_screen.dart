import 'dart:convert';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:legal_mobile/services/storage_service.dart';
import '../helper/api_helper.dart';
import '../helper/router/app_router.dart';
import 'package:easy_localization/easy_localization.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _name = "Имя пользователя";
  String _phone = "+998 90 123 45 67";
  bool _isLoading = false;

  // Function to handle logout
  Future<void> _logout(BuildContext context) async {
    await StorageService().deleteToken(); // Delete the access token
    context.router.replaceAll([
      const LoginRoute(),
    ]); // Navigate to LoginScreen using AutoRouter
  }

  // Foydalanuvchi ma'lumotlarini olish funksiyasi
  Future<void> _getUserInfo() async {
    var store = StorageService();

    try {
      // Lokal xotiradan foydalanuvchi ma'lumotlarini olish
      final storedUser = await store.getUser();
      if (storedUser != null) {
        setState(() {
          _name = storedUser['name'] ?? "Имя пользователя";

          _phone = storedUser['phone'] ?? "+998 90 123 45 67";
        });
      } else {
        // Agar lokal xotirada ma'lumot bo'lmasa, API dan olish
        final api = ApiHelper();
        final response = await api.get("/users/me");

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final result = data['result'];
          store.saveUser(result); // Foydalanuvchi ma'lumotlarini saqlash
          setState(() {
            _name = result['name'] ?? "Имя пользователя";
            _phone = result['phone'] ?? "+998 90 123 45 67";
          });
        } else {
          debugPrint("API xato: ${response.statusCode}");
        }
      }
    } catch (e) {
      debugPrint("Xatolik: $e");
    } finally {
      setState(() {
        _isLoading = false; // Yuklanish tugadi
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _getUserInfo(); // Sahifa yuklanganda ma'lumotlarni olish
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Colors.deepPurple,
        title: const Text('Настройки', style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(), // Yuklanish animatsiyasi
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Foydalanuvchi ma'lumotlarini ko'rsatish bo'limi
                Expanded(
                  child: ListView(
                    children: <Widget>[
                      Container(
                        color: Colors.grey.shade200,
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            const CircleAvatar(
                              radius: 50,
                              backgroundImage: AssetImage(
                                "assets/images/user.png",
                              ),
                              backgroundColor: Colors.white,
                            ),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _name,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  softWrap: true,
                                  overflow: TextOverflow.visible,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _phone,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Divider(),

                      // Sozlamalar opsiyalari
                      ListTile(
                        title: Text('unsent_task'.tr()),
                        onTap: () {
                          // Navigator.pushReplacement(
                          //   context,
                          //   MaterialPageRoute(
                          //     builder: (context) =>  TasksScreen(),
                          //   ),
                          // );
                        },
                      ),
                      ListTile(
                        title: const Text('Профиль'),
                        onTap: () {
                          // Use AutoRouter navigation instead
                          context.router.push(const UserRoute());
                        },
                      ),

                      const Divider(),
                    ],
                  ),
                ),
                // Logout tugmasi
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ElevatedButton.icon(
                    onPressed: () => _logout(context),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(
                        double.infinity,
                        50,
                      ), // Tugma to'liq kenglikda
                      backgroundColor: Colors.deepPurple,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                    icon: const Icon(Icons.logout, size: 20),
                    label: const Text(
                      'Выйти',
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
