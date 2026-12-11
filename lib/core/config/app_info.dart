/// App name and version shown on the About page. Kept equal to
/// `version:` in pubspec.yaml (a test checks this); no package is needed
/// to read it at runtime.
abstract final class AppInfo {
  static const String version = '0.1.5';
  static const String build = '3000';

  /// Owner's contact, shown in Settings → Contact.
  static const String contactWhatsApp = '0612341376';
  static const String contactEmail = 'ahmedgureey2018@gmail.com';

  /// Opens a WhatsApp chat with [contactWhatsApp] (Somalia, +252; the
  /// leading 0 is dropped).
  static final Uri whatsAppUri = Uri.parse('https://wa.me/252612341376');

  /// Opens the phone's mail app (Gmail on most Android phones).
  static final Uri emailUri = Uri(scheme: 'mailto', path: contactEmail);
}
