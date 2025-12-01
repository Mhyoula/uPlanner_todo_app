import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';


class Session {
  static const userNameKey = 'userName';
  static const userEmailKey = 'userEmail';
   static const lastEmailKey = 'lastEmail';
   static const namesByEmailKey = 'namesByEmail';

   static Future<void> saveUser(String name, {required String email}) async{
     final prefs = await SharedPreferences.getInstance();
     await prefs.setString(userNameKey,name);
     await prefs.setString(userEmailKey, email);
     await prefs.setString(lastEmailKey, email);
     final raw = prefs.getString(namesByEmailKey);
     final map = raw != null ? Map<String,dynamic>.from(jsonDecode(raw)) : <String,dynamic>{};
     map[email] = name;
     await prefs.setString(namesByEmailKey, jsonEncode(map));
   }
   static Future<String?>loadUser() async{
     final prefs = await SharedPreferences.getInstance();
     return prefs.getString(userNameKey);
   }
   static Future<String?>loadEmail() async{
     final prefs = await SharedPreferences.getInstance();
     return prefs.getString(userEmailKey);
   }
   static Future<String?> loadUserByEmail(String email) async{
     final prefs = await SharedPreferences.getInstance();
     final raw = prefs.getString(namesByEmailKey);
     if(raw==null) return null;
     final map = Map<String,dynamic>.from(jsonDecode(raw));
     return map[email]?.toString();
   }
   static Future<void> clearUser() async{
     final prefs = await SharedPreferences.getInstance();
     await prefs.remove(userEmailKey);
     await prefs.remove(lastEmailKey);
     // On conserve le mapping email->nom pour reconnexion.
   }
}
