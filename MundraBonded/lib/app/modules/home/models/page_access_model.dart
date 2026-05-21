class PageMenuResponse {
  final int statusCode;
  final String status;
  final String message;
  final List<MobilePageMenu> data;

  PageMenuResponse({
    required this.statusCode,
    required this.status,
    required this.message,
    required this.data,
  });

  factory PageMenuResponse.fromJson(Map<String, dynamic> json) {
    return PageMenuResponse(
      statusCode: json['statuscode'],
      status: json['status'],
      message: json['message'],
      data: (json['data'] as List).map((item) => MobilePageMenu.fromJson(item)).toList(),
    );
  }
}

class MobilePageMenu {
  final int mobilePageMenuId;
  final String menuName;
  final bool flagView;

  MobilePageMenu({
    required this.mobilePageMenuId,
    required this.menuName,
    required this.flagView,
  });

  factory MobilePageMenu.fromJson(Map<String, dynamic> json) {
    return MobilePageMenu(
      mobilePageMenuId: json['mobile_pagemenu_id'],
      menuName: json['menu_name'],
      flagView: json['flag_view'],
    );
  }
}
