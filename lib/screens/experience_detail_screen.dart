import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/utils/date_format.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/detail_field.dart';
import 'package:provider/provider.dart';

class ExperienceDetailScreen extends StatelessWidget {
  const ExperienceDetailScreen({required this.experience, super.key});

  final Experience experience;

  Future<void> _edit(BuildContext context) async {
    final loggedIn = await ensureLoggedIn(context);
    if (!loggedIn || !context.mounted) return;
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ExperienceFormPage(initial: experience, popOnSave: true),
      ),
    );
    if (saved == true && context.mounted) {
      Navigator.pop(context, true);
    }
  }

  Future<void> _delete(BuildContext context) async {
    final id = experience.id;
    if (id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus pengalaman?'),
        content: Text('"${experience.title}" akan dihapus permanen.'),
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
      await context.read<ApiClient>().deleteExperience(id, token: token);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Pengalaman dihapus.')));
      Navigator.pop(context, true);
    } catch (error) {
      if (!context.mounted) return;
      await handleApiError(context, error, action: 'menghapus pengalaman');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final endedAt = experience.endedAt;

    return Scaffold(
      appBar: AppBar(
        title: Text(experience.title),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () => _edit(context),
            icon: const Icon(Icons.edit),
            tooltip: 'Edit pengalaman',
          ),
          IconButton(
            onPressed: () => _delete(context),
            icon: const Icon(Icons.delete),
            tooltip: 'Hapus pengalaman',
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
                experience.title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              DetailField(label: 'ID', value: experience.id ?? '-'),
              DetailField(label: 'Organisasi', value: experience.organization),
              DetailField(label: 'Kategori', value: experience.categoryLabel),
              DetailField(label: 'Deskripsi', value: experience.description),
              DetailField(label: 'Proyek', value: experience.project),
              DetailField(
                label: 'Teknologi',
                value: experience.tags.join(', '),
              ),
              DetailField(label: 'Thumbnail', value: experience.thumbnail),
              DetailField(
                label: 'Tanggal Mulai',
                value: formatDate(experience.startedAt),
              ),
              DetailField(
                label: 'Tanggal Selesai',
                value: endedAt == null ? 'Present' : formatDate(endedAt),
              ),
              DetailField(label: 'Periode', value: experience.period),
              DetailField(
                label: 'Status',
                value: experience.isOngoing ? 'Masih berlangsung' : 'Selesai',
              ),
              DetailField(
                label: 'Jumlah Bintang',
                value: '${experience.starCount}',
              ),
              DetailField(
                label: 'Dibintangi Olehmu',
                value: experience.isStarred ? 'Ya' : 'Tidak',
              ),
              DetailField(
                label: 'Dibintangi Oleh',
                value: experience.starredByNames,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
