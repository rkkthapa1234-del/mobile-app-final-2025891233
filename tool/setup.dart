// Run once, after "flutter create .":   dart tool/setup.dart
// It adds the internet permission and sets the launcher name
// to the appName written in lib/main.dart.
import 'dart:io';

void edit(String path, String Function(String) change) {
  final file = File(path);
  if (!file.existsSync()) {
    print('SKIPPED (not found): $path');
    return;
  }
  file.writeAsStringSync(change(file.readAsStringSync()));
  print('OK: $path');
}

void main() {
  final main = File('lib/main.dart').readAsStringSync();
  final name = RegExp(r"appName = '([^']+)'").firstMatch(main)!.group(1)!;

  edit('android/app/src/main/AndroidManifest.xml', (text) {
    text = text.replaceFirstMapped(
        RegExp(r'android:label="[^"]*"'), (m) => 'android:label="$name"');
    if (!text.contains('android.permission.INTERNET')) {
      text = text.replaceFirst('<application',
          '<uses-permission android:name="android.permission.INTERNET"/>\n    <application');
    }
    return text;
  });

  edit('ios/Runner/Info.plist', (text) {
    return text.replaceFirstMapped(
        RegExp(r'(<key>CFBundleDisplayName</key>\s*<string>)[^<]*'),
        (m) => '${m[1]}$name');
  });
}
