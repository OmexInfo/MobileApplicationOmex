// String baseURL = "http://192.168.0.30/FMS_API/api/v1/"; //   Local Dhruvi
String baseURL = "http://198.251.74.218/FMS_API/api/v1/"; // Stage
// String baseURL = "https://crane-api.omexinfotech.com/api/v1/"; // Live given by Dhruvi

String loginURL = "${baseURL}authentication";
String changePasswordURL = "${baseURL}resetpassword";

String getProfileURL = "${baseURL}getprofiledata";
String profileUpdateURL = "${baseURL}updateprofiledata";

String vehicleQueryURL = "${baseURL}viewcranequery";
String vehicleQueryGetDataURL = "${baseURL}getlastreadingdatabycraneid";

String vehicleActivityURL = "${baseURL}getcraneactivitylist";
String vehicleActivityInsertURL = "${baseURL}craneactivityfinalsaveoredit";
String vehicleActivityDeleteURL = "${baseURL}deletecraneactivity";

/*---------------------------- Crane Activity  ----------------------------*/
//Get crane activity by id
String vehicleActivityViewURL = "${baseURL}getcraneactivitydatabyid";

/*---------------------------- Mobilization  -----------------------------*/
// List Of Mobilization
String mobilizationListURL = "${baseURL}getmobilizationlist";

//Add New Mobilization
String mobilizationInsertURL = "${baseURL}mobilizationsaveoredit";
String mobilizationToSiteURL = "${baseURL}gettositename";

// Save Received Crane In Mobilization
String mobilizationReceivedURL = "${baseURL}savereceivecrane";

// Delete Mobilization Item
String mobilizationDeleteURL = "${baseURL}deletemobilization";

//Get Particular Mobilization For View And Edit
String getMobilizationDataById = "${baseURL}getmobilizationdatabyid";

/*---------------------------- Consumption  ----------------------------*/

//Main Page List
String consumptionListURL = "${baseURL}getconsumptionlist";

String consumptionGetDataURL = "${baseURL}getlastreadingdatabycraneid";

String consumptionInsertURL = "${baseURL}consumptionsaveoredit";

String consumptionDeleteURL = "${baseURL}deleteconsumption";

// Fetch Consumption Data By ID
String consumptionViewURL = "${baseURL}getconsumptiondatabyid";

String getConsumptionTypeList = "${baseURL}getconsumptiontypelist";

String vehicleTicketGetAssignUserURL = "${baseURL}getuser";
String vehicleTicketIssueCategoryURL = "${baseURL}getissuecategory";
String vehicleTicketAssignURL = "${baseURL}assigncraneticket";
String vehicleTicketListDeleteURL = "${baseURL}deletecraneticketlist";
String vehicleTicketViewDetailsURL = "${baseURL}getcraneticketbyid";
String vehicleTicketGetUserMailURL = "${baseURL}getuseremailbysite";
String vehicleTicketGetUserMailAppURL = "${baseURL}getuseremailbysiteforapp";
String vehicleTicketURL = "${baseURL}getcraneticketlist";
//String vehicleTicketInsertURL = "${baseURL}mtfinalsaveoredit";
String vehicleTicketInsertURL = "${baseURL}craneticketfinalsaveoredit";
String vehicleTicketCheckListURL = "${baseURL}getticketchecklist";
String vehicleTicketCheckListInsertURL = "${baseURL}saveticketchecklist";
String vehicleTicketCheckListDeleteURL = "${baseURL}deleteticketchecklist";
String vehicleTicketInsertCommentURL = "${baseURL}saveticketcomment";
String vehicleTicketCommentURL = "${baseURL}getticketcomment";
String vehicleTicketUpdateURL = "${baseURL}updatecraneticketstatus";
String vehicleTicketCheckOpenCloseURL = "${baseURL}checkcraneticketopenorclose";

String vehicleItemGroupURL = "${baseURL}getitemgroup";
String vehicleItemURL = "${baseURL}getitem";
String vehicleUOMDetailsURL = "${baseURL}getuombyitemid";
String getCraneNoURL = "${baseURL}getcranenumber";
String siteNameURL = "${baseURL}getallsitename";
String userNameURL = "${baseURL}getuser";
String ticketTypeURL = "${baseURL}getticket_type";
String roleURL = "${baseURL}getrole";
String financialURL = "${baseURL}getfinancialyeardetails";
String menuAccessURL = "${baseURL}getpageaccess";

String notificationListURL = "${baseURL}getnotificationhistory";
String deleteNotificationURL = "${baseURL}deletenotificationhistory";
String readnotification = "${baseURL}readnotification";
String logoutURL = "${baseURL}deactivatedeviceid";

String dashboardVehicleCountURL = "${baseURL}getstatuscountdashboard";
String dashboardVehicleListURL = "${baseURL}getdashboardcranedata";

/*---------------------------- Unit Of Measurement  ----------------------------*/
String getUOM = "${baseURL}getuom";

/*---------------------------- Attendance  ----------------------------*/
// list
String gettodayattendence = "${baseURL}gettodayattendence";

// Punch in and Punch out
String attendenceentry = "${baseURL}attendenceentry";

/*---------------------------- Advance Request  ----------------------------*/
// list
String getAdvanceRequestList = "${baseURL}getadvancerequestlist";

// delete
String deleteAdvanceRequest = "${baseURL}deleteadvancerequest";

// Confirmation for approve
String advanceRequestConfirmation = "${baseURL}advancerequestconfirmation";

// View / Show
String getadvancerequestbyid = "${baseURL}getadvancerequestbyid";

// add/insert
String advanceRequestSaveOrEdit = "${baseURL}advancerequestsaveoredit";

// head name
String getExpenseHeadName = "${baseURL}getexpenseheadname";

String getAdvanceRequestDetailsById = "${baseURL}getadvancerequestdetailsbyid";
String advanceRequestDetailsSaveOrEdit =
    "${baseURL}advancerequestdetailssaveoredit";
String deleteAdvanceRequestDetails = "${baseURL}deleteadvancerequestdetails";

/*---------------------------- Expense Entry  ----------------------------*/
// List
String getExpenseEntryList = "${baseURL}getexpenseentrylist";

// Delete
String deleteExpenseEntry = "${baseURL}deleteexpenseentry";

// save / edit expense entry
String expenseEntrySaveOrEdit = "${baseURL}expenseentrysaveoredit";

// Confirmation for approve expense entry
String expenseEntryConfirmation = "${baseURL}expenseentryconfirmation";

// Expense entry details list
String getExpenseEntryDetailsList = "${baseURL}getexpenseentrydetailslist";

// Get expense entry details using ID
String getExpenseEntryDetailsById = "${baseURL}getexpenseentrydetailsbyid";

//Delete expense entry details
String deleteExpenseEntryDetails = "${baseURL}deleteexpenseentrydetails";

//Expense entry details save/ update
String expenseEntryDetailsSaveOrEdit =
    "${baseURL}expenseentrydetailssaveoredit";

//Expense entry view using ID
String getexpenseentrybyid = "${baseURL}getexpenseentrybyid";

// Get site name for expense entry
String getSiteNameFromView = "${baseURL}getsitenamefromview";

// Get Crane Number for expense entry
String getCraneNumberFromView = "${baseURL}getcranenumberfromview";

/*----------------------------  Vendor  ----------------------------*/
// get vendor list
String getVendor = "${baseURL}getvendor";

/*----------------------------  Remain Balance  ----------------------------*/
// get expense entry remain balance
String getExpenseEntryRemainingBalance =
    "${baseURL}getexpenseentryremainingbalance";

/*----------------------------  GST Number  ----------------------------*/
// get gst number using vendor id
String getGstInfo = "${baseURL}getgstinfo";

/*----------------------------  common api more then 1 use  ----------------------------*/
String getLastReadingDataByCraneId = "${baseURL}getlastreadingdatabycraneid";

//get site name by users
String getSiteNameByUser = "${baseURL}getsitenamebyuser";

// Dummy Image No Photo
String imgNoPhoto =
    'https://t4.ftcdn.net/jpg/04/70/29/97/360_F_470299797_UD0eoVMMSUbHCcNJCdv2t8B2g1GVqYgs.jpg';
