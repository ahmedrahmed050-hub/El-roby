import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/playlist.dart';
import '../models/song.dart';
import '../providers/library_provider.dart';
import '../theme/app_theme.dart';

Future<Playlist?> showCreatePlaylistDialog(BuildContext context) async {
  final nameController = TextEditingController();
  final descController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  final result = await showDialog<Playlist>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        backgroundColor: AppTheme.surfaceElevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('قائمة تشغيل جديدة'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'اسم القائمة',
                  hintText: 'مثال: أغاني الصباح',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'يرجى إدخال اسم قائمة التشغيل';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: descController,
                decoration: const InputDecoration(
                  labelText: 'وصف (اختياري)',
                  hintText: 'مثال: موسيقى هادئة للعمل',
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final library = context.read<LibraryProvider>();
              final playlist = await library.createPlaylist(
                name: nameController.text,
                description: descController.text,
              );
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop(playlist);
              }
            },
            child: const Text('إنشاء'),
          ),
        ],
      );
    },
  );

  nameController.dispose();
  descController.dispose();
  return result;
}

Future<void> showAddToPlaylistSheet(BuildContext context, Song song) async {
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppTheme.surfaceElevated,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (sheetContext) {
      return Consumer<LibraryProvider>(
        builder: (context, library, _) {
          final playlists = library.playlists;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppTheme.divider,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'إضافة «${song.title}» إلى قائمة',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.add_rounded,
                        color: AppTheme.primaryLight,
                      ),
                    ),
                    title: const Text(
                      'إنشاء قائمة تشغيل جديدة',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    onTap: () async {
                      final created = await showCreatePlaylistDialog(context);
                      if (created != null && context.mounted) {
                        await library.toggleSongInPlaylist(created.id, song.id);
                      }
                    },
                  ),
                  const Divider(height: 20),
                  if (playlists.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        'لا توجد قوائم تشغيل بعد.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                    )
                  else
                    Flexible(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: playlists.length,
                        itemBuilder: (context, index) {
                          final playlist = playlists[index];
                          final contains = playlist.songIds.contains(song.id);
                          return CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            value: contains,
                            activeColor: AppTheme.primary,
                            title: Text(playlist.name),
                            subtitle: Text(
                              '${playlist.songIds.length} مقطع',
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                            onChanged: (_) async {
                              await library.toggleSongInPlaylist(
                                playlist.id,
                                song.id,
                              );
                            },
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
