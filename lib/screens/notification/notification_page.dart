import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:legal_mobile/helper/api_helper.dart';

class NotificationListPage extends StatefulWidget {
  const NotificationListPage({super.key});

  @override
  _NotificationListPageState createState() => _NotificationListPageState();
}

class _NotificationListPageState extends State<NotificationListPage> {
  List<dynamic> notifications = [];
  int currentPage = 1;
  bool isLoading = false;
  bool hasMore = true;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    fetchNotifications(); // Birinchi yuklash
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !isLoading &&
        hasMore) {
      fetchNotifications();
    }
  }

  Future<void> fetchNotifications() async {
    setState(() => isLoading = true);
    final api = ApiHelper();
    final response = await api.get('/firebase/notification/list');

    List<dynamic> newData = [];
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      data["result"]["data"].forEach((item) {
        newData.add(item);
      });
      setState(() {
        isLoading = false;
      });
    }
    setState(() {
      currentPage++;
      isLoading = false;
      if (newData.isEmpty) {
        hasMore = false;
      } else {
        notifications.addAll(newData);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Widget _buildNotificationCard(dynamic item) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item['title'] ?? '',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(item['body'] ?? ''),
            const SizedBox(height: 8),
            Text(
              "📅 ${DateFormat('dd.MM.yyyy HH:mm').format(DateTime.parse(item['created_at']))}",
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("notification_title".tr()), centerTitle: true),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: notifications.length + 1,
              itemBuilder: (context, index) {
                if (index < notifications.length) {
                  return _buildNotificationCard(notifications[index]);
                } else if (isLoading) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: CircularProgressIndicator(),
                    ),
                  );
                } else {
                  return SizedBox.shrink();
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
