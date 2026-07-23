import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grammar_qa_app/core/theme/bloc/theme_bloc.dart';
import 'package:grammar_qa_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:grammar_qa_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:grammar_qa_app/features/auth/presentation/bloc/auth_state.dart';

/// ═══════════════════════════════════════════════════════════════
/// 🏠 HomeScreen
/// ═══════════════════════════════════════════════════════════════
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HistoryPlaceholder extends StatelessWidget {
  const _HistoryPlaceholder();

  @override
  Widget build(BuildContext context) => const Center(
        child: Text(
          'سجل الأسئلة قريباً',
          style: TextStyle(fontSize: 20, color: Colors.white, fontFamily: 'Cairo'),
        ),
      );
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.userName, required this.isAdmin});

  final String userName;
  final bool isAdmin;

  @override
  Widget build(BuildContext context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context, userName),
              const SizedBox(height: 24),
              _buildOptionCard(
                context,
                title: 'اختبر نفسك',
                subtitle: 'اختبر معلوماتك في النحو والصرف',
                icon: Icons.quiz,
                color: const Color(0xFF2E7D32),
                onTap: () => _navigateTo(context, '/quiz', arguments: {'level': 'مبتدئ', 'grade': 1}),
              ),
              const SizedBox(height: 12),
              _buildOptionCard(
                context,
                title: 'الدروس',
                subtitle: 'تعلم قواعد النحو خطوة بخطوة',
                icon: Icons.menu_book,
                color: const Color(0xFF1565C0),
                onTap: () => _navigateTo(context, '/lessons'),
              ),
              const SizedBox(height: 12),
              _buildOptionCard(
                context,
                title: 'أستاذ النحو الذكي',
                subtitle: 'اسأل وأحصل على إجابة فورية بالذكاء الاصطناعي',
                icon: Icons.psychology,
                color: const Color(0xFF7B1FA2),
                onTap: () => _navigateTo(context, '/ai-tutor'),
              ),
              const SizedBox(height: 12),
              _buildOptionCard(
                context,
                title: 'البث المباشر',
                subtitle: 'حصص مباشرة مع أستاذ النحو',
                icon: Icons.live_tv,
                color: const Color(0xFFC62828),
                onTap: () => _navigateTo(context, '/live-sessions'),
              ),
              const SizedBox(height: 12),
              _buildOptionCard(
                context,
                title: 'إضافة أسئلة',
                subtitle: 'ساهم في إثراء بنك الأسئلة',
                icon: Icons.add_circle,
                color: const Color(0xFFD84315),
                onTap: () => _showAddQuestionBottomSheet(context),
              ),
              const SizedBox(height: 12),
              _buildOptionCard(
                context,
                title: 'لوحة المتصدرين',
                subtitle: 'شوف ترتيبك بين الطلاب',
                icon: Icons.emoji_events,
                color: const Color(0xFFF9A825),
                onTap: () => _navigateTo(context, '/leaderboard'),
              ),
              const SizedBox(height: 24),
              if (isAdmin)
                _buildOptionCard(
                  context,
                  title: 'لوحة التحكم',
                  subtitle: 'إدارة الأسئلة والمستخدمين',
                  icon: Icons.admin_panel_settings,
                  color: const Color(0xFF5E35B1),
                  onTap: () => _navigateTo(context, '/admin'),
                ),
            ],
          ),
        ),
      );

  Widget _buildHeader(BuildContext context, String userName) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'أهلاً بيك،',
                style: TextStyle(fontSize: 16, color: Colors.white.withValues(alpha: 0.7), fontFamily: 'Cairo'),
              ),
              Text(
                userName,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'Cairo',
                ),
              ),
            ],
          ),
          IconButton(
            icon: BlocBuilder<ThemeBloc, ThemeState>(
              builder: (context, state) => Icon(
                state.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                color: const Color(0xFFD4AF37),
              ),
            ),
            onPressed: () => context.read<ThemeBloc>().add(const ToggleTheme()),
          ),
        ],
      );

  Widget _buildOptionCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) =>
      Card(
        elevation: 4,
        color: color.withValues(alpha: 0.15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: color.withValues(alpha: 0.3)),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration:
                      BoxDecoration(color: color.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
                  child: Icon(icon, color: color, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontFamily: 'Cairo',
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.7), fontFamily: 'Cairo'),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 16),
              ],
            ),
          ),
        ),
      );

  Widget _buildQuestionTypeButton({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: Row(
            children: [
              Icon(icon, color: const Color(0xFFD4AF37)),
              const SizedBox(width: 16),
              Text(title, style: const TextStyle(fontSize: 16, color: Colors.white, fontFamily: 'Cairo')),
            ],
          ),
        ),
      );

  void _navigateTo(BuildContext context, String route, {Map<String, dynamic>? arguments}) {
    if (arguments != null) {
      Navigator.pushNamed(context, route, arguments: arguments);
    } else {
      Navigator.pushNamed(context, route);
    }
  }

  void _showAddQuestionBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF16213E),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration:
                      BoxDecoration(color: Colors.white.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'إضافة سؤال جديد',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white, fontFamily: 'Cairo'),
              ),
              const SizedBox(height: 16),
              _buildQuestionTypeButton(
                context: sheetContext,
                icon: Icons.edit,
                title: 'سؤال مقالي',
                onTap: () {
                  Navigator.pop(sheetContext);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('إضافة سؤال مقالي قريباً')));
                },
              ),
              const SizedBox(height: 12),
              _buildQuestionTypeButton(
                context: sheetContext,
                icon: Icons.check_circle,
                title: 'سؤال اختيار من متعدد',
                onTap: () {
                  Navigator.pop(sheetContext);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('إضافة سؤال MCQ قريباً')));
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthBloc, AuthState>(
        builder: (context, authState) {
          final user = authState is AuthAuthenticated ? authState.user : null;
          final isAdmin = authState is AuthAuthenticated && authState.isAdmin;

          final screens = [
            _HomeContent(userName: user?.name ?? user?.email ?? 'مستخدم', isAdmin: isAdmin),
            const _HistoryPlaceholder(),
            _ProfileScreen(email: user?.email ?? 'مستخدم', displayName: user?.name),
          ];

          return Scaffold(
            body: screens[_currentIndex],
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) => setState(() => _currentIndex = index),
              selectedItemColor: const Color(0xFFD4AF37),
              unselectedItemColor: Colors.white70,
              backgroundColor: const Color(0xFF1A1A2E),
              type: BottomNavigationBarType.fixed,
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.home), label: 'الرئيسية'),
                BottomNavigationBarItem(icon: Icon(Icons.history), label: 'السجل'),
                BottomNavigationBarItem(icon: Icon(Icons.person), label: 'الملف الشخصي'),
              ],
            ),
          );
        },
      );
}

class _ProfileScreen extends StatelessWidget {
  const _ProfileScreen({required this.email, this.displayName});

  final String email;
  final String? displayName;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.person, size: 80, color: Color(0xFFD4AF37)),
            const SizedBox(height: 16),
            Text(displayName ?? email, style: const TextStyle(fontSize: 18, color: Colors.white, fontFamily: 'Cairo')),
            if (displayName != null) ...[
              const SizedBox(height: 4),
              Text(
                email,
                style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.6), fontFamily: 'Cairo'),
              ),
            ],
            const SizedBox(height: 24),
            // ignore: prefer_const_constructors
            ElevatedButton.icon(
              onPressed: () => context.read<AuthBloc>().add(const SignOutRequested()),
              icon: const Icon(Icons.logout),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
              label: const Text('تسجيل الخروج'),
            ),
          ],
        ),
      );
}
