import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

Future<bool> ensureLoggedIn(BuildContext context) async {
  if (context.read<AuthState>().isLoggedIn) {
    return true;
  }
  final loggedIn = await Navigator.push<bool>(
    context,
    MaterialPageRoute(builder: (context) => const LoginScreen()),
  );
  return loggedIn ?? false;
}

Future<void> handleApiError(
  BuildContext context,
  Object error, {
  required String action,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  void show(String message) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  if (error is! ApiException) {
    show('Gagal $action: $error');
    return;
  }
  switch (error.statusCode) {
    case 401:
      await context.read<AuthState>().logout();
      show('Sesi berakhir. Silakan login kembali.');
      if (!context.mounted) return;
      await ensureLoggedIn(context);
    case 403:
      show('Akunmu tidak memiliki izin untuk $action.');
    default:
      show('Gagal $action (${error.statusCode}).');
  }
}
