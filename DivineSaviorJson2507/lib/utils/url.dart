String baseURL = "https://divinesaviorapi.omexinfotech.com/api/v1/";
// String baseURL = "http://198.251.74.218/divinesaviorapi/api/v1/";
// String baseURL = "http://192.168.0.30/DivineSavioPharma_API/api/v1/";

String deleteDoctorsURL = "${baseURL}deleteDoctor";
String deleteProductsURL = "${baseURL}deleteProduct";

String loginURL = "${baseURL}authentication";
String changePasswordURL = "${baseURL}resetpassword";

String getProfileURL = "${baseURL}getprofiledata";
String profileUpdateURL = "${baseURL}updateprofiledata";

String notificationListURL = "${baseURL}getnotificationhistory";
String deleteNotificationURL = "${baseURL}deletenotificationhistory";
String logoutURL = "${baseURL}deactivatedeviceid";
String categoryListURL = "${baseURL}getcategory";
String doctorListURL = "${baseURL}doctorlist";
String productWithPaginationListURL = "${baseURL}getproductlist";
String productWithoutPaginationListURL = "${baseURL}getproductbydoctor";
String productImageViewURL = "${baseURL}getproductforview";
String insertDoctorURL = "${baseURL}insertdoctor";
String insertProductURL = "${baseURL}insertproductlisting";
String deleteDoctorURL = "${baseURL}deletedoctor";
String getdoctorproductforview = "${baseURL}getdoctorproductforview";
//Label for app
String getapplabels = "${baseURL}getapplabels";
String noImg = 'https://divinesavior.omexinfotech.com//Album/ProfilePicture/no-image.PNG';
//ADMIN
//sa@1234