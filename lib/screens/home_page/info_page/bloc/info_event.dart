abstract class InfoEvent {}

class FetchInfo extends InfoEvent {
  final String reason;
  final int page;
  final String status;

  FetchInfo(this.reason, this.page,this.status);
}
