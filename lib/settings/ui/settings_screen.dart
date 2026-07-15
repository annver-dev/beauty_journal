import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:focus/features/shop/bloc/shop_bloc.dart';
import 'package:focus/features/shop/bloc/shop_state.dart';
import 'package:focus/settings/data/theme_repository.dart';
import 'package:focus/settings/services/backup_service.dart';
import 'package:focus/uikit/themes/colors/app_color_theme.dart';
import 'package:focus/uikit/themes/text/app_text_theme.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:focus/router/router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

@RoutePage()
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _version = '';
  final _backupService = BackupService();
  bool _isBackingUp = false;
  String? _lastBackupDate;
  double? _monthlyGoal;

  @override
  void initState() {
    super.initState();
    _loadVersion();
    _loadLastBackup();
    _loadMonthlyGoal();
  }

  Future<void> _loadVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    setState(() {
      _version = '${packageInfo.version} (${packageInfo.buildNumber})';
    });
  }

  Future<void> _loadMonthlyGoal() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _monthlyGoal = prefs.getDouble('monthly_income_goal');
    });
  }

  Future<void> _editMonthlyGoal() async {
    final controller = TextEditingController(
      text: _monthlyGoal != null ? _monthlyGoal!.toStringAsFixed(0) : '',
    );
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: theme.scaffold,
          title: Text('Моя цель за месяц', style: textTheme.title),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Сумма, ₽',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Отмена'),
            ),
            TextButton(
              onPressed: () async {
                final raw = controller.text
                    .replaceAll(' ', '')
                    .replaceAll(',', '.');
                final v = double.tryParse(raw);
                final prefs = await SharedPreferences.getInstance();
                if (v != null && v > 0) {
                  await prefs.setDouble('monthly_income_goal', v);
                  if (mounted) setState(() => _monthlyGoal = v);
                } else {
                  await prefs.remove('monthly_income_goal');
                  if (mounted) setState(() => _monthlyGoal = null);
                }
                if (mounted) Navigator.pop(context);
              },
              child: const Text('Сохранить'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _loadLastBackup() async {
    final prefs = await SharedPreferences.getInstance();
    final timestamp = prefs.getInt('last_backup_timestamp');
    if (timestamp != null) {
      final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
      setState(() {
        _lastBackupDate = DateFormat('dd.MM.yyyy HH:mm').format(date);
      });
    }
  }

  Future<void> _createBackup() async {
    setState(() => _isBackingUp = true);
    try {
      await _backupService.createBackup();
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now();
      await prefs.setInt('last_backup_timestamp', now.millisecondsSinceEpoch);

      if (!mounted) return;
      setState(() {
        _lastBackupDate = DateFormat('dd.MM.yyyy HH:mm').format(now);
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка создания резервной копии: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isBackingUp = false);
      }
    }
  }

  Future<void> _restoreBackup() async {
    setState(() => _isBackingUp = true);
    try {
      final success = await _backupService.restoreBackup();
      if (!mounted) return;
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Данные восстановлены. Пожалуйста, перезапустите приложение.',
            ),
            duration: Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Ошибка восстановления: $e')));
    } finally {
      if (mounted) {
        setState(() => _isBackingUp = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeRepository = context.watch<ThemeRepository>();
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffold,
      appBar: AppBar(
        backgroundColor: theme.background,
        elevation: 0,
        title: Center(child: Text('Настройки', style: textTheme.title)),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 0),
              SwitchListTile(
                title: Text('Тёмная тема', style: textTheme.textMedium),
                subtitle: Text(
                  themeRepository.currentThemeMode == ThemeMode.dark
                      ? 'Включена'
                      : 'Выключена',
                  style: textTheme.textSecondary,
                ),
                value: themeRepository.currentThemeMode == ThemeMode.dark,
                onChanged: (value) => themeRepository.toggleTheme(),
                secondary: Icon(
                  themeRepository.currentThemeMode == ThemeMode.dark
                      ? Icons.dark_mode
                      : Icons.light_mode,
                  color: theme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                title: Text('Моя цель за месяц', style: textTheme.textMedium),
                subtitle: Text(
                  _monthlyGoal != null
                      ? 'Цель: ${_monthlyGoal!.toStringAsFixed(0)} ₽'
                      : 'Цель не задана',
                  style: textTheme.smallSecondary,
                ),
                leading: Icon(Icons.flag, color: theme.textPrimary),
                trailing: Icon(Icons.chevron_right, color: theme.textSecondary),
                onTap: _editMonthlyGoal,
              ),
              const SizedBox(height: 8),
              const SizedBox(height: 0),
              ListTile(
                title: Text('Создать прайс-лист', style: textTheme.textMedium),
                leading: Icon(Icons.list_alt, color: theme.textPrimary),
                trailing: Icon(Icons.chevron_right, color: theme.textSecondary),
                onTap: () => context.pushRoute(CreatePriceListRoute()),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text('Резервное копирование', style: textTheme.subtitle),
                  const SizedBox(width: 8),
                  Tooltip(
                    message:
                        'При удалении приложения все данные будут потеряны. Регулярно создавайте резервные копии.',
                    triggerMode: TooltipTriggerMode.tap,
                    child: Icon(
                      Icons.info_outline,
                      size: 20,
                      color: theme.textSecondary,
                    ),
                  ),
                ],
              ),
              if (_isBackingUp)
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...[
                ListTile(
                  title: Text('Создать копию', style: textTheme.textMedium),
                  subtitle: Text(
                    _lastBackupDate != null
                        ? 'Посл. копия: $_lastBackupDate'
                        : 'Копия еще не создавалась',
                    style:
                        _lastBackupDate != null
                            ? textTheme.smallSecondary
                            : textTheme.small.copyWith(color: theme.error),
                  ),
                  leading: Icon(Icons.cloud_upload, color: theme.textPrimary),
                  onTap: _createBackup,
                ),
                ListTile(
                  title: Text('Восстановить', style: textTheme.textMedium),
                  subtitle: Text(
                    'Загрузить из файла',
                    style: textTheme.smallSecondary,
                  ),
                  leading: Icon(Icons.cloud_download, color: theme.textPrimary),
                  onTap: _restoreBackup,
                ),
              ],
              Divider(color: theme.divider),
              ListTile(
                title: Text('Оценить приложение', style: textTheme.textMedium),
                leading: Icon(Icons.star_outline, color: theme.textPrimary),
                onTap: () {
                  // TODO: Implement rate app
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Функция в разработке')),
                  );
                },
              ),
              const SizedBox(height: 32),
              Center(
                child: Text(
                  'Версия приложения $_version',
                  style: textTheme.smallSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
