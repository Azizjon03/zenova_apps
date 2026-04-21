import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:legal_mobile/Common/constant_message/constant_message.dart';
import 'package:legal_mobile/helper/colors.dart';

import '../../../Common/app_asset/app_asset.dart';
import '../bloc/pdf_bloc.dart';
import '../bloc/pdf_event.dart';
import '../bloc/pdf_state.dart';
import '../widget/child_page.dart';

class PdfPage extends StatefulWidget {
  const PdfPage({super.key});

  @override
  State<PdfPage> createState() => _PdfPageState();
}

class _PdfPageState extends State<PdfPage> {
  @override
  void initState() {
    super.initState();
    context.read<PdfBloc>().add(PdfButton());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF7F7F7),
      appBar: AppBar(
        backgroundColor: Color(0xFFF7F7F7),
        title: Text(
          "PDF файлы",
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w500,
            color: AppColors.textColorBlack,
          ),
        ),
        centerTitle: true,
      ),
      body: BlocListener<PdfBloc, PdfState>(
        listener: (context, state) {
          if (state is PdfSuccesTwo) {
            SuccessMessage.show(context, state.message);

            // Reload PDF list after successful attorney creation
            context.read<PdfBloc>().add(PdfButton());
          } else if (state is PdfFailureTwo) {
            ErrorMessage.show(context, state.error);

            // Reload PDF list after error to remove loading state
            context.read<PdfBloc>().add(PdfButton());
          }
        },
        child: BlocBuilder<PdfBloc, PdfState>(
          builder: (context, state) {
            // Show loading for PdfLoading state
            if (state is PdfLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            // Show error message
            else if (state is PdfFailure) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      state.error,
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        context.read<PdfBloc>().add(PdfButton());
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF5E4DB2),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Qayta urinish',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }
            // Show PDF list or empty state button
            else if (state is PdfSuccess) {
              String formatDate(String date) {
                final dateFormatter = DateFormat('dd.MM.yyyy');
                return dateFormatter.format(DateTime.parse(date));
              }

              if (state.pdfmodel.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Center(
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          context.read<PdfBloc>().add(PdfNotDataButton());
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF5E4DB2),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'get_attorney',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                            fontSize: 15,
                          ),
                        ).tr(),
                      ),
                    ),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(8.0),
                itemCount: state.pdfmodel.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () {
                      print(state.pdfmodel[0].uid);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChildPdfPage(
                            uid: state.pdfmodel[index].uid ?? "",
                            name: state.pdfmodel[index].company?.end_date ?? "",
                          ),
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
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SvgPicture.asset(Assets.Icon_pdf),
                          Column(
                            children: [
                              Text(
                                state.pdfmodel[index].company?.end_date ?? "",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textColorBlack,
                                ),
                              ),
                              Text(
                                formatDate(
                                  state.pdfmodel[index].end_date ?? "",
                                ),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.bottomnavigationColor,
                                ),
                              ),
                            ],
                          ),
                          SvgPicture.asset(Assets.Icon_eye),
                        ],
                      ),
                    ),
                  );
                },
              );
            }

            return const Center(child: Text("Выберите вкладку"));
          },
        ),
      ),
    );
  }
}
