import 'package:get_storage/get_storage.dart';

class Storagecontroller {
  final storage = GetStorage();
  
  // save tokens
  void saveLoginToken({required String  accessToken, required String refreshToken}){
    storage.write("accessToken", accessToken);
    storage.write("refreshToken", refreshToken);
  }

  // get accessToken
  String? getAccessToken(){
    return storage.read("accessToken") ?? "";
  }
  // get refreshToken
  String? getrefreshToken(){
    return storage.read("refreshToken") ?? "";
  }
}