import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:ionicons/ionicons.dart';
import 'package:lists/variables.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({Key? key}) : super(key: key);

  void launchUrl(String _url) async {
    if (!await launch(_url)) throw 'Could not launch $_url';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(borderRadius),
              ),
              child: Container(
                width: MediaQuery.of(context).size.width - 80,
                height: 48,
                child: Center(
                  child: Text(
                    "More",
                    style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).colorScheme.onPrimary,
                        letterSpacing: 1),
                    overflow: TextOverflow.fade,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(28),
              child: Center(
                child: Text("Hello\n"
                    "I'm Arthur, the developper behind this app. "
                    "Hope you will like it !",
                style: TextStyle(fontSize: 16), textAlign: TextAlign.center,
                ),
              ),
            ),
            GestureDetector(
              onTap: () {
                launchUrl("https://codeberg.org/arthurooo38/lists");
              },
              child: Container(
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(borderRadius),
                    border: Border.all(color: Theme.of(context).colorScheme.onBackground.withOpacity(.1))
                ),
                margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Icon(Ionicons.code_slash_outline),
                    Text("   SOURCE CODE", style: TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13, letterSpacing: .8
                    ))
                  ],
                ),
              ),
            ),
            GestureDetector(
              onTap: () {
                launchUrl("https://www.buymeacoffee.com/");
              },
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(borderRadius),
                  border: Border.all(color: Theme.of(context).colorScheme.onBackground.withOpacity(.1))
                ),
                margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Icon(Ionicons.cafe_outline),
                    Text("   SUPPORT ME", style: TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 13, letterSpacing: .8
                    ),)
                  ],
                ),
              ),
            )


          ],
        ),
      ),
    );
  }
}
