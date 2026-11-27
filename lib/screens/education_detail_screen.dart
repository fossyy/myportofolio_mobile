import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/screens/education_form.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/detail_field.dart';
import 'package:provider/provider.dart';

class EducationDetailScreen extends StatelessWidget {
  const EducationDetailScreen({required this.education, super.key});

  final Education education;

  Future<void> _edit(BuildContext context) async {
    final loggedIn = await ensureLoggedIn(context);
    if (!loggedIn || !context.mounted) return;
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            EducationFormPage(initial: education, popOnSave: true),
      ),
    );
    if (saved == true && context.mounted) {
      Navigator.pop(context, true);
    }
  }

  Future<void> _delete(BuildContext context) async {
    final id = education.id;
    if (id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus edukasi?'),
        content: Text('"${education.qualification}" akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final loggedIn = await ensureLoggedIn(context);
    if (!loggedIn || !context.mounted) return;
    final token = context.read<AuthState>().token;
    if (token == null) return;

    try {
      await context.read<ApiClient>().deleteEducation(id, token: token);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Edukasi dihapus.')));
      Navigator.pop(context, true);
    } catch (error) {
      if (!context.mounted) return;
      await handleApiError(context, error, action: 'menghapus edukasi');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(education.qualification),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () => _edit(context),
            icon: const Icon(Icons.edit),
            tooltip: 'Edit edukasi',
          ),
          IconButton(
            onPressed: () => _delete(context),
            icon: const Icon(Icons.delete),
            tooltip: 'Hapus edukasi',
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                education.qualification,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              DetailField(label: 'ID', value: '${education.id ?? '-'}'),
              DetailField(label: 'Kualifikasi', value: education.qualification),
              DetailField(label: 'Institusi', value: education.institution),
              DetailField(
                label: 'Tahun Mulai',
                value: '${education.startYear}',
              ),
              DetailField(
                label: 'Tahun Selesai',
                value: education.endYear?.toString() ?? 'Present',
              ),
              DetailField(label: 'Periode', value: education.period),
              DetailField(
                label: 'Status',
                value: education.isOngoing ? 'Masih berlangsung' : 'Selesai',
              ),
              DetailField(
                label: 'Jumlah Bintang',
                value: '${education.starCount}',
              ),
              DetailField(
                label: 'Dibintangi Olehmu',
                value: education.isStarred ? 'Ya' : 'Tidak',
              ),
              DetailField(
                label: 'Dibintangi Oleh',
                value: education.starredByNames,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
