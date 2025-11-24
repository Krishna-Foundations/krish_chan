import 'package:flutter/material.dart';

import '../../features/auth/presentation/splash_page.dart';
import '../../features/auth/presentation/login_page.dart';
import '../../features/auth/presentation/signup_page.dart';
import '../../features/auth/presentation/forgot_password_page.dart';
import '../../features/auth/presentation/reset_password_page.dart';
import '../../features/home/presentation/home_page.dart';
import '../../features/room/presentation/create_room_page.dart';
import '../../features/room/presentation/join_room_page.dart';
import '../../features/room/presentation/room_code_page.dart';
import '../../features/room/presentation/video_match_page.dart';
import '../../features/room/presentation/watch_room_page.dart';
import '../../features/room/presentation/peer_info_page.dart';
import '../../features/room/presentation/disconnect_page.dart';

import '../../features/profile/presentation/profile_page.dart';
import '../../features/profile/presentation/edit_profile_page.dart';

import '../../features/chat/presentation/chat_page.dart';
import '../../features/reactions/presentation/reaction_page.dart';
import '../../features/settings/presentation/settings_page.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case "/splash": return _page(const SplashPage());
      case "/login": return _page(const LoginPage());
      case "/signup": return _page(const SignupPage());
      case "/forgot": return _page(const ForgotPasswordPage());
      case "/reset": return _page(const ResetPasswordPage());
      case "/home": return _page(const HomePage());
      case "/create-room": return _page(const CreateRoomPage());
      case "/join-room": return _page(const JoinRoomPage());
      case "/room-code": return _page(const RoomCodePage());
      case "/video-match": return _page(const VideoMatchPage());
      case "/watch-room": return _page(const WatchRoomPage());
      case "/peer-info": return _page(const PeerInfoPage());
      case "/disconnect": return _page(const DisconnectPage());

      case "/profile": return _page(const ProfilePage());
      case "/edit-profile": return _page(const EditProfilePage());

      case "/chat": return _page(const ChatPage());
      case "/reactions": return _page(const ReactionPage());
      case "/settings": return _page(const SettingsPage());

      default: return _page(const Scaffold(body: Center(child: Text("Page Not Found"))));
    }
  }

  static MaterialPageRoute _page(Widget child) =>
      MaterialPageRoute(builder: (_) => child);
}
