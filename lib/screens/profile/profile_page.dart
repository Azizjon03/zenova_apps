import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:async';
import 'dart:convert';
import 'package:legal_mobile/helper/api_helper.dart';
import 'package:legal_mobile/screens/pdf/page/pdf_page.dart';
import 'package:legal_mobile/screens/profile/amount.dart';
import 'package:legal_mobile/services/environment_manager.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../Common/constant/constants.dart';
import '../../Common/constant_message/constant_message.dart';
import '../../helper/router/app_router.dart';
import '../../services/storage_service.dart';
import 'bloc/log_out_bloc.dart';
import 'bloc/log_out_event.dart';
import 'bloc/log_out_state.dart';
import 'bloc/update_password_page.dart';
import 'widgets/profile_navigation_item.dart';
import 'widgets/profile_shimmer_loading.dart';

/// Profile screen displaying user information and navigation options.
///
/// This screen follows Material Design 3 principles with:
/// - Proper surface elevation and tints
/// - 56dp minimum touch targets
/// - Theme-based color scheme
/// - Accessibility improvements
/// - Pull-to-refresh functionality
/// - Skeleton loading state
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _name = "";
  String _phone = "";
  String _passport = "";
  String _pin = "";
  String _address = "";
  bool _isLoading = true;
  int agentId = 0;

  late Future<String> _versionFuture;

  final EnvironmentManager _envManager = EnvironmentManager();
  Timer? _longPressTimer;
  int _pressStartTime = 0;

  @override
  void initState() {
    super.initState();
    _getUserInfo();
    _versionFuture = getAppVersion();
  }

  Future<String> getAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    return packageInfo.version;
  }

  Future<void> _getUserInfo() async {
    setState(() {
      _isLoading = true;
    });

    final store = StorageService();
    final api = ApiHelper();

    try {
      final storedUser = await store.getUser();
      if (storedUser != null) {
        _updateUserInfo(storedUser);
      } else {
        final response = await api.get("/users/me");
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final result = data['result'];
          print("result: $result");
          store.saveUser(result);
          _updateUserInfo(result);
        } else {
          _showError("API error: ${response.statusCode}");
        }
      }
    } catch (e) {
      _showError("Error fetching user info: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _updateUserInfo(Map<String, dynamic> user) {
    setState(() {
      _name = user['name'] ?? "Имя пользователя";
      _phone = user['phone'] ?? "+998 90 123 45 67";
      _passport = user['passport'] ?? "";
      _pin = user['pin'] ?? "";
      _address = user['address'] ?? "";
      agentId = user['id'];
    });
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  void _onLongPressStart() {
    _pressStartTime = DateTime.now().millisecondsSinceEpoch;
    _longPressTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final elapsed = DateTime.now().millisecondsSinceEpoch - _pressStartTime;
      if (elapsed >= 3000) {
        _longPressTimer?.cancel();
        _showEnvironmentDialog();
      }
    });
  }

  void _onLongPressEnd() {
    _longPressTimer?.cancel();
    _pressStartTime = 0;
  }

  Future<void> _showEnvironmentDialog() async {
    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Test Menu'),
        content: Text('Current mode: ${_envManager.currentMode}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await _envManager.toggleMode();
              if (!context.mounted) return;
              Navigator.pop(context);
              if (!context.mounted) return;

              // Show notification
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Switched to ${_envManager.currentMode} mode'),
                  backgroundColor: _envManager.isTestMode
                      ? Colors.orange
                      : Colors.green,
                ),
              );

              // Logout and navigate to login page
              final store = StorageService();
              await store.deleteUser();
              await store.deleteToken();

              if (!context.mounted) return;
              context.router.replace(const LoginRoute());
            },
            child: Text(
              _envManager.isTestMode
                  ? 'Switch to Production'
                  : 'Switch to Test',
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _longPressTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: Text(
          "profile_title".tr(),
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        elevation: 0,
        scrolledUnderElevation: 2,
      ),
      body: _isLoading
          ? const ProfileShimmerLoading()
          : RefreshIndicator(
              onRefresh: _getUserInfo,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Profile header with user name and avatar
                    _buildProfileHeader(theme, colorScheme),
                    const SizedBox(height: 24),

                    // Navigation items section
                    _buildNavigationSection(theme, colorScheme),

                    const SizedBox(height: 24),

                    // User information section
                    _buildUserInfoSection(theme, colorScheme),

                    const SizedBox(height: 24),

                    // Settings section
                    _buildSettingsSection(theme, colorScheme),

                    const SizedBox(height: 24),

                    // Logout button
                    _buildLogoutButton(theme, colorScheme),
                  ],
                ),
              ),
            ),
    );
  }

  /// Builds the profile header with user name, phone, and avatar
  Widget _buildProfileHeader(ThemeData theme, ColorScheme colorScheme) {
    return Semantics(
      label: 'User profile: $_name, $_phone',
      child: Card(
        elevation: 0,
        color: colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // User avatar with initials
              CircleAvatar(
                radius: 32,
                backgroundColor: colorScheme.primaryContainer,
                child: Text(
                  _getInitials(_name),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // User name and phone
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _name,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatPhoneNumber(_phone),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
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

  /// Builds the navigation section with action items
  Widget _buildNavigationSection(ThemeData theme, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        // Padding(
        //   padding: const EdgeInsets.only(left: 4, bottom: 12),
        //   child: Text(
        //     'actions'.tr(), // You can add this to translation files
        //     style: theme.textTheme.titleSmall?.copyWith(
        //       color: colorScheme.onSurfaceVariant,
        //       fontWeight: FontWeight.w600,
        //       letterSpacing: 0.5,
        //     ),
        //   ),
        // ),

        // Navigation items
        ProfileNavigationItem(
          title: 'pdf_title'.tr(),
          leadingIcon: Icons.picture_as_pdf_rounded,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => PdfPage()),
            );
          },
        ),
        const SizedBox(height: 8),

        ProfileNavigationItem(
          title: 'change_password'.tr(),
          leadingIcon: Icons.lock_reset_rounded,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => UpdatePasswordPage()),
            );
          },
        ),
        const SizedBox(height: 8),

        ProfileNavigationItem(
          title: 'revenues'.tr(),
          leadingIcon: Icons.payments_rounded,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => UserAmountPage(agentId: agentId),
              ),
            );
          },
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  /// Builds the user information section
  Widget _buildUserInfoSection(ThemeData theme, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Text(
            'personal_info'.tr(), // Add to translations
            style: theme.textTheme.titleSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),

        // User info card
        Card(
          elevation: 0,
          color: colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                _buildUserInfoRow(
                  theme,
                  colorScheme,
                  Icons.badge_rounded,
                  "pinfl_title".tr(),
                  _pin,
                ),
                const SizedBox(height: 16),
                _buildUserInfoRow(
                  theme,
                  colorScheme,
                  Icons.card_membership_rounded,
                  "passport_title".tr(),
                  _passport.isNotEmpty ? _passport : "-----",
                ),
                const SizedBox(height: 16),
                _buildUserInfoRow(
                  theme,
                  colorScheme,
                  Icons.location_on_rounded,
                  "adress".tr(),
                  _address.isNotEmpty ? _address : "-----",
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Builds a single user info row with icon, label, and value
  Widget _buildUserInfoRow(
    ThemeData theme,
    ColorScheme colorScheme,
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Icon
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer.withOpacity(0.5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 20, color: colorScheme.onPrimaryContainer),
        ),
        const SizedBox(width: 12),

        // Label and value
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Builds the settings section with language and version
  Widget _buildSettingsSection(ThemeData theme, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Text(
            'settings'.tr(), // Add to translations
            style: theme.textTheme.titleSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),

        // Language selector
        const LanguageButton(),
        const SizedBox(height: 8),

        // App version
        FutureBuilder<String>(
          future: _versionFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 56,
                child: Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              );
            } else if (snapshot.hasError) {
              return Text('f_error'.tr());
            } else {
              return GestureDetector(
                onLongPressStart: (_) => _onLongPressStart(),
                onLongPressEnd: (_) => _onLongPressEnd(),
                child: Card(
                  elevation: 0,
                  color: colorScheme.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: colorScheme.secondaryContainer,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.info_outline_rounded,
                                size: 20,
                                color: colorScheme.onSecondaryContainer,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'version_text'.tr(),
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w500,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          snapshot.data.toString(),
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }
          },
        ),
      ],
    );
  }

  /// Builds the logout button with confirmation dialog
  Widget _buildLogoutButton(ThemeData theme, ColorScheme colorScheme) {
    return BlocConsumer<LogOutBloc, LogOutState>(
      listener: (context, state) async {
        if (state is LogOutSuccess || state is LogOutLoading) {
          print("Success");

          final store = StorageService();
          store.deleteUser();
          store.deleteToken();
          SuccessMessage.show(context, "logout_notification_message".tr());
          context.router.replace(LoginRoute());
        } else if (state is LogOutError) {
          print("erroor");
          ErrorMessage.show(context, state.message);
        }
      },
      builder: (context, state) {
        return SizedBox(
          width: double.infinity,
          height: 56,
          child: FilledButton.tonal(
            onPressed: state is LogOutLoading
                ? null
                : () async {
                    final bool? result = await _showLogoutDialog(context);
                    if (result == true) {
                      context.read<LogOutBloc>().add(LogoutButton());
                    }
                  },
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.errorContainer,
              foregroundColor: colorScheme.onErrorContainer,
              disabledBackgroundColor: colorScheme.surfaceContainerHighest,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: state is LogOutLoading
                ? SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.logout_rounded, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        "logout".tr(),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  /// Shows Material Design 3 logout confirmation dialog
  Future<bool?> _showLogoutDialog(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          icon: Icon(Icons.logout_rounded, color: colorScheme.error, size: 32),
          title: Text(
            'logout'.tr(),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            'logout_message'.tr(),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: Text('delete_button_cancel'.tr()),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              style: FilledButton.styleFrom(
                backgroundColor: colorScheme.error,
                foregroundColor: colorScheme.onError,
              ),
              child: Text('delete_button_logout'.tr()),
            ),
          ],
        );
      },
    );
  }

  /// Extracts initials from full name for avatar
  String _getInitials(String fullName) {
    final names = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((n) => n.isNotEmpty)
        .toList();
    if (names.isEmpty) return '';
    if (names.length == 1) return names[0][0].toUpperCase();
    return '${names[0][0]}${names[1][0]}'.toUpperCase();
  }

  /// Formats phone number to +998 (XX) XXX-XX-XX format
  String formatPhoneNumber(String phoneNumber) {
    final cleanPhoneNumber = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanPhoneNumber.length == 12) {
      return '+998 (${cleanPhoneNumber.substring(3, 5)}) ${cleanPhoneNumber.substring(5, 8)}-${cleanPhoneNumber.substring(8, 10)}-${cleanPhoneNumber.substring(10, 12)}';
    }
    return phoneNumber;
  }
}

/// Material Design 3 language selector widget
///
/// Provides a bottom sheet for selecting app language with
/// proper Material 3 styling and accessibility.
class LanguageButton extends StatefulWidget {
  const LanguageButton({super.key});

  @override
  State<LanguageButton> createState() => _LanguageButtonState();
}

class _LanguageButtonState extends State<LanguageButton> {
  String _selectedLanguage = 'ru';

  @override
  void initState() {
    super.initState();
    loadSelectedLanguage();
  }

  Future<void> loadSelectedLanguage() async {
    final storedLanguage = await getLanguage();
    if (storedLanguage != null && mounted) {
      setState(() {
        _selectedLanguage = storedLanguage;
      });
    }
  }

  void _onLanguageSelected(String lang) async {
    await saveLanguage(lang);
    if (mounted) {
      setState(() {
        _selectedLanguage = lang;
      });
    }
  }

  void _showLanguageModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useRootNavigator: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return LanguageSelectionModal(
          selectedLanguage: _selectedLanguage,
          onLanguageSelected: _onLanguageSelected,
        );
      },
    );
  }

  String _getLanguageFlag(String lang) {
    switch (lang) {
      case 'ru':
        return '🇷🇺';
      case 'uk':
        return '🇺🇿';
      case 'en':
        return '🇬🇧';
      case 'uz':
      default:
        return '🇺🇿';
    }
  }

  String _getLanguageName(String lang) {
    switch (lang) {
      case 'ru':
        return 'splash_language_ru'.tr();
      case 'uk':
        return 'splash_language_kr'.tr();
      case 'en':
        return 'splash_language_en'.tr();
      case 'uz':
      default:
        return 'splash_language_uz'.tr();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Semantics(
      label: 'Language selector: ${_getLanguageName(_selectedLanguage)}',
      button: true,
      child: Card(
        elevation: 0,
        color: colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: InkWell(
          onTap: () => _showLanguageModal(context),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                // Language icon
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: colorScheme.tertiaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.language_rounded,
                    size: 20,
                    color: colorScheme.onTertiaryContainer,
                  ),
                ),
                const SizedBox(width: 12),

                // Language title
                Text(
                  'language_title'.tr(),
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: colorScheme.onSurface,
                  ),
                ),

                const Spacer(),

                // Current language with flag
                Row(
                  children: [
                    Text(
                      _getLanguageFlag(_selectedLanguage),
                      style: const TextStyle(fontSize: 20),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _getLanguageName(_selectedLanguage),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Material Design 3 language selection bottom sheet
///
/// Displays available languages with radio buttons for selection.
class LanguageSelectionModal extends StatefulWidget {
  final String selectedLanguage;
  final Function(String) onLanguageSelected;

  const LanguageSelectionModal({
    super.key,
    required this.selectedLanguage,
    required this.onLanguageSelected,
  });

  @override
  State<LanguageSelectionModal> createState() => _LanguageSelectionModalState();
}

class _LanguageSelectionModalState extends State<LanguageSelectionModal> {
  late String _selectedLanguage;

  @override
  void initState() {
    super.initState();
    _selectedLanguage = widget.selectedLanguage;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag handle
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: colorScheme.onSurfaceVariant.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),

                // Title
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'language_title'.tr(),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Language options
                _buildLanguageOption('ru', 'splash_language_ru'.tr(), '🇷🇺'),
                _buildLanguageOption('uz', 'splash_language_uz'.tr(), '🇺🇿'),
                _buildLanguageOption('uk', 'splash_language_kr'.tr(), '🇺🇿'),
                _buildLanguageOption('en', 'splash_language_en'.tr(), '🇬🇧'),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageOption(String value, String title, String flag) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Semantics(
      label: '$title language option',
      selected: _selectedLanguage == value,
      child: RadioListTile<String>(
        value: value,
        groupValue: _selectedLanguage,
        onChanged: (val) {
          if (val != null) {
            setState(() {
              _selectedLanguage = val;
              context.setLocale(Locale(_selectedLanguage));
            });
            widget.onLanguageSelected(_selectedLanguage);
            Navigator.pop(context);
          }
        },
        title: Row(
          children: [
            Text(flag, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 12),
            Text(
              title,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        activeColor: colorScheme.primary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      ),
    );
  }
}
