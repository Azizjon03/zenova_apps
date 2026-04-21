import 'package:buttons_tabbar/buttons_tabbar.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:legal_mobile/services/TextStyle.dart';
import 'package:legal_mobile/helper/api_helper.dart';
import 'package:legal_mobile/helper/colors.dart';
import 'package:audioplayers/audioplayers.dart';

class ContractScreen extends StatefulWidget {
  final int contractId;
  final int? clientId; // Added clientId parameter

  const ContractScreen({super.key, required this.contractId, this.clientId});

  @override
  _ContractScreenState createState() => _ContractScreenState();
}

class _ContractScreenState extends State<ContractScreen> {
  late ValueNotifier<bool> loading;

  @override
  void initState() {
    super.initState();
    loading = ValueNotifier<bool>(false);
  }

  @override
  void dispose() {
    loading.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>> fetchContractData() async {
    final api = ApiHelper();
    final response = await api.get(
      '/agents/client/contract/${widget.contractId}',
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load contract data');
    }
  }

  Future<List<ClientAudio>> fetchClientAudios() async {
    if (widget.clientId == null) return [];

    final api = ApiHelper();
    final response = await api.get(
      '/agents/client/${widget.clientId}/get_client_audios',
    );
    print('test response:');
    print(response.body);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['success'] == true) {
        final List<dynamic> audioList = data['result'] ?? [];
        final audios = audioList
            .map((json) => ClientAudio.fromJson(json))
            .toList();
        // Sort by created_at descending (newest first)
        audios.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return audios;
      }
    }
    throw Exception('Failed to load client audios');
  }

  Future<List<ContractCheck>> fetchContractChecks() async {
    if (widget.clientId == null) return [];

    final api = ApiHelper();
    final response = await api.get(
      '/agents/client/${widget.clientId}/get_client_contract_checks',
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      print('response data: $data');
      if (data['success'] == true) {
        final List<dynamic> checksList = data['result'] ?? [];
        final checks = checksList
            .map((json) => ContractCheck.fromJson(json))
            .toList();
        // Sort by created_at descending (newest first)
        checks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return checks;
      }
    }
    throw Exception('Failed to load contract checks');
  }

  Future<void> handleUpdate() async {
    ApiHelper api = ApiHelper();
    loading.value = true;

    try {
      final response = await api.get(
        '/clients/contract/${widget.contractId}/update',
      );
      if (response.statusCode == 200) {
        // Ma'lumotlarni qayta yuklashni boshlash uchun `setState`dan foydalanamiz
        setState(() {
          fetchContractData(); // FutureBuilder ma'lumotlarini yangilash
        });
      }
    } catch (error) {
      print('Xatolik yuz berdi: $error');
    } finally {
      print('Yakunlandi');
      loading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: fetchContractData(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: Colors.grey.shade100,
            appBar: AppBar(
              title: Text(
                "user_information".tr(),
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
            body: const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  Colors.deepPurpleAccent,
                ),
              ),
            ),
          );
        } else if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: Colors.grey.shade100,
            appBar: AppBar(
              backgroundColor: Colors.deepPurple,
              iconTheme: const IconThemeData(color: Colors.white),
              title: Text(
                'user_information'.tr(),
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
            body: const Center(
              child: Text(
                'Ошибка загрузки данных',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          );
        } else {
          final contractData = snapshot.data!;
          return DefaultTabController(
            length: 6,
            child: Scaffold(
              backgroundColor: Colors.grey.shade100,
              appBar: AppBar(
                title: Text(
                  'user_information'.tr(),
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                centerTitle: true,
                actions: [
                  ValueListenableBuilder<bool>(
                    valueListenable: loading,
                    builder: (context, isLoading, child) {
                      if (isLoading) {
                        // Agar `loading` true bo'lsa CircularProgressIndicator ko'rsatiladi
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.deepPurpleAccent,
                            ), // Rangni AppBar rangiga moslang
                          ),
                        );
                      } else {
                        return IconButton(
                          onPressed: handleUpdate,
                          icon: Icon(Icons.autorenew),
                        );
                      }
                    },
                  ),
                ],
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(60),
                  child: Container(
                    color: Colors.white,
                    child: Align(
                      alignment: Alignment.center,
                      child: ButtonsTabBar(
                        tabs: [
                          Tab(text: 'phote'.tr()),
                          Tab(text: 'products'.tr()),
                          Tab(text: 'payments'.tr()),
                          Tab(text: 'client_audios'.tr()),
                          Tab(text: 'contract_checks'.tr()),
                          Tab(text: 'actions'.tr()),
                        ],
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
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 30,
                        ),
                        elevation: 2,
                        physics: const BouncingScrollPhysics(),
                      ),
                    ),
                  ),
                ),
              ),
              body: Column(
                children: [
                  Expanded(
                    child: TabBarView(
                      children: [
                        PhotosTab(contractData: contractData),
                        ProductsTab(contractData: contractData),
                        PaymentsTab(contractData: contractData),
                        ClientAudiosTab(clientId: widget.clientId),
                        ContractChecksTab(clientId: widget.clientId),
                        CallTasksTab(contractId: widget.contractId),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }
      },
    );
  }
}

class PhotosTab extends StatelessWidget {
  final Map<String, dynamic> contractData;

  const PhotosTab({super.key, required this.contractData});

  @override
  Widget build(BuildContext context) {
    if (contractData['photos'].isEmpty) {
      return Center(child: Text('no_data'.tr()));
    }

    return GridView.builder(
      padding: const EdgeInsets.all(8.0),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // Har bir qatorda 2 ta rasm
        crossAxisSpacing: 8.0, // Qator orasidagi masofa
        mainAxisSpacing: 8.0, // Ustun orasidagi masofa
        childAspectRatio: 1, // Kenglik va balandlik nisbati (kvadrat)
      ),
      itemCount: contractData['photos'].length,
      itemBuilder: (context, index) {
        final photo = contractData['photos'][index]['photo'];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => FullScreenImage(imageUrl: photo),
              ),
            );
          },
          child: Card(
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0), // Chekka radius
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                12.0,
              ), // Rasmning chekkalarini yumaloqlash
              child: Image.network(photo, fit: BoxFit.cover),
            ),
          ),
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
      body: Center(
        child: InteractiveViewer(
          panEnabled: true,
          minScale: 1.0,
          maxScale: 5.0,
          child: Image.network(imageUrl),
        ),
      ),
    );
  }
}

class ProductsTab extends StatelessWidget {
  final Map<String, dynamic> contractData;

  const ProductsTab({super.key, required this.contractData});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: contractData['products'].length,
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          margin: const EdgeInsets.only(top: 10, right: 10, left: 10),
          child: ListTile(
            title: Text(
              contractData['products'][index]['product_name'],
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Цена', style: TextStyle(color: Colors.grey)),
                Text(
                  "${contractData['products'][index]['product_price']}",
                  style: TextStyle(color: Colors.black),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class PaymentsTab extends StatelessWidget {
  final Map<String, dynamic> contractData;

  const PaymentsTab({super.key, required this.contractData});

  @override
  Widget build(BuildContext context) {
    if (contractData['payments'].isEmpty) {
      return Center(child: Text('no_data'.tr()));
    }

    return Container(
      color: Colors.white, // Oq fon
      child: ListView.builder(
        itemCount: contractData['payments'].length,
        itemBuilder: (context, index) {
          final payment = contractData['payments'][index];
          final paymentSum = payment['payment_sum'] != null
              ? double.tryParse(payment['payment_sum'].toString()) ?? 0.0
              : 0.0;
          final formattedSum = NumberFormat.currency(
            locale: 'ru_RU',
            symbol: 'сум',
          ).format(paymentSum);

          // Sana formatini o'zgartirish
          final paymentDate = payment['payment_date'] != null
              ? DateFormat(
                  'dd/MM/yyyy',
                ).format(DateTime.parse(payment['payment_date']))
              : 'N/A';

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
            color: Colors.white, // Karta foni oq
            child: ListTile(
              contentPadding: EdgeInsets.all(
                16.0,
              ), // ListTile ichidagi bo'shliqni sozlash
              title: Row(
                mainAxisAlignment: MainAxisAlignment
                    .spaceBetween, // Status va Titleni ikki tomonga surish
                children: [
                  Text(
                    'Платеж №${payment['payment_no']}',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  _buildStatusBadge(
                    payment['payment_status'],
                  ), // Statusni qo'shish
                ],
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichTextWidget(
                    label: 'Карта: ',
                    value: payment['payment_card'] ?? 'N/A',
                  ),
                  RichTextWidget(
                    label: 'Тип: ',
                    value: payment['payment_type'] ?? 'N/A',
                  ),
                  RichTextWidget(
                    label: 'Источник: ',
                    value: payment['payment_source'] ?? 'N/A',
                  ),
                  RichTextWidget(label: 'Сумма: ', value: formattedSum),
                  RichTextWidget(label: 'Дата: ', value: paymentDate),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color badgeColor;
    String badgeText;
    switch (status) {
      case 'Оплачен':
        badgeColor = Colors.green;
        badgeText = status;
        break;

      case 'не оплачено':
        badgeColor = Colors.red;
        badgeText = 'не оплачено';
        break;
      default:
        badgeColor = Colors.green;
        badgeText = status;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: badgeColor,
        borderRadius: BorderRadius.circular(6.0),
      ),
      child: Text(badgeText, style: TextStyle(color: Colors.white)),
    );
  }
}

// Model classes for new features
class ClientAudio {
  final int id;
  final int clientId;
  final String audioPath;
  final int agentId;
  final String audioDate;
  final String createdAt;
  final String updatedAt;
  final Agent agent;

  ClientAudio({
    required this.id,
    required this.clientId,
    required this.audioPath,
    required this.agentId,
    required this.audioDate,
    required this.createdAt,
    required this.updatedAt,
    required this.agent,
  });

  factory ClientAudio.fromJson(Map<String, dynamic> json) {
    return ClientAudio(
      id: json['id'],
      clientId: json['client_id'],
      audioPath: json['audio_path'],
      agentId: json['agent_id'],
      audioDate: json['audio_date'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      agent: Agent.fromJson(json['agent']),
    );
  }
}

class Agent {
  final int id;
  final String name;

  Agent({required this.id, required this.name});

  factory Agent.fromJson(Map<String, dynamic> json) {
    return Agent(id: json['id'], name: json['name']);
  }
}

class ContractCheck {
  final int id;
  final int agentId;
  final int clientId;
  final int contractId;
  final String checkPath;
  final String? paymentType;
  final String? paymentAt;
  final String receivedAt;
  final String createdAt;
  final String updatedAt;
  final ContractInfo contract;

  ContractCheck({
    required this.id,
    required this.agentId,
    required this.clientId,
    required this.contractId,
    required this.checkPath,
    this.paymentType,
    this.paymentAt,
    required this.receivedAt,
    required this.createdAt,
    required this.updatedAt,
    required this.contract,
  });

  factory ContractCheck.fromJson(Map<String, dynamic> json) {
    return ContractCheck(
      id: json['id'],
      agentId: json['agent_id'],
      clientId: json['client_id'],
      contractId: json['contract_id'],
      checkPath: json['check_path'],
      paymentType: json['payment_type'],
      paymentAt: json['payment_at'],
      receivedAt: json['received_at'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      contract: ContractInfo.fromJson(json['contract']),
    );
  }
}

class ContractInfo {
  final int id;
  final String contractNumber;
  final List<dynamic> contractCosts;

  ContractInfo({
    required this.id,
    required this.contractNumber,
    required this.contractCosts,
  });

  factory ContractInfo.fromJson(Map<String, dynamic> json) {
    return ContractInfo(
      id: json['id'],
      contractNumber: json['contract_number'],
      contractCosts: json['contract_costs'] ?? [],
    );
  }
}

// Call Task Models
class CallTaskClient {
  final int id;
  final String fullName;

  CallTaskClient({required this.id, required this.fullName});

  factory CallTaskClient.fromJson(Map<String, dynamic> json) {
    return CallTaskClient(id: json['id'], fullName: json['full_name'] ?? '');
  }
}

class CallTaskContract {
  final int id;
  final int clientId;
  final int companyId;
  final String contractNumber;
  final String startDate;

  CallTaskContract({
    required this.id,
    required this.clientId,
    required this.companyId,
    required this.contractNumber,
    required this.startDate,
  });

  factory CallTaskContract.fromJson(Map<String, dynamic> json) {
    return CallTaskContract(
      id: json['id'],
      clientId: json['client_id'],
      companyId: json['company_id'],
      contractNumber: json['contract_number'] ?? '',
      startDate: json['start_date'] ?? '',
    );
  }
}

class CallTaskUser {
  final int id;
  final String name;

  CallTaskUser({required this.id, required this.name});

  factory CallTaskUser.fromJson(Map<String, dynamic> json) {
    return CallTaskUser(id: json['id'], name: json['name'] ?? '');
  }
}

class TaskTypeInfo {
  final int id;
  final String name;
  final String description;
  final String? origin;

  TaskTypeInfo({
    required this.id,
    required this.name,
    required this.description,
    this.origin,
  });

  factory TaskTypeInfo.fromJson(Map<String, dynamic> json) {
    return TaskTypeInfo(
      id: json['id'],
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      origin: json['origin'],
    );
  }
}

class CallTask {
  final int id;
  final String? callUniqueId;
  final int clientId;
  final int companyId;
  final int contractId;
  final int userId;
  final String phoneNumber;
  final String description;
  final String status;
  final String taskType;
  final String? subTask;
  final String? addressType;
  final String? notificationType;
  final String startDate;
  final int? overdueTime;
  final double? overdueAmount;
  final String? originatorType;
  final int? originatorUserId;
  final String? originatorMessageId;
  final String? originatorExternalId;
  final Map<String, dynamic>? extraData;
  final String createdAt;
  final String updatedAt;
  final CallTaskClient client;
  final CallTaskContract? contract;
  final CallTaskUser user;
  final TaskTypeInfo? type;

  CallTask({
    required this.id,
    this.callUniqueId,
    required this.clientId,
    required this.companyId,
    required this.contractId,
    required this.userId,
    required this.phoneNumber,
    required this.description,
    required this.status,
    required this.taskType,
    this.subTask,
    this.addressType,
    this.notificationType,
    required this.startDate,
    this.overdueTime,
    this.overdueAmount,
    this.originatorType,
    this.originatorUserId,
    this.originatorMessageId,
    this.originatorExternalId,
    this.extraData,
    required this.createdAt,
    required this.updatedAt,
    required this.client,
    this.contract,
    required this.user,
    this.type,
  });

  factory CallTask.fromJson(Map<String, dynamic> json) {
    return CallTask(
      id: json['id'],
      callUniqueId: json['call_unique_id'],
      clientId: json['client_id'],
      companyId: json['company_id'],
      contractId: json['contract_id'],
      userId: json['user_id'],
      phoneNumber: json['phone_number'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? 'new',
      taskType: json['task_type'] ?? '',
      subTask: json['sub_task'],
      addressType: json['address_type'],
      notificationType: json['notification_type'],
      startDate: json['start_date'] ?? '',
      overdueTime: json['overdue_time'],
      overdueAmount: json['overdue_amount'] != null
          ? double.tryParse(json['overdue_amount'].toString())
          : null,
      originatorType: json['originator_type'],
      originatorUserId: json['originator_user_id'],
      originatorMessageId: json['originator_message_id'],
      originatorExternalId: json['originator_external_id'],
      extraData: json['extra_data'],
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      client: CallTaskClient.fromJson(
        json['client'] ?? {'id': 0, 'full_name': ''},
      ),
      contract: json['contract'] != null
          ? CallTaskContract.fromJson(json['contract'])
          : null,
      user: CallTaskUser.fromJson(json['user'] ?? {'id': 0, 'name': ''}),
      type: json['type'] != null ? TaskTypeInfo.fromJson(json['type']) : null,
    );
  }
}

class CallTasksResponse {
  final int currentPage;
  final int perPage;
  final int total;
  final List<CallTask> data;

  CallTasksResponse({
    required this.currentPage,
    required this.perPage,
    required this.total,
    required this.data,
  });

  factory CallTasksResponse.fromJson(Map<String, dynamic> json) {
    final result = json['result'] ?? json;
    return CallTasksResponse(
      currentPage: result['current_page'] ?? 1,
      perPage: result['per_page'] ?? 10,
      total: result['total'] ?? 0,
      data:
          (result['data'] as List<dynamic>?)
              ?.map((e) => CallTask.fromJson(e))
              .toList() ??
          [],
    );
  }
}

// Client Audios Tab Widget
class ClientAudiosTab extends StatelessWidget {
  final int? clientId;

  const ClientAudiosTab({super.key, required this.clientId});

  Future<List<ClientAudio>> _fetchAudios() async {
    if (clientId == null) return [];

    final api = ApiHelper();
    final response = await api.get(
      '/agents/client/$clientId/get_client_audios',
    );

    print('=== CLIENT AUDIOS RESPONSE ===');
    print('Status Code: ${response.statusCode}');
    print('Response Body: ${response.body}');
    print('=============================');

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['success'] == true) {
        final List<dynamic> audioList = data['result'] ?? [];
        final audios = audioList
            .map((json) => ClientAudio.fromJson(json))
            .toList();
        // Sort by created_at descending (newest first)
        audios.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return audios;
      }
    }
    return [];
  }

  @override
  Widget build(BuildContext context) {
    if (clientId == null) {
      return Center(
        child: Text(
          'client_id_not_available'.tr(),
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return FutureBuilder<List<ClientAudio>>(
      future: _fetchAudios(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
                const SizedBox(height: 16),
                Text(
                  'error_loading_audios'.tr(),
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          );
        }

        final audios = snapshot.data ?? [];

        if (audios.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.mic_off, size: 64, color: Colors.grey.shade300),
                const SizedBox(height: 16),
                Text(
                  'no_audio_recordings'.tr(),
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: audios.length,
          itemBuilder: (context, index) {
            final audio = audios[index];
            return _AudioCard(audio: audio);
          },
        );
      },
    );
  }
}

// Audio Card Widget with Player
class _AudioCard extends StatefulWidget {
  final ClientAudio audio;

  const _AudioCard({required this.audio});

  @override
  State<_AudioCard> createState() => _AudioCardState();
}

class _AudioCardState extends State<_AudioCard> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  @override
  void initState() {
    super.initState();
    _audioPlayer.onDurationChanged.listen((duration) {
      setState(() => _duration = duration);
    });
    _audioPlayer.onPositionChanged.listen((position) {
      setState(() => _position = position);
    });
    _audioPlayer.onPlayerComplete.listen((_) {
      setState(() {
        _isPlaying = false;
        _position = Duration.zero;
      });
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _togglePlayPause() async {
    if (_isPlaying) {
      await _audioPlayer.pause();
      setState(() => _isPlaying = false);
    } else {
      final String fullAudioUrl =
          '${ApiHelper.dataBaseUrl}/storage/app/public/${widget.audio.audioPath}';
      await _audioPlayer.play(UrlSource(fullAudioUrl));
      setState(() => _isPlaying = true);
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Agent info
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.primaryColor.withValues(
                    alpha: 0.1,
                  ),
                  child: Icon(Icons.person, color: AppColors.primaryColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.audio.agent.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat(
                          'dd.MM.yyyy HH:mm',
                        ).format(DateTime.parse(widget.audio.audioDate)),
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Audio player controls
            Row(
              children: [
                // Play/Pause button
                IconButton(
                  onPressed: _togglePlayPause,
                  icon: Icon(
                    _isPlaying ? Icons.pause_circle : Icons.play_circle,
                    size: 48,
                  ),
                  color: AppColors.primaryColor,
                ),
                const SizedBox(width: 8),

                // Progress slider
                Expanded(
                  child: Column(
                    children: [
                      Slider(
                        value: _position.inSeconds.toDouble(),
                        max: _duration.inSeconds.toDouble() > 0
                            ? _duration.inSeconds.toDouble()
                            : 1,
                        onChanged: (value) async {
                          final position = Duration(seconds: value.toInt());
                          await _audioPlayer.seek(position);
                        },
                        activeColor: AppColors.primaryColor,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _formatDuration(_position),
                              style: const TextStyle(fontSize: 12),
                            ),
                            Text(
                              _formatDuration(_duration),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Contract Checks Tab Widget
class ContractChecksTab extends StatelessWidget {
  final int? clientId;

  const ContractChecksTab({super.key, required this.clientId});

  Future<List<ContractCheck>> _fetchChecks() async {
    if (clientId == null) return [];

    final api = ApiHelper();
    final response = await api.get(
      '/agents/client/$clientId/get_client_contract_checks',
    );

    print('=== CONTRACT CHECKS RESPONSE ===');
    print('Status Code: ${response.statusCode}');
    print('Response Body: ${response.body}');
    print('================================');

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['success'] == true) {
        final List<dynamic> checksList = data['result'] ?? [];
        final checks = checksList
            .map((json) => ContractCheck.fromJson(json))
            .toList();
        // Sort by created_at descending (newest first)
        checks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return checks;
      }
    }
    return [];
  }

  void _showImageDialog(BuildContext context, String imageUrl) {
    // Construct full image URL
    final String fullImageUrl =
        '${ApiHelper.dataBaseUrl}/storage/app/public/$imageUrl';

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          children: [
            InteractiveViewer(
              panEnabled: true,
              minScale: 1.0,
              maxScale: 4.0,
              child: Image.network(
                fullImageUrl,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Center(
                    child: Icon(Icons.error, color: Colors.red, size: 64),
                  );
                },
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 32),
                onPressed: () => Navigator.pop(context),
                style: IconButton.styleFrom(backgroundColor: Colors.black54),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (clientId == null) {
      return Center(
        child: Text(
          'client_id_not_available'.tr(),
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return FutureBuilder<List<ContractCheck>>(
      future: _fetchChecks(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
                const SizedBox(height: 16),
                Text(
                  'error_loading_checks'.tr(),
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          );
        }

        final checks = snapshot.data ?? [];

        if (checks.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.receipt_long_outlined,
                  size: 64,
                  color: Colors.grey.shade300,
                ),
                const SizedBox(height: 16),
                Text(
                  'no_contract_checks'.tr(),
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.78,
          ),
          itemCount: checks.length,
          itemBuilder: (context, index) {
            final check = checks[index];
            return _CheckCard(
              check: check,
              onTap: () => _showImageDialog(context, check.checkPath),
            );
          },
        );
      },
    );
  }
}

// Check Card Widget
class _CheckCard extends StatelessWidget {
  final ContractCheck check;
  final VoidCallback onTap;

  const _CheckCard({required this.check, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // Construct full image URL
    final String fullImageUrl =
        '${ApiHelper.dataBaseUrl}/storage/app/public/${check.checkPath}';

    return GestureDetector(
      onTap: onTap,
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 3,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Image
            AspectRatio(
              aspectRatio: 1.0,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                child: Image.network(
                  fullImageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey.shade200,
                      child: Icon(
                        Icons.broken_image,
                        size: 48,
                        color: Colors.grey.shade400,
                      ),
                    );
                  },
                ),
              ),
            ),

            // Check info
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 8.0,
                vertical: 4.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Contract number
                  Text(
                    check.contract.contractNumber,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DateFormat(
                      'dd.MM.yy HH:mm',
                    ).format(DateTime.parse(check.createdAt)),
                    style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Call Tasks Tab Widget
class CallTasksTab extends StatefulWidget {
  final int contractId;

  const CallTasksTab({super.key, required this.contractId});

  @override
  State<CallTasksTab> createState() => _CallTasksTabState();
}

class _CallTasksTabState extends State<CallTasksTab> {
  final List<CallTask> _tasks = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _currentPage = 1;
  final int _perPage = 15;
  String? _error;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _fetchTasks();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoading && _hasMore) {
        _fetchTasks();
      }
    }
  }

  Future<void> _fetchTasks() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final api = ApiHelper();
      final response = await api.post(
        '/calls/tasks/contract_list/${widget.contractId}',
        {'page': _currentPage, 'per_page': _perPage},
      );

      print('=== CALL TASKS RESPONSE ===');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      print('===========================');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final taskResponse = CallTasksResponse.fromJson(data);

        setState(() {
          _tasks.addAll(taskResponse.data);
          _currentPage++;
          _hasMore = _tasks.length < taskResponse.total;
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'error_loading_tasks'.tr();
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error fetching call tasks: $e');
      setState(() {
        _error = 'error_loading_tasks'.tr();
        _isLoading = false;
      });
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _tasks.clear();
      _currentPage = 1;
      _hasMore = true;
      _error = null;
    });
    await _fetchTasks();
  }

  IconData _getTaskTypeIcon(String taskType) {
    switch (taskType) {
      case 'call':
        return Icons.phone;
      case 'payment_data':
        return Icons.payment;
      case 'reminder':
        return Icons.alarm;
      default:
        return Icons.task;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null && _tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(_error!, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _refresh, child: Text('retry'.tr())),
          ],
        ),
      );
    }

    if (_tasks.isEmpty && !_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.task_outlined, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              'no_actions'.tr(),
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        itemCount: _tasks.length + (_hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= _tasks.length) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            );
          }

          final task = _tasks[index];
          return _CallTaskCard(
            task: task,
            taskTypeIcon: _getTaskTypeIcon(task.taskType),
          );
        },
      ),
    );
  }
}

// Call Task Card Widget
class _CallTaskCard extends StatelessWidget {
  final CallTask task;
  final IconData taskTypeIcon;

  const _CallTaskCard({required this.task, required this.taskTypeIcon});

  DateTime? _parseDate(String dateStr) {
    try {
      // Handle format: 2025.12.12 10:41:00
      final normalized = dateStr.replaceAll('.', '-');
      return DateTime.parse(normalized);
    } catch (e) {
      return null;
    }
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    String? value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        Expanded(
          child: Text(
            value != null && value.isNotEmpty ? value : '-',
            style: TextStyle(
              fontSize: 12,
              color: value != null && value.isNotEmpty
                  ? Colors.black87
                  : Colors.grey[400],
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row with description as title
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(taskTypeIcon, color: AppColors.primaryColor, size: 24),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    task.type?.description.isNotEmpty == true
                        ? task.type!.description
                        : task.taskType.replaceAll('_', ' ').toUpperCase(),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Address type (order from tree_actions_data.dart)
            if (task.addressType != null && task.addressType!.isNotEmpty) ...[
              _buildInfoRow(
                icon: Icons.location_on,
                label: 'address_type'.tr(),
                value: task.addressType,
              ),
              const SizedBox(height: 6),
            ],

            // Notification type
            if (task.notificationType != null &&
                task.notificationType!.isNotEmpty) ...[
              _buildInfoRow(
                icon: Icons.notifications,
                label: 'notification_type'.tr(),
                value: task.notificationType,
              ),
              const SizedBox(height: 6),
            ],

            // Task type (showing type.description)
            if (task.type?.description.isNotEmpty == true) ...[
              _buildInfoRow(
                icon: Icons.assignment,
                label: 'task_type'.tr(),
                value: task.type!.description,
              ),
              const SizedBox(height: 6),
            ],

            // Sub task
            if (task.subTask != null && task.subTask!.isNotEmpty) ...[
              _buildInfoRow(
                icon: Icons.subdirectory_arrow_right,
                label: 'sub_task'.tr(),
                value: task.subTask,
              ),
              const SizedBox(height: 6),
            ],

            // Overdue amount
            if (task.overdueAmount != null && task.overdueAmount! > 0) ...[
              Row(
                children: [
                  Icon(Icons.money_off, size: 18, color: Colors.red[400]),
                  const SizedBox(width: 8),
                  Text(
                    NumberFormat.currency(
                      locale: 'ru_RU',
                      symbol: 'сум',
                    ).format(task.overdueAmount),
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.red[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],

            // User info
            Row(
              children: [
                Icon(Icons.person_outline, size: 18, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text(
                  task.user.name,
                  style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Dates
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 16,
                      color: Colors.grey[500],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _parseDate(task.startDate) != null
                          ? DateFormat(
                              'dd.MM.yyyy',
                            ).format(_parseDate(task.startDate)!)
                          : task.startDate,
                      style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                    ),
                  ],
                ),
                Text(
                  _parseDate(task.createdAt) != null
                      ? DateFormat('HH:mm').format(_parseDate(task.createdAt)!)
                      : '',
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
