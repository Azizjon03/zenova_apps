import 'dart:async';
import 'dart:io';
import 'package:auto_route/annotations.dart';
import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:legal_mobile/helper/colors.dart';
import 'package:legal_mobile/helper/router/app_router.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import '../../Common/constant_message/constant_message.dart';
import '../../services/environment_manager.dart';
import 'bloc/login_bloc.dart';
import 'bloc/login_event.dart';
import 'bloc/login_state.dart';

@RoutePage()
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _eventNameController = TextEditingController();
  final _eventDescriptionController = TextEditingController();
  final _eventNameFocusNode = FocusNode();
  final _eventDescriptionFocusNode = FocusNode();
  late final LoginBloc _loginBloc;

  bool showContainer = false;
  bool _isPhoneError = false;
  bool _isPasswordError = false;

  // Environment switching
  final EnvironmentManager _envManager = EnvironmentManager();
  Timer? _longPressTimer;
  int _pressStartTime = 0;
  int _tapCount = 0;
  Timer? _tapTimer;

  @override
  void initState() {
    super.initState();
    _loginBloc = LoginBloc();
    _eventNameController.addListener(_resetErrors);
    _eventDescriptionController.addListener(_resetErrors);
  }

  void _resetErrors() {
    setState(() {
      _isPhoneError = false;
      _isPasswordError = false;
    });
  }

  // 3x tap uchun
  void _onTripleTap() {
    _tapCount++;
    _tapTimer?.cancel();
    _tapTimer = Timer(const Duration(milliseconds: 500), () {
      _tapCount = 0;
    });
    if (_tapCount >= 3) {
      _tapCount = 0;
      _tapTimer?.cancel();
      _showEnvironmentDialog();
    }
  }

  // Long press uchun (zaxira)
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
        title: const Text('Environment'),
        content: Text('Hozirgi rejim: ${_envManager.currentMode}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Bekor'),
          ),
          ElevatedButton(
            onPressed: () async {
              await _envManager.toggleMode();
              if (!context.mounted) return;
              Navigator.pop(context);
              if (!mounted) return;
              ScaffoldMessenger.of(this.context).showSnackBar(
                SnackBar(
                  content: Text('${_envManager.currentMode} rejimiga o\'tildi'),
                  backgroundColor: _envManager.isTestMode
                      ? Colors.orange
                      : Colors.green,
                ),
              );
            },
            child: Text(
              _envManager.isTestMode
                  ? 'Production ga o\'tish'
                  : 'Test ga o\'tish',
            ),
          ),
        ],
      ),
    );
  }

  final maskFormatter = MaskTextInputFormatter(
    mask: '(##) ### ## ##',
    filter: {"#": RegExp(r'[0-9]')},
  );

  @override
  void dispose() {
    _longPressTimer?.cancel();
    _tapTimer?.cancel();
    _loginBloc.close();
    _eventNameController.dispose();
    _eventDescriptionController.dispose();
    _eventNameFocusNode.dispose();
    _eventDescriptionFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.locale;

    return BlocProvider.value(
      value: _loginBloc,
      child: WillPopScope(
        onWillPop: () async {
          SystemNavigator.pop();
          return false;
        },
        child: GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          child: Scaffold(
            resizeToAvoidBottomInset: true,
            backgroundColor: Colors.white,
            appBar: AppBar(
              automaticallyImplyLeading: false,
              backgroundColor: Colors.white,
              title: GestureDetector(
                onTap: _onTripleTap,
                onLongPressStart: (_) => _onLongPressStart(),
                onLongPressEnd: (_) => _onLongPressEnd(),
                child: Container(
                  color: Colors.transparent,
                  width: double.infinity,
                  height: kToolbarHeight,
                ),
              ),
            ),
            body: Container(
              padding: EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          BlocListener<LoginBloc, LoginState>(
                            listener: (context, state) async {
                              if (state is LoginFailure) {
                                setState(() {
                                  _isPhoneError = true;
                                  _isPasswordError = true;
                                  showContainer = true;
                                });
                                ErrorMessage.show(context, state.error);
                              } else if (state is LoginLoading) {
                                setState(() {
                                  showContainer = false;
                                });
                              } else if (state is LoginSuccess) {
                                SuccessMessage.show(
                                  context,
                                  "login_successful".tr(),
                                );
                                context.router.push(MainRoute());
                              }
                            },
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  SizedBox(height: 40.0),
                                  Text(
                                    "login_title".tr(),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textColorBlack,
                                      fontSize: 19,
                                    ),
                                  ),
                                  Text(
                                    "login_title_two".tr(),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.bottomnavigationColor,
                                      fontSize: 13,
                                    ),
                                  ),
                                  SizedBox(height: 16.0),
                                  BlocBuilder<LoginBloc, LoginState>(
                                    builder: (context, state) {
                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "login_phone_title".tr(),
                                            style: TextStyle(
                                              fontWeight: FontWeight.w500,
                                              color: AppColors
                                                  .bottomnavigationColor,
                                              fontSize: 11,
                                            ),
                                          ),
                                          SizedBox(height: 4),
                                          TextFormField(
                                            controller: _eventNameController,
                                            focusNode: _eventNameFocusNode,
                                            obscureText: false,
                                            autofocus: true,
                                            inputFormatters: [
                                              FilteringTextInputFormatter
                                                  .digitsOnly,
                                              LengthLimitingTextInputFormatter(
                                                9,
                                              ),
                                              maskFormatter,
                                            ],
                                            keyboardType: TextInputType.phone,
                                            style: TextStyle(
                                              color: _isPhoneError
                                                  ? Colors.red
                                                  : Color(0xFF171717),
                                              fontSize: 15,
                                              fontWeight: FontWeight.w500,
                                            ),
                                            textInputAction:
                                                TextInputAction.next,
                                            decoration: InputDecoration(
                                              border: InputBorder.none,
                                              filled: true,
                                              fillColor: Colors.white,
                                              prefixIcon: Padding(
                                                padding: const EdgeInsets.only(
                                                  left: 15,
                                                  right: 4,
                                                ),
                                                child: Text(
                                                  "+998",
                                                  style: TextStyle(
                                                    color: _isPhoneError
                                                        ? Colors.red
                                                        : Color(0xFF737373),
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ),
                                              prefixIconConstraints:
                                                  BoxConstraints(
                                                    minWidth: 0,
                                                    minHeight: 0,
                                                  ),
                                              suffixIcon:
                                                  _eventNameController
                                                      .text
                                                      .isNotEmpty
                                                  ? GestureDetector(
                                                      onTap: () {
                                                        _eventNameController
                                                            .clear();
                                                      },
                                                      child: Icon(
                                                        Icons.clear,
                                                        color: _isPhoneError
                                                            ? Colors.red
                                                            : Color(0xFF919191),
                                                        size: 20,
                                                      ),
                                                    )
                                                  : null,
                                              enabledBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(5),
                                                borderSide: BorderSide(
                                                  width: 2,
                                                  color: _isPhoneError
                                                      ? Colors.red
                                                      : AppColors
                                                            .loginBorderColor,
                                                ),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(3),
                                                borderSide: BorderSide(
                                                  width: 2,
                                                  color: AppColors
                                                      .loginBorderActivColor,
                                                ),
                                              ),
                                            ),
                                            onChanged: (text) {
                                              // Check for 9 digits (formatted as "(##) ### ## ##")
                                              final digitsOnly = text
                                                  .replaceAll(
                                                    RegExp(r'\D'),
                                                    '',
                                                  );
                                              if (digitsOnly.length == 9) {
                                                FocusScope.of(
                                                  context,
                                                ).requestFocus(
                                                  _eventDescriptionFocusNode,
                                                );
                                              }
                                            },
                                          ),
                                          SizedBox(height: 16.0),
                                          Text(
                                            "login_password_title".tr(),
                                            style: TextStyle(
                                              fontWeight: FontWeight.w500,
                                              color: AppColors
                                                  .bottomnavigationColor,
                                              fontSize: 11,
                                            ),
                                          ),
                                          SizedBox(height: 4),
                                          CustomTextFormField(
                                            controller:
                                                _eventDescriptionController,
                                            obscureText: true,
                                            focusNode:
                                                _eventDescriptionFocusNode,
                                            hasError: _isPasswordError,
                                            textInputAction:
                                                TextInputAction.done,
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 8),
                  BlocBuilder<LoginBloc, LoginState>(
                    builder: (context, state) {
                      final bool isFieldsFilled =
                          _eventNameController.text.isNotEmpty &&
                          _eventDescriptionController.text.isNotEmpty;
                      final bool isLoading = state is LoginLoading;

                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            height: 50,
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: (isFieldsFilled && !isLoading)
                                  ? () {
                                      // Navigator.push(context, MaterialPageRoute(builder: (context)=>HomePage()));

                                      if (_formKey.currentState?.validate() ??
                                          false) {
                                        context.read<LoginBloc>().add(
                                          LoginButtonPressed(
                                            phoneNumber:
                                                "998${_eventNameController.text.replaceAll(RegExp(r'\D'), '')}",
                                            password:
                                                _eventDescriptionController
                                                    .text,
                                          ),
                                        );
                                      }
                                    }
                                  : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: (isFieldsFilled && !isLoading)
                                    ? AppColors.loginButtonColor
                                    : AppColors.loginButtonNotActivColor,
                                padding: EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25),
                                ),
                              ),
                              child: Text(
                                "login_button".tr(),
                                style: TextStyle(
                                  color: state is LoginLoading
                                      ? Colors.transparent
                                      : Colors.white,
                                ),
                              ),
                            ),
                          ),
                          if (state is LoginLoading)
                            SpinKitCircle(color: Colors.white, size: 40),
                        ],
                      );
                    },
                  ),
                  if (Platform.isIOS) SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final String text = newValue.text;

    // Remove all non-digit characters to get the raw digits
    String digits = text.replaceAll(RegExp(r'[^\d]'), '');

    // Format the string by adding parentheses and spaces as needed
    String formattedText;
    if (digits.length > 9) {
      // Cap the maximum number of digits to 9 (to prevent overflows)
      digits = digits.substring(0, 9);
    }

    if (digits.length >= 7) {
      // Format: (XX) XXX XX XX
      formattedText =
          '(${digits.substring(0, 2)}) ${digits.substring(2, 5)} ${digits.substring(5, 7)} ${digits.substring(7)}';
    } else if (digits.length >= 5) {
      // Format: (XX) XXX XX
      formattedText =
          '(${digits.substring(0, 2)}) ${digits.substring(2, 5)} ${digits.substring(5)}';
    } else if (digits.length >= 2) {
      // Format: (XX) XXX
      formattedText = '(${digits.substring(0, 2)}) ${digits.substring(2)}';
    } else if (digits.length == 1) {
      // Format: (X)
      formattedText = '(${digits.substring(0, 1)})';
    } else {
      formattedText = '';
    }

    // Adjust cursor position
    int cursorPosition = formattedText.length;

    // If the user deletes text, keep the cursor at the current location
    if (oldValue.text.length > newValue.text.length) {
      cursorPosition = newValue.selection.end;
    }

    // Return the updated text with the adjusted cursor position
    return TextEditingValue(
      text: formattedText,
      selection: TextSelection.collapsed(offset: cursorPosition),
    );
  }
}

class CustomTextFormField extends StatefulWidget {
  const CustomTextFormField({
    super.key,
    this.height = 55,
    this.autofillHints,
    this.enableSuggestions,
    this.hint,
    this.prefixText,
    this.controller,
    this.inputType,
    this.keyboardType,
    this.obscureText = false,
    this.readOnly = false,
    this.minLines,
    this.maxLines = 1,
    this.enabled = true,
    this.enabledColor,
    this.disabledColor,
    this.label,
    this.onChanged,
    this.inputFormatters,
    this.textInputAction,
    this.maxLength = 1000,
    this.textAlign = TextAlign.start,
    this.validator,
    this.autoValidateMode,
    this.textCapitalization,
    this.isStrokeEnabled = true,
    this.prefixIcon,
    this.suffixIcon,
    this.clearText = false,
    this.focusNode,
    this.hasSuffixIcon = false,
    this.hasError = false, // New property to indicate an error state
  });

  final double? height;
  final String? hint;
  final String? label;
  final String? prefixText;
  final Iterable<String>? autofillHints;
  final bool? enableSuggestions;
  final TextInputType? inputType;
  final TextInputType? keyboardType;
  final TextEditingController? controller;
  final bool obscureText;
  final bool clearText;
  final bool readOnly;
  final int? minLines;
  final int? maxLines;
  final int maxLength;
  final bool enabled;
  final TextCapitalization? textCapitalization;
  final TextAlign textAlign;
  final TextInputAction? textInputAction;
  final TextInputFormatter? inputFormatters;
  final Function(String text)? onChanged;
  final AutovalidateMode? autoValidateMode;
  final String? Function(String? text)? validator;
  final Color? enabledColor;
  final Color? disabledColor;
  final bool isStrokeEnabled;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool hasSuffixIcon;
  final FocusNode? focusNode;

  final bool hasError; // New property to indicate an error state

  @override
  State<CustomTextFormField> createState() => _CustomTextFormFieldState();
}

class _CustomTextFormFieldState extends State<CustomTextFormField> {
  // final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;
  bool _passwordVisible = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode?.addListener(_handleFocusChange);
    _passwordVisible = widget.obscureText;
  }

  void _handleFocusChange() {
    if (widget.focusNode?.hasFocus != _isFocused) {
      setState(() {
        _isFocused = widget.focusNode!.hasFocus;
      });
    }
  }

  @override
  void dispose() {
    widget.focusNode?.removeListener(_handleFocusChange);
    widget.focusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final borderColor = widget.hasError
        ? Colors.red
        : ((widget.focusNode?.hasFocus ?? false)
              ? AppColors.loginBorderActivColor
              : AppColors.loginBorderColor);
    final textColor = widget.hasError ? Colors.red : Color(0xFF171717);

    return Container(
      padding: EdgeInsets.only(left: 15, right: 7, top: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        color: Colors.white,
        border: Border.all(color: borderColor, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.transparent,
            spreadRadius: 1,
            blurRadius: 4,
            offset: Offset(0, 0),
          ),
        ],
      ),
      height: widget.height,
      child: TextFormField(
        validator: widget.validator,
        autofillHints: widget.autofillHints,
        textAlign: widget.textAlign,
        textAlignVertical: TextAlignVertical.center,
        focusNode: widget.focusNode,
        autovalidateMode: widget.autoValidateMode,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
        textCapitalization:
            widget.textCapitalization ?? TextCapitalization.none,
        controller: widget.controller,
        keyboardType: widget.inputType,
        minLines: widget.minLines,
        maxLines: widget.maxLines,
        readOnly: widget.readOnly,
        enabled: widget.enabled,
        enableSuggestions: widget.enableSuggestions ?? true,
        textInputAction: widget.textInputAction,
        onChanged: widget.onChanged,
        inputFormatters: widget.inputFormatters != null
            ? [widget.inputFormatters!]
            : null,
        decoration: InputDecoration(
          hintText: widget.hint,
          fillColor: Colors.transparent,
          hintStyle: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: widget.hasError ? Colors.red.shade200 : Colors.grey,
          ),
          filled: true,
          contentPadding: EdgeInsets.only(top: 2, bottom: 5),
          labelText: widget.label,
          labelStyle: TextStyle(
            color: widget.hasError ? Colors.red : Color(0xFF848282),
            fontWeight: FontWeight.w400,
          ),
          isDense: false,
          prefixIcon: widget.prefixIcon != null
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 10, top: 10, right: 5),
                  child: widget.prefixIcon,
                )
              : null,
          suffixIcon: widget.obscureText
              ? InkWell(
                  onTap: () {
                    setState(() {
                      _passwordVisible = !_passwordVisible;
                    });
                  },
                  child: Icon(
                    _passwordVisible ? Icons.visibility_off : Icons.visibility,
                    color: widget.hasError ? Colors.red : Color(0xFFB4B1B1),
                  ),
                )
              : (widget.clearText && (widget.focusNode?.hasFocus ?? false))
              ? InkWell(
                  onTap: () {
                    widget.controller?.clear();
                  },
                  child: widget.suffixIcon,
                )
              : null,
          border: InputBorder.none,
          prefixText: widget.prefixText,
          prefixStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
        ),
        obscureText: _passwordVisible,
      ),
    );
  }
}
