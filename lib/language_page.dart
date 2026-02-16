import 'package:flutter/material.dart';
import 'package:flutter_firebase_practice/l10n/app_localizations.dart';
import 'package:flutter_firebase_practice/signin.dart';
import 'main.dart'; 
class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.welcome)),
      body: ListView(
        children: [
          ListTile(
            title: const Text("English"),
            onTap: () { setAppLanguage(context, const Locale('en'));
            Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (_) => const Signin()),
  );
            }
          ),
          ListTile(
            title: const Text("French"),
            onTap: () { setAppLanguage(context, const Locale('fr'));
              Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (_) => const Signin()),
  );
            }
          ),
          ListTile(
            title: const Text("اردو"),
            onTap: () { setAppLanguage(context, const Locale('ur'));
              Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (_) => const Signin()),
  );
            }
          ),
          ListTile(
            title: const Text("العربية"),
            onTap: () { setAppLanguage(context, const Locale('ar'));
             Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (_) => const Signin()),
  );
            }
          ),
        ],
      ),
    );
  }
}
