import 'package:flutter/material.dart';
import '../../features/auth/presentation/splash_page.dart';
import '../../features/auth/presentation/login_page.dart';
import '../../features/auth/presentation/signup_page.dart';
import '../../features/auth/presentation/forgot_password_page.dart';
import '../../features/auth/presentation/reset_password_page.dart';
import '../../features/home/home_page.dart';
import '../../features/room/presentation/host/create_room_page.dart';
import '../../features/room/presentation/host/host_wait_page.dart';
import '../../features/room/presentation/peer/peer_enter_page.dart';
import '../../features/room/presentation/peer/peer_match_page.dart';
import '../../features/room/presentation/watch/watch_room_page.dart';
import '../../features/room/chat/chat_page.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    final args = settings.arguments;

    switch (settings.name) {
      case "/splash":
        return _page(const SplashPage());

      case "/login":
        return _page(const LoginPage());

      case "/signup":
        return _page(const SignupPage());

      case "/forgot":
        return _page(const ForgotPasswordPage());

      case "/reset":
        return _page(const ResetPasswordPage());

      case "/home":
        return _page(const HomePage());

      case "/create-room":
        return _page(const CreateRoomPage());

      case "/host-wait":
        if (args is! Map) return _errorPage();
        return MaterialPageRoute(
          builder: (_) => const HostWaitPage(),
          settings: RouteSettings(arguments: args),
        );

      case "/peer-enter":
        return _page(const PeerEnterPage());

      case "/peer-match":
        final map = args as Map;
        return _page(
          PeerVideoMatchPage(
            roomCode: map["roomCode"],
            name: map["name"],
            peerId: map["peerId"],
            // channel: map["channel"],
          ),
        );

      case "/host-watch":
        if (args is! Map) return _errorPage();

        return _page(
          WatchRoomPage(
            roomCode: args["roomCode"] ?? "",
            isHost: true,
            fileName: args["fileName"] ?? "",
            filePath: args["filePath"] ?? "",
            durationMs: args["durationMs"] ?? 0,
          ),
        );

      case "/peer-watch":
        if (args is! Map) return _errorPage();

        return _page(
          WatchRoomPage(
            roomCode: args["roomCode"] ?? "",
            isHost: false,
            fileName: args["fileName"] ?? "",
            filePath: args["filePath"] ?? "",
            durationMs: args["durationMs"] ?? 0,
          ),
        );

      case "/chat":
        if (args is! Map) return _errorPage();
        final map = args as Map;
        return _page(
          ChatPage(roomCode: map["roomCode"], sender: map["sender"]),
        );
      default:
        return _errorPage();
    }
  }

  static MaterialPageRoute _page(Widget child) =>
      MaterialPageRoute(builder: (_) => child);

  static MaterialPageRoute _errorPage() => MaterialPageRoute(
    builder: (_) {
      return const Scaffold(
        body: Center(
          child: Text(
            "Invalid arguments or Page Not Found",
            style: TextStyle(fontSize: 16),
          ),
        ),
      );
    },
  );
}
