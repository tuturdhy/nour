import 'package:flutter/foundation.dart';
import '../models/child_profile.dart';
import '../models/chat_message.dart';

class ProfileProvider extends ChangeNotifier {
  ChildProfile? currentProfile;
  List<ChatMessage> chatHistory = [];

  bool get hasProfile => currentProfile != null;

  // ✅ Corrected: Simple synchronous setter
  void setProfile(ChildProfile profile) {
    currentProfile = profile;
    notifyListeners();
  }

  // ✅ Optional: If you need async save to backend, create separate method
  Future<void> saveProfile(ChildProfile profile) async {
    currentProfile = profile;
    // TODO: Add API call here if needed
    // await ApiService.saveProfileToServer(profile);
    notifyListeners();
  }

  Future<void> addMessage(ChatMessage message) async {
    chatHistory.add(message);
    notifyListeners();
  }

  void clearChat() {
    chatHistory.clear();
    notifyListeners();
  }

  void logout() {
    currentProfile = null;
    chatHistory.clear();
    notifyListeners();
  }
}