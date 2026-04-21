


import '../model/pdf_model.dart';

abstract class PdfState {}

class PdfInitial extends PdfState {}

class PdfLoading extends PdfState {}
class PdfSuccesTwo extends PdfState {
  final String message;

  PdfSuccesTwo({required this.message});
}


class PdfSuccess extends PdfState {
  final List<PdfModel> pdfmodel;

  PdfSuccess({required this.pdfmodel});
}

class PdfFailure extends PdfState {
  final String error;

  PdfFailure({required this.error});
}
class PdfFailureTwo extends PdfState {
  final String error;

  PdfFailureTwo({required this.error});
}
