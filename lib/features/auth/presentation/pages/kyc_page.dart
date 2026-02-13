import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:heroicons/heroicons.dart';

import '../../../../core/services/supabase_service.dart';
import '../../../../core/theme/app_theme.dart';

class KycPage extends ConsumerStatefulWidget {
  const KycPage({super.key});

  @override
  ConsumerState<KycPage> createState() => _KycPageState();
}

class _KycPageState extends ConsumerState<KycPage> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _nextOfKinNameController = TextEditingController();
  final _nextOfKinPhoneController = TextEditingController();
  final _nextOfKinAddressController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _accountNameController = TextEditingController();
  
  // State variables
  String? _selectedBankCode;
  String? _selectedBankName;
  bool _isLoading = false;
  
  // Nigerian Banks - Simple list without API calls
  final List<Map<String, String>> _banks = [
    {'name': 'Access Bank', 'code': '044'},
    {'name': 'Guaranty Trust Bank', 'code': '058'},
    {'name': 'Zenith Bank', 'code': '057'},
    {'name': 'First Bank of Nigeria', 'code': '011'},
    {'name': 'United Bank For Africa', 'code': '033'},
    {'name': 'Fidelity Bank', 'code': '070'},
    {'name': 'Union Bank of Nigeria', 'code': '032'},
    {'name': 'Sterling Bank', 'code': '232'},
    {'name': 'Stanbic IBTC Bank', 'code': '221'},
    {'name': 'Polaris Bank', 'code': '076'},
    {'name': 'Wema Bank', 'code': '035'},
    {'name': 'Ecobank Nigeria', 'code': '050'},
    {'name': 'Keystone Bank', 'code': '082'},
    {'name': 'FCMB', 'code': '214'},
    {'name': 'Heritage Bank', 'code': '030'},
    {'name': 'Kuda Bank', 'code': '090267'},
    {'name': 'Opay', 'code': '999992'},
    {'name': 'PalmPay', 'code': '999991'},
    {'name': 'Moniepoint', 'code': '50515'},
    {'name': 'VFD Microfinance Bank', 'code': '566'},
  ];

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _nextOfKinNameController.dispose();
    _nextOfKinPhoneController.dispose();
    _nextOfKinAddressController.dispose();
    _accountNumberController.dispose();
    _accountNameController.dispose();
    super.dispose();
  }

  Future<void> _submitKyc() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final user = SupabaseService.currentUser;
      if (user == null) throw Exception('User not authenticated');

      await SupabaseService.from('users').update({
        'full_name': _fullNameController.text.trim(),
        'phone_number': _phoneController.text.trim(),
        'address': _addressController.text.trim(),
        'next_of_kin_name': _nextOfKinNameController.text.trim(),
        'next_of_kin_phone': _nextOfKinPhoneController.text.trim(),
        'next_of_kin_address': _nextOfKinAddressController.text.trim(),
        'bank_name': _selectedBankName,
        'account_number': _accountNumberController.text.trim(),
        'account_name': _accountNameController.text.trim(),
        'is_kyc_completed': true,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', user.id);

      _showSnackBar('KYC completed successfully!', isError: false);
      context.go('/home');
    } catch (e) {
      _showSnackBar('KYC submission failed: ${e.toString()}', isError: true);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppTheme.errorColor : AppTheme.primaryGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Complete KYC'),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Card
              _buildHeaderCard(),
              const SizedBox(height: 24),
              
              // Personal Information
              _buildSectionCard(
                title: 'Personal Information',
                icon: HeroIcons.user,
                children: [
                  _buildTextField(
                    controller: _fullNameController,
                    label: 'Full Name',
                    hint: 'Enter your full name',
                    validator: (value) => value?.isEmpty == true ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _phoneController,
                    label: 'Phone Number',
                    hint: 'Enter your phone number',
                    keyboardType: TextInputType.phone,
                    validator: (value) => value?.isEmpty == true ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _addressController,
                    label: 'Address',
                    hint: 'Enter your address',
                    maxLines: 3,
                    validator: (value) => value?.isEmpty == true ? 'Required' : null,
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Next of Kin Information
              _buildSectionCard(
                title: 'Next of Kin Information',
                icon: HeroIcons.userGroup,
                children: [
                  _buildTextField(
                    controller: _nextOfKinNameController,
                    label: 'Next of Kin Name',
                    hint: 'Enter next of kin name',
                    validator: (value) => value?.isEmpty == true ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _nextOfKinPhoneController,
                    label: 'Next of Kin Phone',
                    hint: 'Enter next of kin phone',
                    keyboardType: TextInputType.phone,
                    validator: (value) => value?.isEmpty == true ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _nextOfKinAddressController,
                    label: 'Next of Kin Address',
                    hint: 'Enter next of kin address',
                    maxLines: 3,
                    validator: (value) => value?.isEmpty == true ? 'Required' : null,
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Bank Information
              _buildSectionCard(
                title: 'Bank Account Details',
                icon: HeroIcons.banknotes,
                children: [
                  _buildBankDropdown(),
                  const SizedBox(height: 16),
                  _buildAccountNumberField(),
                  const SizedBox(height: 16),
                  _buildAccountNameField(),
                ],
              ),
              
              const SizedBox(height: 32),
              
              // Submit Button
              _buildSubmitButton(),
              
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Card(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppTheme.primaryGreen, AppTheme.darkGreen],
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Column(
          children: [
            Icon(Icons.security, size: 48, color: Colors.white),
            SizedBox(height: 12),
            Text(
              'Complete Your Profile',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Provide your details to secure your account',
              style: TextStyle(color: Colors.white70),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required HeroIcons icon,
    required List<Widget> children,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                HeroIcon(icon, size: 24, color: AppTheme.primaryGreen),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
      validator: validator,
    );
  }

  Widget _buildBankDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedBankCode,
      decoration: InputDecoration(
        labelText: 'Select Bank',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
      items: _banks.map((bank) {
        return DropdownMenuItem<String>(
          value: bank['code'],
          child: Text(bank['name']!),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedBankCode = value;
          _selectedBankName = _banks.firstWhere((bank) => bank['code'] == value)['name'];
        });
      },
      validator: (value) => value == null ? 'Please select a bank' : null,
    );
  }

  Widget _buildAccountNumberField() {
    return TextFormField(
      controller: _accountNumberController,
      keyboardType: TextInputType.number,
      maxLength: 10,
      decoration: InputDecoration(
        labelText: 'Account Number',
        hintText: 'Enter 10-digit account number',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        counterText: '',
      ),
      validator: (value) {
        if (value?.isEmpty == true) return 'Required';
        if (value!.length != 10) return 'Must be 10 digits';
        return null;
      },
    );
  }

  Widget _buildAccountNameField() {
    return TextFormField(
      controller: _accountNameController,
      decoration: InputDecoration(
        labelText: 'Account Name',
        hintText: 'Enter account holder name',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
      validator: (value) => value?.isEmpty == true ? 'Please enter account name' : null,
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      height: 50,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _submitKyc,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryGreen,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Text(
                'Complete KYC',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }
}