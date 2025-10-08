import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../l10n/app_localizations.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/settings/settings_bloc.dart';
import '../../blocs/settings/settings_event.dart';
import '../../blocs/settings/settings_state.dart';
import 'package:flutter/material.dart';
import '../../models/settings_model.dart';
import '../../services/logging_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<SettingsBloc>().add(const SettingsLoadRequested());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: BlocConsumer<SettingsBloc, SettingsState>(
        listener: (context, state) {
          if (state is SettingsError) {
            AppLogging.logError(
              'SettingsScreen',
              name: 'SettingsError',
              error: state.message,
            );

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          } else if (state is SettingsSynced) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('تم حفظ الإعدادات في السحابة')),
            );
          } else if (state is SettingsExported) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('تم تصدير الإعدادات')));
          }
        },
        builder: (context, state) {
          if (state is SettingsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final settings = state is SettingsLoaded
              ? state.settings
              : SettingsModel();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Appearance Section
                _buildSectionHeader('المظهر واللغة'),
                _buildThemeSelector(settings),
                _buildLanguageSelector(settings),
                const SizedBox(height: 24),

                // Region Section
                _buildSectionHeader('المنطقة الجغرافية'),
                _buildRegionSelector(settings),
                const SizedBox(height: 24),

                // Notifications Section
                _buildSectionHeader('الإشعارات'),
                _buildNotificationToggle(settings),
                const SizedBox(height: 24),

                // Privacy Section
                _buildSectionHeader('الخصوصية'),
                _buildAnalyticsToggle(settings),
                const SizedBox(height: 24),

                // Data Management Section
                _buildSectionHeader('إدارة البيانات'),
                _buildDataManagementButtons(),
                const SizedBox(height: 24),

                // Sync Section
                _buildSyncSection(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildThemeSelector(SettingsModel settings) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.palette),
        title: const Text('المظهر'),
        subtitle: Text(_getThemeDisplayName(settings.themeMode)),
        trailing: DropdownButton<ThemeMode>(
          value: settings.themeMode,
          items: const [
            DropdownMenuItem(value: ThemeMode.system, child: Text('تلقائي')),
            DropdownMenuItem(value: ThemeMode.light, child: Text('فاتح')),
            DropdownMenuItem(value: ThemeMode.dark, child: Text('داكن')),
          ],
          onChanged: (value) {
            if (value != null) {
              context.read<SettingsBloc>().add(SettingsThemeModeChanged(value));
            }
          },
        ),
      ),
    );
  }

  Widget _buildLanguageSelector(SettingsModel settings) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.language),
        title: const Text('اللغة'),
        subtitle: Text(_getLanguageDisplayName(settings.locale.languageCode)),
        trailing: DropdownButton<Locale>(
          value: settings.locale,
          items: const [
            DropdownMenuItem(value: Locale('ar'), child: Text('العربية')),
            DropdownMenuItem(value: Locale('en'), child: Text('English')),
          ],
          onChanged: (value) {
            if (value != null) {
              context.read<SettingsBloc>().add(SettingsLocaleChanged(value));
            }
          },
        ),
      ),
    );
  }

  Widget _buildRegionSelector(SettingsModel settings) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.location_on),
        title: const Text('المنطقة الافتراضية'),
        subtitle: Text(_getRegionDisplayName(settings.defaultRegion)),
        trailing: DropdownButton<String>(
          value: settings.defaultRegion,
          items: const [
            DropdownMenuItem(value: 'USA', child: Text('الولايات المتحدة')),
            DropdownMenuItem(value: 'EU', child: Text('أوروبا')),
            DropdownMenuItem(value: 'ASIA', child: Text('آسيا')),
            DropdownMenuItem(value: 'MIDDLE_EAST', child: Text('الشرق الأوسط')),
          ],
          onChanged: (value) {
            if (value != null) {
              context.read<SettingsBloc>().add(
                SettingsDefaultRegionChanged(value),
              );
            }
          },
        ),
      ),
    );
  }

  Widget _buildNotificationToggle(SettingsModel settings) {
    return Card(
      child: SwitchListTile(
        secondary: const Icon(Icons.notifications),
        title: const Text('تفعيل الإشعارات'),
        subtitle: const Text('تلقي إشعارات حول التحديثات والعروض'),
        value: settings.notificationsEnabled,
        onChanged: (value) {
          context.read<SettingsBloc>().add(SettingsNotificationsToggled(value));
        },
      ),
    );
  }

  Widget _buildAnalyticsToggle(SettingsModel settings) {
    return Card(
      child: SwitchListTile(
        secondary: const Icon(Icons.analytics),
        title: const Text('مشاركة التحليلات'),
        subtitle: const Text(
          'مساعدتنا في تحسين التطبيق من خلال مشاركة بيانات الاستخدام',
        ),
        value: settings.analyticsEnabled,
        onChanged: (value) {
          context.read<SettingsBloc>().add(SettingsAnalyticsToggled(value));
        },
      ),
    );
  }

  Widget _buildDataManagementButtons() {
    return Column(
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.file_download),
            title: const Text('تصدير الإعدادات'),
            subtitle: const Text('حفظ نسخة من إعداداتك'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              context.read<SettingsBloc>().add(const SettingsExportRequested());
            },
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.file_upload),
            title: const Text('استيراد الإعدادات'),
            subtitle: const Text('استعادة الإعدادات من ملف'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // TODO: Implement import functionality
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('ميزة الاستيراد قيد التطوير')),
              );
            },
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.clear_all),
            title: const Text('مسح جميع الإعدادات'),
            subtitle: const Text('إعادة تعيين جميع الإعدادات للقيم الافتراضية'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showClearConfirmationDialog(),
          ),
        ),
      ],
    );
  }

  Widget _buildSyncSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'المزامنة مع السحابة',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            const Text(
              'حفظ إعداداتك في السحابة للوصول إليها من أجهزة أخرى',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.cloud_upload),
                label: const Text('حفظ في السحابة'),
                onPressed: () => _syncToCloud(),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.cloud_download),
                label: const Text('تحميل من السحابة'),
                onPressed: () => _loadFromCloud(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showClearConfirmationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد المسح'),
        content: const Text(
          'هل أنت متأكد من مسح جميع الإعدادات؟ هذا الإجراء لا يمكن التراجع عنه.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.read<SettingsBloc>().add(const SettingsClearRequested());
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('مسح'),
          ),
        ],
      ),
    );
  }

  void _syncToCloud() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated && authState.user != null) {
      context.read<SettingsBloc>().add(
        SettingsSyncRequested(authState.user!.uid),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يجب تسجيل الدخول لحفظ الإعدادات في السحابة'),
        ),
      );
    }
  }

  void _loadFromCloud() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated && authState.user != null) {
      context.read<SettingsBloc>().add(
        SettingsLoadFromFirestoreRequested(authState.user!.uid),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يجب تسجيل الدخول لتحميل الإعدادات من السحابة'),
        ),
      );
    }
  }

  String _getThemeDisplayName(ThemeMode themeMode) {
    switch (themeMode) {
      case ThemeMode.system:
        return 'تلقائي (حسب النظام)';
      case ThemeMode.light:
        return 'المظهر الفاتح';
      case ThemeMode.dark:
        return 'المظهر الداكن';
    }
  }

  String _getLanguageDisplayName(String localeCode) {
    switch (localeCode) {
      case 'ar':
        return 'العربية';
      case 'en':
        return 'English';
      default:
        return 'العربية';
    }
  }

  String _getRegionDisplayName(String region) {
    switch (region) {
      case 'USA':
        return 'الولايات المتحدة';
      case 'EU':
        return 'أوروبا';
      case 'ASIA':
        return 'آسيا';
      case 'MIDDLE_EAST':
        return 'الشرق الأوسط';
      default:
        return 'الولايات المتحدة';
    }
  }
}
