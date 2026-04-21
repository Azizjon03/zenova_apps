import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:legal_mobile/helper/api_helper.dart';
import 'package:legal_mobile/helper/colors.dart';
import 'package:legal_mobile/screens/profile/bloc/log_out_bloc.dart';
import 'package:legal_mobile/screens/profile/bloc/log_out_event.dart';
import 'package:legal_mobile/services/storage_service.dart';

import '../../../helper/router/app_router.dart';

class UpdatePasswordPage extends StatefulWidget {
  const UpdatePasswordPage({super.key});

  @override
  _UpdatePasswordPageState createState() => _UpdatePasswordPageState();
}

class _UpdatePasswordPageState extends State<UpdatePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _updatePassword() async {
    if (!_formKey.currentState!.validate()) return;

    final api = ApiHelper();
    try {
      final response = await api.patch("/users/update_password", {
        "current_password": _oldPasswordController.text,
        "new_password": _newPasswordController.text,
        "new_password_confirmation": _confirmPasswordController.text,
      });
      print('Response status code: ${response.statusCode}');
      print("test update password");
      print('Response body: ${response.body}');
      _handleSuccess();
    } catch (e) {
      print('Error: $e');
      final errorMessage = _parseError(e);
      _showError(errorMessage);
    }
  }

  void _handleSuccess() {
    final store = StorageService();
    store.deleteUser();
    store.deleteToken();
    LogOutBloc().add(LogoutButton());
    context.router.replace(LoginRoute());
    _showMessage('password_changed_successfully'.tr());
  }

  String _parseError(dynamic error) {
    if (error is Map<String, dynamic> &&
        error['errors'] is List &&
        error['errors'].isNotEmpty) {
      return error['errors'][0]['message']['message'] ??
          'password_update_error'.tr();
    }
    return 'password_update_error'.tr();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _showError(String errorMessage) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('change_password'.tr()), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPasswordField(
                controller: _oldPasswordController,
                label: 'old_password'.tr(),
                validator: (value) =>
                    value == null || value.isEmpty ? 'old_password'.tr() : null,
              ),
              const SizedBox(height: 16),
              _buildPasswordField(
                controller: _newPasswordController,
                label: 'new_password'.tr(),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'new_password'.tr();
                  }
                  if (value.length < 6) {
                    return 'password_config'.tr();
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _buildPasswordField(
                controller: _confirmPasswordController,
                label: 'confirm_password'.tr(),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'confirm_password'.tr();
                  }
                  if (value != _newPasswordController.text) {
                    return 'password_error'.tr();
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _updatePassword,
                  style: ElevatedButton.styleFrom(
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: AppColors.loginButtonColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'change_password_button'.tr(),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: true,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator: validator,
    );
  }
}
