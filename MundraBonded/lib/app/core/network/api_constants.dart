// String baseURL = "http://192.168.0.30/PRIVATE_WAREHOUSE_API/api/v1/"; //Local
// String baseURL = "http://192.168.0.30/BONDED_CHENNAI_MOB_API/api/v1/"; //Live
// String baseURL = "http://103.190.238.229:541/mundra-bonded-mobile-api/api/v1/"; //Live
// String baseURL = "http://103.190.238.229:541/chennai-bonded-mobile-api/api/v1/"; //Live
// String baseURL = "http://103.190.239.36:541/"; //Live New 103
String baseURL1 = "http://103.190.239.36:541/"; //Live New 103

// String baseURL = "http://117.254.199.98:541/mundra-bonded-mobile-api/api/v1/"; //Live
// String baseURL = "http://117.254.199.98:541/chennai-bonded-mobile-api/api/v1/"; //Live
enum Flavor { Mundra, Chennai }

class ApiConstants {
  static late Flavor appFlavor;

  static String get baseURL {
    switch (appFlavor) {
      case Flavor.Mundra:
        // return "${baseURL1}mundra-bonded-mobile-api/api/v1/";
        return "http://bondmundraapi.seabirdcfs.com/api/v1/";

      case Flavor.Chennai:
        // return "${baseURL1}chennai-bonded-mobile-api/api/v1/";
        return "http://bondchennaiapi.seabirdcfs.com/api/v1/";
    }
  }

  static String get flavorName => appFlavor.toString().split('.').last;
}
