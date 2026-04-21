import 'dart:convert';
import 'dart:io';

import 'package:buttons_tabbar/buttons_tabbar.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legal_mobile/Common/constant_message/constant_message.dart';

import '../helper/db_helper.dart';
import 'SpecialEvent/features/bloc/form_bloc.dart';
import 'SpecialEvent/features/bloc/form_event.dart';
import 'SpecialEvent/features/bloc/form_state.dart';
import 'SpecialEvent/model/form_model.dart';

class ChildLocalTasksPage extends StatefulWidget {
  final FormlocalModel form;
  const ChildLocalTasksPage({super.key, required this.form});

  @override
  _TasksScreenState createState() => _TasksScreenState();
}

class _TasksScreenState extends State<ChildLocalTasksPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    DatabaseHelperThree.instance.closeDatabase();
    super.dispose();
  }

  List<String> parseImages(dynamic images) {
    if (images == null || images == "" || images == "null") return [];
    if (images is List<String>) return images;
    if (images is String) {
      try {
        final decoded = jsonDecode(images);
        if (decoded is List) {
          return decoded.whereType<String>().toList();
        }
      } catch (e) {
        print("Error decoding images: $e");
      }
    }
    return [];
  }

  Future<List<String>> encodeImagesToBase64(List<String> imagePaths) async {
    List<String> base64Images = [];
    for (String path in imagePaths) {
      File file = File(path);
      if (await file.exists()) {
        List<int> imageBytes = await file.readAsBytes();
        String base64String = base64Encode(imageBytes);
        base64Images.add(base64String);
      }
    }
    return base64Images;
  }

  Widget _buildImageList(List<String>? imagePaths) {
    if (imagePaths == null || imagePaths.isEmpty) {
      return Center(
        child: Text(
          "not_send_database_no_data".tr(),
          style: TextStyle(color: Colors.red),
        ),
      );
    }

    return Column(
      children: imagePaths.map((path) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.file(
              File(path),
              fit: BoxFit.cover,
              width: double.infinity,
              height: 200,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTab(String title, List<Map<String, dynamic>> data) {
    if (data.isEmpty) {
      return Center(
        child: Text(
          "not_send_database_no_data".tr(),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
      );
    }

    return ListView(
      padding: EdgeInsets.all(10),
      children: data.map((item) {
        if (title == 'not_send_database_photos'.tr() &&
            item['label'] == 'file'.tr()) {
          return _buildImageList(parseImages(item['value']));
        }

        return ListTile(
          title: Text(
            item['label'] ?? '',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            item['value']?.toString() ?? "not_send_database_no_data".tr(),
          ),
        );
      }).toList(),
    );
  }

  void submitForm() async {
    List<String> base64Images = await encodeImagesToBase64(
      parseImages(widget.form.images),
    );
    context.read<FormBloc>().add(
      FormButtonProfiles(
        name: widget.form.name,
        images: base64Images,
        commentary: widget.form.commentary,
        latitude: widget.form.latitude ?? 0.0,
        longitude: widget.form.longitude ?? 0.0,
        eventDate: widget.form.eventDate ?? "",
        submittedAt: DateTime.now().toString(),
        id: widget.form.id ?? 0,
      ),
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
      body: BlocListener<FormBloc, FormAddState>(
        listener: (context, state) async {
          if (state is FormFailure) {
            setState(() => isLoading = false);
            ErrorMessage.show(context, state.error);
          } else if (state is FormLoading) {
            setState(() => isLoading = true);
          } else if (state is FormSuccess) {
            setState(() => isLoading = false);
            DatabaseHelperThree.instance.deleteForm(widget.form.id!).then((_) {
              SuccessMessage.show(context, "operation_successful".tr());
              Navigator.pop(context, true);
            });
          }
        },
        child: Column(
          children: [
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildTab('not_send_database_photos'.tr(), [
                    {
                      'label': 'file'.tr(),
                      'value': parseImages(widget.form.images ?? []),
                    },
                    {
                      'label': 'date_created'.tr(),
                      'value':
                          widget.form.eventDate ??
                          "not_send_database_no_data".tr(),
                    },
                  ]),
                  _buildTab('not_send_database_comments'.tr(), [
                    {
                      'label': 'not_send_database_comments'.tr(),
                      'value':
                          widget.form.commentary ??
                          "not_send_database_no_data".tr(),
                    },
                    {
                      'label': 'date_created'.tr(),
                      'value':
                          widget.form.eventDate ??
                          "not_send_database_no_data".tr(),
                    },
                  ]),
                  _buildTab('not_send_database_time'.tr(), [
                    {
                      'label': 'not_send_database_time'.tr(),
                      'value':
                          widget.form.eventDate ??
                          "not_send_database_no_data".tr(),
                    },
                  ]),
                  _buildTab('not_send_database_location', [
                    {
                      'label': 'latitude'.tr(),
                      'value':
                          widget.form.latitude.toString() ??
                          "not_send_database_no_data".tr(),
                    },
                    {
                      'label': 'longitude'.tr(),
                      'value':
                          widget.form.longitude.toString() ??
                          "not_send_database_no_data".tr(),
                    },
                  ]),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16),
              child: isLoading
                  ? Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: submitForm,
                      // onPressed: (){
                      //   print("statusId: ${widget.form.statusId}");
                      //   print("commentary: ${widget.form.commentary}");
                      //   print("statusId: ${widget.form.latitude}");
                      //   print("statusId: ${widget.form.longitude}");
                      //   print("statusId: ${widget.form.eventDate}");
                      //   print("time: ${DateTime.now().toString()}");
                      //   print("statusId: ${widget.form.id}");
                      //
                      // },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text(
                        "send".tr(),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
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
