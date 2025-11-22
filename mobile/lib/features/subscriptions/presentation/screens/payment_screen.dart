import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/inputs/app_text_field.dart';
import '../../../../../components/cards/app_card.dart';
import '../../../../../components/loaders/app_loader.dart';
import '../../../../../components/typography/section_header.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../core/services/stripe_service.dart';
import '../../../../../core/utils/context_helper.dart';
import '../../../app_config/presentation/bloc/app_config_bloc.dart';
import '../../../app_config/domain/entities/app_config.dart';
import '../bloc/subscription_bloc.dart';

class PaymentScreen extends StatefulWidget {
  final String planId;

  const PaymentScreen({
    super.key,
    required this.planId,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    // Fix: Use safe context access to prevent "Could not find the correct Provider" errors
    // Initialize Stripe after the first frame to ensure context is mounted
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeStripe();
    });
  }

  Future<void> _initializeStripe() async {
    try {
      // Fix: Use safe context access - AppConfigBloc is at root level but context might not be ready in initState
      AppConfig? appConfig;
      ContextHelper.safeWithBloc<AppConfigBloc>(
        context,
        (bloc) {
          final appConfigState = bloc.state;
          if (appConfigState is AppConfigLoaded) {
            appConfig = appConfigState.config;
          } else if (appConfigState is AppConfigNotModified) {
            appConfig = appConfigState.cachedConfig;
          }
        },
      );

      // Initialize Stripe using StripeService (uses AppConfig or fallback)
      await StripeService.initialize(appConfig);

      // If still not initialized, show error
      if (!StripeService.isInitialized && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Payment system not configured. Please try again later.'),
          ),
        );
      }
    } catch (e) {
      // Handle initialization error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to initialize payment: ${e.toString()}'),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  String _formatCardNumber(String input) {
    // Remove all non-digits
    final digitsOnly = input.replaceAll(RegExp(r'\D'), '');
    
    // Add spaces every 4 digits
    final buffer = StringBuffer();
    for (int i = 0; i < digitsOnly.length; i++) {
      if (i > 0 && i % 4 == 0) {
        buffer.write(' ');
      }
      buffer.write(digitsOnly[i]);
    }
    return buffer.toString();
  }

  String _formatExpiry(String input) {
    // Remove all non-digits
    final digitsOnly = input.replaceAll(RegExp(r'\D'), '');
    
    if (digitsOnly.length >= 2) {
      return '${digitsOnly.substring(0, 2)}/${digitsOnly.substring(2)}';
    }
    return digitsOnly;
  }

  Future<void> _handlePayment() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_isProcessing) {
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      // Validate card details
      final cardNumber = _cardNumberController.text.replaceAll(' ', '');
      if (cardNumber.length < 13 || cardNumber.length > 19) {
        throw Exception('Invalid card number');
      }
      
      final expiryParts = _expiryController.text.split('/');
      if (expiryParts.length != 2) {
        throw Exception('Invalid expiry date');
      }
      
      final expiryMonth = int.tryParse(expiryParts[0]);
      final expiryYear = int.tryParse(expiryParts[1]);
      
      if (expiryMonth == null || expiryYear == null || expiryMonth < 1 || expiryMonth > 12) {
        throw Exception('Invalid expiry date');
      }
      
      if (_cvvController.text.length < 3 || _cvvController.text.length > 4) {
        throw Exception('Invalid CVV');
      }

      // Create payment method using Stripe
      // Note: For production, consider using Stripe's CardFormField widget
      // for better security and PCI compliance. The current implementation
      // uses manual card input which requires proper validation.
      final paymentMethod = await Stripe.instance.createPaymentMethod(
        params: PaymentMethodParams.card(
          paymentMethodData: PaymentMethodData(
            billingDetails: BillingDetails(
              name: _nameController.text,
            ),
          ),
        ),
      );

      // Note: In a production app, you should validate card details
      // and handle errors more gracefully. Consider using Stripe's
      // CardFormField widget for better UX and security.

      // Process subscription with payment method
      if (mounted) {
        context.read<SubscriptionBloc>().add(
              SubscribeEvent(
                planId: widget.planId,
                paymentMethodId: paymentMethod.id,
              ),
            );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Payment failed: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'Payment'),
      body: BlocListener<SubscriptionBloc, SubscriptionState>(
        listener: (context, state) {
          if (state is SubscriptionSubscribed) {
            context.go('/subscription/success');
          } else if (state is SubscriptionError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        child: BlocBuilder<SubscriptionBloc, SubscriptionState>(
          builder: (context, state) {
            if (state is SubscriptionLoading) {
              return const Center(child: AppLoader());
            }

            return SingleChildScrollView(
              padding: AppSpacing.all(AppSpacing.spacing4),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SectionHeader(title: 'Payment Information'),
                    const SizedBox(height: AppSpacing.spacing4),
                    AppCard(
                      variant: CardVariant.elevated,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AppTextField(
                            label: 'Cardholder Name',
                            controller: _nameController,
                            hint: 'John Doe',
                          ),
                          const SizedBox(height: AppSpacing.spacing4),
                          AppTextField(
                            label: 'Card Number',
                            controller: _cardNumberController,
                            keyboardType: TextInputType.number,
                            hint: '1234 5678 9012 3456',
                            maxLength: 19,
                            onChanged: (value) {
                              final formatted = _formatCardNumber(value);
                              if (formatted != value) {
                                _cardNumberController.value = TextEditingValue(
                                  text: formatted,
                                  selection: TextSelection.collapsed(
                                    offset: formatted.length,
                                  ),
                                );
                              }
                            },
                          ),
                          const SizedBox(height: AppSpacing.spacing4),
                          Row(
                            children: [
                              Expanded(
                                child: AppTextField(
                                  label: 'Expiry',
                                  controller: _expiryController,
                                  hint: 'MM/YY',
                                  maxLength: 5,
                                  onChanged: (value) {
                                    final formatted = _formatExpiry(value);
                                    if (formatted != value) {
                                      _expiryController.value = TextEditingValue(
                                        text: formatted,
                                        selection: TextSelection.collapsed(
                                          offset: formatted.length,
                                        ),
                                      );
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: AppSpacing.spacing4),
                              Expanded(
                                child: AppTextField(
                                  label: 'CVV',
                                  controller: _cvvController,
                                  obscureText: true,
                                  keyboardType: TextInputType.number,
                                  hint: '123',
                                  maxLength: 3,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.spacing6),
                    AppButton(
                      label: 'Complete Payment',
                      variant: ButtonVariant.primary,
                      isLoading: _isProcessing || state is SubscriptionLoading,
                      onPressed: (_isProcessing || state is SubscriptionLoading) ? null : _handlePayment,
                    ),
                    const SizedBox(height: AppSpacing.spacing4),
                    AppButton(
                      label: 'Cancel',
                      variant: ButtonVariant.text,
                      onPressed: () {
                        context.pop();
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

