import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../bloc/auth_cubit.dart';
import '../bloc/auth_state.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

enum _AuthMode { login, register, reset }

enum _RegisterStep { details, packages, welcome }

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController(text: 'merchant@atlas.sa');
  final _passwordController = TextEditingController(text: 'AtlasMerchant@2026');
  final _ownerController = TextEditingController(text: 'مالك المتجر');
  final _storeController = TextEditingController(text: 'متجر أطلس');

  var _mode = _AuthMode.login;
  var _registerStep = _RegisterStep.details;
  var _obscurePassword = true;
  var _selectedPackage = _MerchantPackage.growth;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _ownerController.dispose();
    _storeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen: (previous, current) {
        return previous.errorMessage != current.errorMessage &&
            current.errorMessage != null;
      },
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.errorMessage!),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppTheme.danger,
          ),
        );
      },
      builder: (context, state) {
        final registerWelcome = _mode == _AuthMode.register &&
            _registerStep == _RegisterStep.welcome;

        return Scaffold(
          backgroundColor: const Color(0xFFF7F8FB),
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: registerWelcome ? 430 : 390,
                  ),
                  child: Form(
                    key: _formKey,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: _buildContent(context, state),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, AuthState state) {
    if (_mode == _AuthMode.register) {
      return switch (_registerStep) {
        _RegisterStep.details => _RegisterDetailsStep(
            key: const ValueKey('register-details'),
            ownerController: _ownerController,
            storeController: _storeController,
            usernameController: _usernameController,
            passwordController: _passwordController,
            obscurePassword: _obscurePassword,
            isBusy: state.isBusy,
            onTogglePassword: () {
              setState(() => _obscurePassword = !_obscurePassword);
            },
            onNext: () => _submit(state),
            onLogin: () => _switchMode(_AuthMode.login),
            requiredValidator: _required,
            emailValidator: _emailValidator,
          ),
        _RegisterStep.packages => _PackagesStep(
            key: const ValueKey('register-packages'),
            selectedPackage: _selectedPackage,
            isBusy: state.isBusy,
            onChanged: (value) => setState(() => _selectedPackage = value),
            onBack: () {
              setState(() => _registerStep = _RegisterStep.details);
            },
            onActivate: () => _submit(state),
          ),
        _RegisterStep.welcome => _WelcomeStep(
            key: const ValueKey('register-welcome'),
            ownerName: _ownerController.text.trim(),
            storeName: _storeController.text.trim(),
            package: _selectedPackage,
            isBusy: state.isBusy,
            onEnterDashboard: () => _submit(state),
          ),
      };
    }

    return Column(
      key: ValueKey(_mode),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Logo(),
        const SizedBox(height: 26),
        _Header(mode: _mode),
        const SizedBox(height: 28),
        _LoginTextField(
          controller: _usernameController,
          label: 'البريد الإلكتروني',
          icon: Icons.alternate_email_rounded,
          keyboardType: TextInputType.emailAddress,
          textInputAction: _mode == _AuthMode.reset
              ? TextInputAction.done
              : TextInputAction.next,
          onFieldSubmitted: (_) {
            if (_mode == _AuthMode.reset) _submit(state);
          },
          validator: _emailValidator,
        ),
        if (_mode == _AuthMode.login) ...[
          const SizedBox(height: 14),
          _LoginTextField(
            controller: _passwordController,
            label: 'كلمة المرور',
            icon: Icons.lock_outline_rounded,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submit(state),
            suffixIcon: IconButton(
              onPressed: () {
                setState(() => _obscurePassword = !_obscurePassword);
              },
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
            validator: _passwordValidator,
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed:
                  state.isBusy ? null : () => _switchMode(_AuthMode.reset),
              child: const Text('نسيت كلمة المرور؟'),
            ),
          ),
        ],
        const SizedBox(height: 10),
        _SubmitButton(
          label: _mode == _AuthMode.login ? 'دخول' : 'إرسال رابط الاستعادة',
          isBusy: state.isBusy,
          onPressed: () => _submit(state),
        ),
        const SizedBox(height: 18),
        _ModeLinks(
          mode: _mode,
          isBusy: state.isBusy,
          onLogin: () => _switchMode(_AuthMode.login),
          onRegister: () => _switchMode(_AuthMode.register),
        ),
      ],
    );
  }

  String? _emailValidator(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'اكتب البريد الإلكتروني';
    if (!text.contains('@')) return 'اكتب بريد إلكتروني صحيح';
    return null;
  }

  String? _passwordValidator(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'اكتب كلمة المرور';
    if (_mode == _AuthMode.register && text.length < 8) {
      return 'كلمة المرور يجب أن تكون 8 أحرف على الأقل';
    }
    return null;
  }

  String? Function(String?) _required(String message) {
    return (value) {
      final text = value?.trim() ?? '';
      return text.isEmpty ? message : null;
    };
  }

  void _switchMode(_AuthMode mode) {
    _formKey.currentState?.reset();
    setState(() {
      _mode = mode;
      _registerStep = _RegisterStep.details;
    });
  }

  Future<void> _submit(AuthState state) async {
    if (state.isBusy) return;

    final cubit = context.read<AuthCubit>();
    final username = _usernameController.text.trim();

    switch (_mode) {
      case _AuthMode.login:
        if (!(_formKey.currentState?.validate() ?? false)) return;
        await cubit.login(
          username: username,
          password: _passwordController.text,
        );
      case _AuthMode.register:
        switch (_registerStep) {
          case _RegisterStep.details:
            if (!(_formKey.currentState?.validate() ?? false)) return;
            setState(() => _registerStep = _RegisterStep.packages);
          case _RegisterStep.packages:
            setState(() => _registerStep = _RegisterStep.welcome);
          case _RegisterStep.welcome:
            await cubit.registerMerchant(
              ownerName: _ownerController.text.trim(),
              storeName: _storeController.text.trim(),
              username: username,
              packageName: _selectedPackage.title,
            );
        }
      case _AuthMode.reset:
        if (!(_formKey.currentState?.validate() ?? false)) return;
        await cubit.requestPasswordReset(username: username);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('أرسلنا تعليمات استعادة كلمة المرور إلى بريدك.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        _switchMode(_AuthMode.login);
    }
  }
}

class _RegisterDetailsStep extends StatelessWidget {
  const _RegisterDetailsStep({
    required this.ownerController,
    required this.storeController,
    required this.usernameController,
    required this.passwordController,
    required this.obscurePassword,
    required this.isBusy,
    required this.onTogglePassword,
    required this.onNext,
    required this.onLogin,
    required this.requiredValidator,
    required this.emailValidator,
    super.key,
  });

  final TextEditingController ownerController;
  final TextEditingController storeController;
  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final bool isBusy;
  final VoidCallback onTogglePassword;
  final VoidCallback onNext;
  final VoidCallback onLogin;
  final String? Function(String?) Function(String) requiredValidator;
  final String? Function(String?) emailValidator;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Logo(),
        const SizedBox(height: 26),
        const _PlainTitle(
          title: 'بيانات التسجيل',
          subtitle: 'املأ بيانات الحساب أولاً، ثم انتقل لاختيار الباقة',
        ),
        const SizedBox(height: 28),
        _LoginTextField(
          controller: ownerController,
          label: 'اسم المسؤول',
          icon: Icons.person_outline_rounded,
          textInputAction: TextInputAction.next,
          validator: requiredValidator('اكتب اسم المسؤول'),
        ),
        const SizedBox(height: 14),
        _LoginTextField(
          controller: storeController,
          label: 'اسم المتجر',
          icon: Icons.store_mall_directory_outlined,
          textInputAction: TextInputAction.next,
          validator: requiredValidator('اكتب اسم المتجر'),
        ),
        const SizedBox(height: 14),
        _LoginTextField(
          controller: usernameController,
          label: 'البريد الإلكتروني',
          icon: Icons.alternate_email_rounded,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          validator: emailValidator,
        ),
        const SizedBox(height: 14),
        _LoginTextField(
          controller: passwordController,
          label: 'كلمة المرور',
          icon: Icons.lock_outline_rounded,
          obscureText: obscurePassword,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => onNext(),
          suffixIcon: IconButton(
            onPressed: onTogglePassword,
            icon: Icon(
              obscurePassword
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
          ),
          validator: (value) {
            final text = value ?? '';
            if (text.isEmpty) return 'اكتب كلمة المرور';
            if (text.length < 8) {
              return 'كلمة المرور يجب أن تكون 8 أحرف على الأقل';
            }
            return null;
          },
        ),
        const SizedBox(height: 22),
        _SubmitButton(
          label: 'التالي: اختيار الباقة',
          isBusy: isBusy,
          onPressed: onNext,
        ),
        const SizedBox(height: 18),
        TextButton(
          onPressed: isBusy ? null : onLogin,
          child: const Text('لديك حساب؟ تسجيل الدخول'),
        ),
      ],
    );
  }
}

class _PackagesStep extends StatelessWidget {
  const _PackagesStep({
    required this.selectedPackage,
    required this.isBusy,
    required this.onChanged,
    required this.onBack,
    required this.onActivate,
    super.key,
  });

  final _MerchantPackage selectedPackage;
  final bool isBusy;
  final ValueChanged<_MerchantPackage> onChanged;
  final VoidCallback onBack;
  final VoidCallback onActivate;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Logo(),
        const SizedBox(height: 26),
        const _PlainTitle(
          title: 'اختيار الباقة',
          subtitle: 'قارن المواصفات بشكل سريع، ويمكن تغيير الباقة لاحقاً',
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 360,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: _MerchantPackage.values.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final package = _MerchantPackage.values[index];
              return _PackageCard(
                package: package,
                selected: package == selectedPackage,
                onTap: () => onChanged(package),
              );
            },
          ),
        ),
        const SizedBox(height: 24),
        _SubmitButton(
          label: 'تفعيل باقة ${selectedPackage.title}',
          isBusy: isBusy,
          onPressed: onActivate,
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: isBusy ? null : onBack,
          child: const Text('رجوع لبيانات الحساب'),
        ),
      ],
    );
  }
}

class _WelcomeStep extends StatelessWidget {
  const _WelcomeStep({
    required this.ownerName,
    required this.storeName,
    required this.package,
    required this.isBusy,
    required this.onEnterDashboard,
    super.key,
  });

  final String ownerName;
  final String storeName;
  final _MerchantPackage package;
  final bool isBusy;
  final VoidCallback onEnterDashboard;

  @override
  Widget build(BuildContext context) {
    final displayName = ownerName.isEmpty ? 'أيها التاجر' : ownerName;
    final displayStore = storeName.isEmpty ? 'متجرك' : storeName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SuccessLogo(),
        const SizedBox(height: 28),
        Text(
          'مرحباً $displayName',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: const Color(0xFF111827),
                fontWeight: FontWeight.w900,
              ),
        ),
        const SizedBox(height: 10),
        Text(
          'تم تفعيل $displayStore على باقة ${package.title}. الداشبورد جاهز لإدارة الطلبات والمنتجات.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF667085),
                height: 1.55,
              ),
        ),
        const SizedBox(height: 28),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: const Column(
            children: [
              _WelcomePoint(
                icon: Icons.inventory_2_outlined,
                title: 'مركز المنتجات جاهز',
                subtitle: 'ابدأ بإضافة المنتجات ومتابعة المخزون.',
              ),
              SizedBox(height: 14),
              _WelcomePoint(
                icon: Icons.shopping_bag_outlined,
                title: 'الطلبات مرتبطة بالداش بورد',
                subtitle: 'تابع التجهيز والشحن من أول شاشة.',
              ),
              SizedBox(height: 14),
              _WelcomePoint(
                icon: Icons.workspace_premium_outlined,
                title: 'الباقة مفعلة',
                subtitle: 'يمكنك تغييرها لاحقاً من إعدادات المتجر.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _SubmitButton(
          label: 'الدخول إلى الداشبورد',
          isBusy: isBusy,
          onPressed: onEnterDashboard,
        ),
      ],
    );
  }
}

class _WelcomePoint extends StatelessWidget {
  const _WelcomePoint({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: const Color(0xFFE7F8F3),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: AppTheme.accent),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: const Color(0xFF111827),
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF667085),
                      height: 1.35,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.mode});

  final _AuthMode mode;

  @override
  Widget build(BuildContext context) {
    final (title, subtitle) = switch (mode) {
      _AuthMode.login => (
          'تسجيل الدخول',
          'ادخل بيانات حساب التاجر للمتابعة',
        ),
      _AuthMode.register => (
          'بيانات التسجيل',
          'املأ بيانات الحساب أولاً، ثم انتقل لاختيار الباقة',
        ),
      _AuthMode.reset => (
          'استعادة كلمة المرور',
          'اكتب بريد حسابك وسنرسل لك خطوات إعادة التعيين',
        ),
    };

    return _PlainTitle(title: title, subtitle: subtitle);
  }
}

class _PlainTitle extends StatelessWidget {
  const _PlainTitle({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: const Color(0xFF111827),
                fontWeight: FontWeight.w900,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF667085),
                height: 1.5,
              ),
        ),
      ],
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 78,
        height: 78,
        decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF111827).withValues(alpha: .14),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child:
            const Icon(Icons.storefront_rounded, color: Colors.white, size: 36),
      ),
    );
  }
}

class _SuccessLogo extends StatelessWidget {
  const _SuccessLogo();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 86,
        height: 86,
        decoration: BoxDecoration(
          color: AppTheme.accent,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: AppTheme.accent.withValues(alpha: .2),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: const Icon(Icons.check_rounded, color: Colors.white, size: 44),
      ),
    );
  }
}

class _LoginTextField extends StatelessWidget {
  const _LoginTextField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.suffixIcon,
    this.validator,
    this.onFieldSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      obscureText: obscureText,
      onFieldSubmitted: onFieldSubmitted,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF111827), width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppTheme.danger),
        ),
      ),
    );
  }
}

class _PackageCard extends StatelessWidget {
  const _PackageCard({
    required this.package,
    required this.selected,
    required this.onTap,
  });

  final _MerchantPackage package;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 286,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color:
                  selected ? const Color(0xFF111827) : const Color(0xFFE5E7EB),
              width: selected ? 1.6 : 1,
            ),
            boxShadow: [
              if (selected)
                BoxShadow(
                  color: const Color(0xFF111827).withValues(alpha: .08),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      package.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: const Color(0xFF111827),
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                  ),
                  Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: selected
                        ? const Color(0xFF111827)
                        : const Color(0xFF98A2B3),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                package.description,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF667085),
                      height: 1.4,
                    ),
              ),
              const SizedBox(height: 18),
              Text(
                package.price,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: const Color(0xFF111827),
                      fontWeight: FontWeight.w900,
                    ),
              ),
              const SizedBox(height: 18),
              for (final feature in package.features) ...[
                _FeatureLine(text: feature),
                const SizedBox(height: 10),
              ],
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: selected
                      ? const Color(0xFFE7F8F3)
                      : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  selected ? 'الباقة المختارة' : 'اضغط للاختيار',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: selected
                            ? AppTheme.accent
                            : const Color(0xFF667085),
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureLine extends StatelessWidget {
  const _FeatureLine({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.check_circle_rounded,
            size: 18, color: AppTheme.accent),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF344054),
                  height: 1.35,
                ),
          ),
        ),
      ],
    );
  }
}

class _SubmitButton extends StatelessWidget {
  const _SubmitButton({
    required this.label,
    required this.isBusy,
    required this.onPressed,
  });

  final String label;
  final bool isBusy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: isBusy ? null : onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        backgroundColor: const Color(0xFF111827),
        disabledBackgroundColor: const Color(0xFFD1D5DB),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: isBusy
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : Text(label),
    );
  }
}

class _ModeLinks extends StatelessWidget {
  const _ModeLinks({
    required this.mode,
    required this.isBusy,
    required this.onLogin,
    required this.onRegister,
  });

  final _AuthMode mode;
  final bool isBusy;
  final VoidCallback onLogin;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    if (mode == _AuthMode.reset) {
      return TextButton(
        onPressed: isBusy ? null : onLogin,
        child: const Text('العودة لتسجيل الدخول'),
      );
    }

    return TextButton(
      onPressed: isBusy ? null : onRegister,
      child: const Text('ليس لديك حساب؟ إنشاء حساب جديد'),
    );
  }
}

enum _MerchantPackage {
  starter(
    'Starter',
    'للمتاجر الصغيرة وبداية التشغيل',
    'مجاني',
    ['حتى 30 طلب شهرياً', '20 منتج في الكتالوج', 'تقارير أساسية'],
  ),
  growth(
    'Growth',
    'تشغيل يومي للطلبات والمنتجات',
    'SAR 49',
    ['طلبات غير محدودة', 'منتجات ومخزون متقدم', 'تقارير يومية وتنبيهات'],
  ),
  pro(
    'Pro',
    'للفرق التي تحتاج أتمتة ودعم أسرع',
    'SAR 149',
    ['مستخدمون متعددون', 'أتمتة المخزون والشحن', 'دعم أولوية وتصدير شامل'],
  );

  const _MerchantPackage(
    this.title,
    this.description,
    this.price,
    this.features,
  );

  final String title;
  final String description;
  final String price;
  final List<String> features;
}
