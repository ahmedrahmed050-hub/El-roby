import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../firebase_options.dart';
import '../providers/auth_provider.dart';
import '../services/firebase_service.dart';
import '../theme/app_theme.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isRegisterMode = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final firebase = context.read<FirebaseService>();

    return Scaffold(
      appBar: AppBar(title: const Text('الحساب والإعدادات')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          _buildFirebaseStatusCard(firebase),
          const SizedBox(height: 16),
          if (auth.isSignedIn)
            _buildProfileCard(context, auth)
          else
            _buildAuthForm(context, auth),
        ],
      ),
    );
  }

  Widget _buildFirebaseStatusCard(FirebaseService firebase) {
    final connected = firebase.isAvailable;
    final color = connected ? AppTheme.primaryLight : AppTheme.accentGold;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              connected
                  ? Icons.cloud_done_rounded
                  : Icons.cloud_off_rounded,
              color: color,
              size: 28,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    connected
                        ? 'متصل بمشروع Firebase'
                        : 'وضع المعاينة المحلية (Firebase غير مكتمل)',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'المشروع: ${DefaultFirebaseOptions.projectId}\n'
                    'الحاوية: ${DefaultFirebaseOptions.storageBucket}',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12.5,
                      height: 1.45,
                    ),
                  ),
                  if (!connected) ...[
                    const SizedBox(height: 8),
                    const Text(
                      'لتفعيل تسجيل الدخول والمزامنة السحابية، استبدل ملف android/app/google-services.json بالملف الحقيقي من Firebase Console ثم حدّث lib/firebase_options.dart.',
                      style: TextStyle(
                        color: AppTheme.accentGold,
                        fontSize: 12,
                        height: 1.45,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context, AuthProvider auth) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CircleAvatar(
              radius: 34,
              backgroundColor: AppTheme.primary.withValues(alpha: 0.2),
              child: const Icon(
                Icons.person_rounded,
                size: 36,
                color: AppTheme.primaryLight,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              auth.displayName,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (auth.user?.email != null) ...[
              const SizedBox(height: 4),
              Text(
                auth.user!.email!,
                style: const TextStyle(color: AppTheme.textSecondary),
              ),
            ],
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: auth.isBusy ? null : auth.signOut,
                icon: const Icon(Icons.logout_rounded),
                label: const Text('تسجيل الخروج'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAuthForm(BuildContext context, AuthProvider auth) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isRegisterMode ? 'إنشاء حساب جديد' : 'تسجيل الدخول',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'سجّل دخولك لمزامنة قوائم التشغيل والمفضلة عبر Firebase.',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 16),
              if (auth.errorMessage != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.danger.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    auth.errorMessage!,
                    style: const TextStyle(
                      color: AppTheme.danger,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              if (_isRegisterMode) ...[
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'الاسم',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                  validator: (v) {
                    if (_isRegisterMode && (v == null || v.trim().isEmpty)) {
                      return 'يرجى إدخال الاسم';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(
                  labelText: 'البريد الإلكتروني',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: (v) {
                  if (v == null || !v.contains('@')) {
                    return 'يرجى إدخال بريد إلكتروني صحيح';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(
                  labelText: 'كلمة المرور',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.length < 6) {
                    return 'يجب أن تكون كلمة المرور 6 أحرف على الأقل';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: auth.isBusy || !auth.isFirebaseAvailable
                    ? null
                    : () async {
                        if (!_formKey.currentState!.validate()) return;
                        if (_isRegisterMode) {
                          await auth.registerWithEmail(
                            email: _emailController.text,
                            password: _passwordController.text,
                            name: _nameController.text,
                          );
                        } else {
                          await auth.signInWithEmail(
                            _emailController.text,
                            _passwordController.text,
                          );
                        }
                      },
                child: auth.isBusy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.2),
                      )
                    : Text(_isRegisterMode ? 'إنشاء حساب' : 'دخول'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: auth.isBusy || !auth.isFirebaseAvailable
                    ? null
                    : auth.signInAnonymously,
                icon: const Icon(Icons.person_outline_rounded),
                label: const Text('الدخول كزائر'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  auth.clearError();
                  setState(() => _isRegisterMode = !_isRegisterMode);
                },
                child: Text(
                  _isRegisterMode
                      ? 'لديك حساب بالفعل؟ سجّل الدخول'
                      : 'ليس لديك حساب؟ أنشئ حساباً جديداً',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
