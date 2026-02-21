import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:animate_do/animate_do.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../shared/providers/providers.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  int _currentStep = 0;
  final _formKey = GlobalKey<FormState>();

  // Form controllers
  final _emailController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _zipController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _cardExpiryController = TextEditingController();
  final _cardCvcController = TextEditingController();

  bool _subscribeNewsletter = false;
  String _shippingMethod = 'standard';

  @override
  void dispose() {
    _emailController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _zipController.dispose();
    _phoneController.dispose();
    _cardNumberController.dispose();
    _cardExpiryController.dispose();
    _cardCvcController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final subtotal = ref.watch(cartSubtotalProvider);
    final shippingCost = _shippingMethod == 'express'
        ? 12.0
        : (subtotal >= 200 ? 0.0 : 12.0);
    final total = subtotal + shippingCost;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (_currentStep > 0) {
              setState(() => _currentStep--);
            } else {
              context.pop();
            }
          },
        ),
        title: Text(
          'CHECKOUT',
          style: AppTypography.titleLarge.copyWith(letterSpacing: 2),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // ─── Step Indicator ───
          FadeIn(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
              child: Row(
                children: [
                  _StepDot(index: 0, currentStep: _currentStep, label: 'Info'),
                  _StepLine(active: _currentStep >= 1),
                  _StepDot(
                    index: 1,
                    currentStep: _currentStep,
                    label: 'Shipping',
                  ),
                  _StepLine(active: _currentStep >= 2),
                  _StepDot(
                    index: 2,
                    currentStep: _currentStep,
                    label: 'Payment',
                  ),
                ],
              ),
            ),
          ),

          const Divider(height: 1),

          // ─── Form Content ───
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _currentStep == 0
                      ? _buildInfoStep()
                      : _currentStep == 1
                      ? _buildShippingStep()
                      : _buildPaymentStep(),
                ),
              ),
            ),
          ),

          // ─── Bottom Summary ───
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.divider)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total', style: AppTypography.titleLarge),
                    Text(
                      '\$${total.toStringAsFixed(2)}',
                      style: AppTypography.price,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_currentStep < 2) {
                        setState(() => _currentStep++);
                      } else {
                        _showOrderConfirmation(context);
                      }
                    },
                    child: Text(
                      _currentStep < 2 ? 'CONTINUE →' : 'PLACE ORDER →',
                      style: AppTypography.button.copyWith(
                        color: AppColors.buttonPrimaryText,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Step 1: Contact + Shipping Address ───
  Widget _buildInfoStep() {
    return FadeInRight(
      key: const ValueKey('info'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Contact Information', style: AppTypography.headlineSmall),
          const SizedBox(height: 16),
          _ChamelTextField(
            controller: _emailController,
            hint: 'Email address',
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Checkbox(
                value: _subscribeNewsletter,
                onChanged: (v) =>
                    setState(() => _subscribeNewsletter = v ?? false),
                activeColor: AppColors.accent,
                side: const BorderSide(color: AppColors.border),
              ),
              Text('Subscribe to newsletter', style: AppTypography.bodySmall),
            ],
          ),
          const SizedBox(height: 28),
          Text('Shipping Address', style: AppTypography.headlineSmall),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _ChamelTextField(
                  controller: _firstNameController,
                  hint: 'First name',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ChamelTextField(
                  controller: _lastNameController,
                  hint: 'Last name',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _ChamelTextField(controller: _addressController, hint: 'Address'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ChamelTextField(
                  controller: _cityController,
                  hint: 'City',
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 70,
                child: _ChamelTextField(
                  controller: _stateController,
                  hint: 'State',
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 90,
                child: _ChamelTextField(
                  controller: _zipController,
                  hint: 'ZIP',
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _ChamelTextField(
            controller: _phoneController,
            hint: 'Phone number',
            keyboardType: TextInputType.phone,
          ),
        ],
      ),
    );
  }

  // ─── Step 2: Shipping Method ───
  Widget _buildShippingStep() {
    return FadeInRight(
      key: const ValueKey('shipping'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Shipping Method', style: AppTypography.headlineSmall),
          const SizedBox(height: 20),
          _ShippingOption(
            title: 'Standard Shipping',
            subtitle: '5-7 business days',
            price: 'FREE',
            isSelected: _shippingMethod == 'standard',
            onTap: () => setState(() => _shippingMethod = 'standard'),
          ),
          const SizedBox(height: 12),
          _ShippingOption(
            title: 'Express Shipping',
            subtitle: '2-3 business days',
            price: '\$12.00',
            isSelected: _shippingMethod == 'express',
            onTap: () => setState(() => _shippingMethod = 'express'),
          ),
        ],
      ),
    );
  }

  // ─── Step 3: Payment ───
  Widget _buildPaymentStep() {
    return FadeInRight(
      key: const ValueKey('payment'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Payment', style: AppTypography.headlineSmall),
          const SizedBox(height: 20),
          // Apple Pay button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.apple, size: 22),
              label: Text('Pay', style: AppTypography.titleMedium),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('OR', style: AppTypography.labelSmall),
              ),
              const Expanded(child: Divider()),
            ],
          ),
          const SizedBox(height: 20),
          _ChamelTextField(
            controller: _cardNumberController,
            hint: 'Card number',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ChamelTextField(
                  controller: _cardExpiryController,
                  hint: 'MM / YY',
                  keyboardType: TextInputType.datetime,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ChamelTextField(
                  controller: _cardCvcController,
                  hint: 'CVC',
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showOrderConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.surface,
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FadeIn(
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, size: 32, color: Colors.white),
                ),
              ),
              const SizedBox(height: 20),
              Text('Order Placed!', style: AppTypography.headlineMedium),
              const SizedBox(height: 8),
              Text(
                'Thank you for your purchase.\nYour Chamelo eyewear is on its way.',
                textAlign: TextAlign.center,
                style: AppTypography.bodySmall,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    ref.read(cartProvider.notifier).clearCart();
                    Navigator.of(ctx).pop();
                    context.go('/home');
                  },
                  child: const Text('CONTINUE SHOPPING'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Custom Input Field ───
class _ChamelTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboardType;

  const _ChamelTextField({
    required this.controller,
    required this.hint,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: AppTypography.bodyMedium,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppTypography.bodyMedium.copyWith(
          color: AppColors.textTertiary,
        ),
      ),
    );
  }
}

// ─── Step Dot ───
class _StepDot extends StatelessWidget {
  final int index;
  final int currentStep;
  final String label;

  const _StepDot({
    required this.index,
    required this.currentStep,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = index <= currentStep;
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? AppColors.accent : Colors.transparent,
            border: Border.all(
              color: isActive ? AppColors.accent : AppColors.border,
              width: 1.5,
            ),
          ),
          child: Center(
            child: Text(
              '${index + 1}',
              style: TextStyle(
                color: isActive ? Colors.white : AppColors.textTertiary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            fontSize: 10,
            color: isActive ? AppColors.textPrimary : AppColors.textTertiary,
          ),
        ),
      ],
    );
  }
}

// ─── Step Line ───
class _StepLine extends StatelessWidget {
  final bool active;

  const _StepLine({required this.active});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: 1.5,
          color: active ? AppColors.accent : AppColors.border,
        ),
      ),
    );
  }
}

// ─── Shipping Option ───
class _ShippingOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final String price;
  final bool isSelected;
  final VoidCallback onTap;

  const _ShippingOption({
    required this.title,
    required this.subtitle,
    required this.price,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? AppColors.accent : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.accent : AppColors.border,
                  width: 1.5,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.accent,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.titleMedium),
                  Text(subtitle, style: AppTypography.bodySmall),
                ],
              ),
            ),
            Text(
              price,
              style: AppTypography.titleMedium.copyWith(
                color: price == 'FREE' ? AppColors.success : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
