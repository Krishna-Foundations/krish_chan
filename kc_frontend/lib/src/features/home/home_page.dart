import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  Future<void> openOTT({
    required BuildContext context,
    required String appLink,
    required String webLink,
    String? trailer,
  }) async {
    final appUri = Uri.parse(appLink);
    final webUri = Uri.parse(webLink);

    // Try launching app
    if (await canLaunchUrl(appUri)) {
      await launchUrl(appUri, mode: LaunchMode.externalApplication);
    } else {
      // Fallback → web
      await launchUrl(webUri, mode: LaunchMode.externalApplication);
    }

    // Trailer popup (optional)
    if (trailer != null) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Play Trailer?"),
          content: const Text("Do you want to watch the trailer on YouTube?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                launchUrl(
                  Uri.parse(trailer),
                  mode: LaunchMode.externalApplication,
                );
              },
              child: const Text("Play"),
            ),
          ],
        ),
      );
    }
  }

  Widget _ottCard({
    required String title,
    required String lottiePath,
    required VoidCallback onTap,
  }) {
    return StatefulBuilder(
      builder: (context, setState) {
        bool hover = false;

        return GestureDetector(
          onTap: onTap,
          child: MouseRegion(
            onEnter: (_) => setState(() => hover = true),
            onExit: (_) => setState(() => hover = false),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.only(right: 15),
              width: 130,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                color: Colors.white,
                boxShadow: hover
                    ? [
                        BoxShadow(
                          color: Colors.blue.withOpacity(0.4),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ]
                    : [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                        ),
                      ],
              ),
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: AnimatedScale(
                        scale: hover ? 1.15 : 1.0,
                        duration: const Duration(milliseconds: 300),
                        child: Lottie.asset(lottiePath, height: 60),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 250),
                      style: TextStyle(
                        fontSize: hover ? 17 : 15,
                        fontWeight: FontWeight.bold,
                        color: hover ? Colors.blue : Colors.black,
                      ),
                      child: Text(title),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
  Widget _ottShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        width: 130,
        height: 110,
        margin: const EdgeInsets.only(right: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    );
  }

  Widget _bigButton({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 90,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              blurRadius: 10,
              spreadRadius: 2,
              color: Colors.black.withOpacity(0.05),
            ),
          ],
        ),
        child: Row(
          children: [
            const SizedBox(width: 20),
            CircleAvatar(
              radius: 28,
              backgroundColor: color.withOpacity(0.15),
              child: Icon(icon, size: 30, color: color),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Icon(Icons.arrow_forward_ios, size: 18),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================
  // RECENT ROOM CARD
  // ===========================
  Widget _recentCard(String title, String subtitle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(blurRadius: 8, color: Colors.black.withOpacity(0.05)),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.videocam_outlined, size: 30),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFFF7F9FC),
        title: const Text(
          "Welcome ",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
        actions: [
          CircleAvatar(
            backgroundColor: Colors.grey.shade300,
            child: const Icon(Icons.person, color: Colors.black),
          ),
          const SizedBox(width: 16),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Watch movies together with your friends!",
              style: TextStyle(fontSize: 15, color: Colors.grey),
            ),

            const SizedBox(height: 30),

            _bigButton(
              title: "Create Room",
              subtitle: "Start a new watch party",
              icon: Icons.add_circle_outline,
              color: Colors.blue,
              onTap: () => Navigator.pushNamed(context, "/create-room"),
            ),

            const SizedBox(height: 20),

            _bigButton(
              title: "Join Room",
              subtitle: "Enter a room code to join",
              icon: Icons.meeting_room_outlined,
              color: Colors.green,
              onTap: () => Navigator.pushNamed(context, "/peer-enter"),
            ),

            const SizedBox(height: 30),

            const Text(
              "OTT Platforms",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),

            const SizedBox(height: 15),
            
            SizedBox(
              height: 120,
              child: FutureBuilder(
                future: Future.delayed(const Duration(milliseconds: 800)),
                builder: (context, snapshot) {
                  // ---- FIXED OVERFLOW ----
                  if (!snapshot.hasData) {
                    return ListView(
                      scrollDirection: Axis.horizontal,
                      children: [_ottShimmer(), _ottShimmer(), _ottShimmer()],
                    );
                  }

                  return ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _ottCard(
                        title: "Prime Video",
                        lottiePath: "assets/lottie/prime.json",
                        onTap: () => openOTT(
                          context: context,
                          appLink: "primevideo://home",
                          webLink: "https://www.primevideo.com/",
                          trailer: "https://youtu.be/tGwsct1C1mA",
                        ),
                      ),

                      _ottCard(
                        title: "Netflix",
                        lottiePath: "assets/lottie/netflix.json",
                        onTap: () => openOTT(
                          context: context,
                          appLink: "nflx://www.netflix.com/browse",
                          webLink: "https://www.netflix.com/",
                          trailer: "https://youtu.be/TcMBFSGVi1c",
                        ),
                      ),

                      _ottCard(
                        title: "Hotstar",
                        lottiePath: "assets/lottie/hotstar.json",
                        onTap: () => openOTT(
                          context: context,
                          appLink: "hotstar://home",
                          webLink: "https://www.hotstar.com/",
                          trailer: "https://youtu.be/9h4F0sR4x1Y",
                        ),
                      ),

                      _ottCard(
                        title: "YouTube",
                        lottiePath: "assets/lottie/youtube.json",
                        onTap: () => openOTT(
                          context: context,
                          appLink: "youtube://www.youtube.com",
                          webLink: "https://www.youtube.com/",
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              "Recent Rooms",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: ListView(
                children: [
                  _recentCard("Room #7281", "Yesterday • 2 peers"),
                  _recentCard("Movie Night", "2 days ago • 3 peers"),
                  _recentCard("Avengers Watch", "Last Week • 5 peers"),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
