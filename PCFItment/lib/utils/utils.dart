import 'package:flutter/cupertino.dart';
import 'package:pcfitment/controller/dashboard_controller.dart';

import '../apihandle/app_exceptions.dart';
import '../widgets/snackbar.dart';

int getCrossAxisCount(BuildContext context) {
  final width = MediaQuery.of(context).size.width;

  if (width < 600) {
    return 3;
  } else if (width < 1024) {
    return 6;
  } else {
    return 8;
  }
}

enum SelectedLanguage { english, chinese }

void handleError(BuildContext context, Object error) {
  if (error is BadRequestException) {
    var message = error.message;
    snackBarErrorMsg(context, message!);
  } else if (error is TimeOutException) {
    var message = error.message;
    snackBarErrorMsg(context, message!);
  } else if (error is FetchDataException) {
    var message = error.message;
    snackBarErrorMsg(context, message!);
  } else if (error is ApiNotRespondingException) {
    snackBarErrorMsg(context, 'Oops! It took longer to respond.');
  } else if (error is UnAuthorizedException) {
    DashboardController().logout(context);
  } else if (error is SocketException) {
    var message = error.message;
    snackBarErrorMsg(context, 'Socket error occurred: $message');
  } else {
    snackBarErrorMsg(context, 'Unexpected error occurred.');
  }
}
