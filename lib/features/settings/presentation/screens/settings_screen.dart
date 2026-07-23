import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grammar_qa_app/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:grammar_qa_app/features/settings/presentation/bloc/settings_event.dart';
import 'package:grammar_qa_app/features/settings/presentation/bloc/settings_state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => context.read<SettingsBloc>()..add(LoadSettings()),
        child: const _SettingsView(),
      );
}

class _SettingsView extends StatelessWidget {
  const _SettingsView();

  @override
  Widget build(BuildContext context) => BlocConsumer<SettingsBloc, SettingsState>(
        listener: (context, state) {
          if (state is SettingsSaved) {
            _showSnackBar(context, 'تم حفظ الإعدادات بنجاح', Colors.green);
          } else if (state is PasswordResetSent) {
            _showSnackBar(
              context,
              'تم إرسال رابط إعادة تعيين كلمة المرور! تحقق من بريدك.',
              const Color(0xFF2E7D32),
            );
          } else if (state is AccountDeleted) {
            unawaited(Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false));
          } else if (state is SettingsError) {
            _showSnackBar(context, state.message, Colors.red);
          }
        },
        builder: (context, state) {
          if (state is SettingsLoading && state is! SettingsLoaded) {
            return const Scaffold(
              backgroundColor: Color(0xFF1A1A2E),
              body: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation(Color(0xFFD4AF37)),
                ),
              ),
            );
          }

          if (state is SettingsLoaded) {
            return _buildSettingsBody(context, state);
          }

          return const Scaffold(
            backgroundColor: Color(0xFF1A1A2E),
            body: Center(
              child: Text(
                'جاري التحميل...',
                style: TextStyle(color: Colors.white, fontFamily: 'Cairo'),
              ),
            ),
          );
        },
      );

  Widget _buildActionTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap, {
    Color? color,
  }) =>
      Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(color: const Color(0xFF16213E), borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          leading: Icon(icon, color: color ?? const Color(0xFFD4AF37)),
          title: Text(
            title,
            style: TextStyle(color: color ?? Colors.white, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
          ),
          subtitle: Text(subtitle, style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12)),
          trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 16),
          onTap: onTap,
        ),
      );

  Widget _buildLanguageOption(
    BuildContext context,
    String label,
    String value,
    String nativeName,
    String selectedLanguage,
  ) {
    final isSelected = selectedLanguage == value;
    return InkWell(
      onTap: () => context.read<SettingsBloc>().add(ChangeLanguage(value)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
              color: isSelected ? const Color(0xFFD4AF37) : Colors.white54,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  Text(nativeName, style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageSelector(BuildContext context, String selectedLanguage) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: const Color(0xFF16213E), borderRadius: BorderRadius.circular(12)),
        child: Column(
          children: [
            _buildLanguageOption(context, 'العربية', 'ar', 'العربية', selectedLanguage),
            const Divider(color: Colors.white24),
            _buildLanguageOption(context, 'English', 'en', 'English', selectedLanguage),
          ],
        ),
      );

  Widget _buildProfileSection(SettingsLoaded state) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF1E3A5F), Color(0xFF0F3460)]),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFD4AF37).withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: const Color(0xFFD4AF37),
              child: Text(
                (state.user?.email[0] ?? 'U').toUpperCase(),
                style: const TextStyle(color: Colors.black, fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    state.user?.email ?? 'مستخدم',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'عضو نشط',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _buildSectionTitle(String title) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          title,
          style:
              const TextStyle(color: Color(0xFFD4AF37), fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
        ),
      );

  Widget _buildSettingsBody(BuildContext context, SettingsLoaded state) => Scaffold(
        backgroundColor: const Color(0xFF1A1A2E),
        appBar: AppBar(
          title: const Text(
            'الإعدادات',
            style: TextStyle(color: Colors.white, fontFamily: 'Cairo', fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          backgroundColor: const Color(0xFF1E3A5F),
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProfileSection(state),
              const SizedBox(height: 30),
              _buildSectionTitle('عام'),
              _buildSwitchTile(
                context,
                'الإشعارات',
                'تلقي تذكيرات الاختبار والتحديثات',
                Icons.notifications,
                state.notifications,
                (value) => context.read<SettingsBloc>().add(ToggleNotification(value)),
              ),
              _buildSwitchTile(
                context,
                'المؤثرات الصوتية',
                'تشغيل الأصوات أثناء الاختبار',
                Icons.volume_up,
                state.sound,
                (value) => context.read<SettingsBloc>().add(ToggleSound(value)),
              ),
              _buildSwitchTile(
                context,
                'الوضع الداكن',
                'استخدام السمة الداكنة',
                Icons.dark_mode,
                state.darkMode,
                (value) => context.read<SettingsBloc>().add(ToggleDarkMode(value)),
              ),
              const SizedBox(height: 20),
              _buildSectionTitle('اللغة'),
              _buildLanguageSelector(context, state.language),
              const SizedBox(height: 20),
              _buildSectionTitle('الحساب'),
              _buildActionTile(
                context,
                'تغيير كلمة المرور',
                'إرسال رابط إعادة التعيين إلى بريدك',
                Icons.lock,
                () => context.read<SettingsBloc>().add(ChangePasswordRequested()),
              ),
              _buildActionTile(
                context,
                'حذف الحساب',
                'حذف حسابك نهائياً',
                Icons.delete_forever,
                () => _showDeleteAccountDialog(context),
                color: Colors.red,
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => context.read<SettingsBloc>().add(
                        SaveSettings(
                          notifications: state.notifications,
                          sound: state.sound,
                          darkMode: state.darkMode,
                          language: state.language,
                        ),
                      ),
                  icon: const Icon(Icons.save),
                  label: const Text(
                    'حفظ الإعدادات',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD4AF37),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: Text(
                  'Arabic Grammar QA v1.0.0',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _buildSwitchTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    bool value,
    ValueChanged<bool> onChanged,
  ) =>
      Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(color: const Color(0xFF16213E), borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          leading: Icon(icon, color: const Color(0xFFD4AF37)),
          title: Text(
            title,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
          ),
          subtitle: Text(subtitle, style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12)),
          trailing: Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: const Color(0xFFD4AF37),
          ),
        ),
      );

  Future<void> _showDeleteAccountDialog(BuildContext context) async {
    final settingsBloc = context.read<SettingsBloc>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF16213E),
        title: const Text('حذف الحساب؟', style: TextStyle(color: Colors.white, fontFamily: 'Cairo')),
        content: const Text(
          'لا يمكن التراجع عن هذا الإجراء. سيتم فقدان جميع بياناتك.',
          style: TextStyle(color: Colors.white70, fontFamily: 'Cairo'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('حذف', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      settingsBloc.add(DeleteAccountRequested());
    }
  }

  void _showSnackBar(BuildContext context, String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontFamily: 'Cairo')),
        backgroundColor: backgroundColor,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
