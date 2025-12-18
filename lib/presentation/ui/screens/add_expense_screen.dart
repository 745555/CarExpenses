// presentation/ui/screens/add_expense_screen.dart

// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../view_models/add_expense_view_model.dart';
import '../../../shared/di/service_locator.dart';
import '../../../core/entities/expense.dart';

// 🎨 Theme Colors (Shared with Dashboard)
const Color _kPrimary = Color(0xFF1E40AF);
const Color _kPrimaryLight = Color(0xFF3B82F6);
const Color _kSurface = Colors.white;
const Color _kBackground = Color(0xFFF8F9FE);
const Color _kTextPrimary = Color(0xFF111827);
const Color _kTextSecondary = Color(0xFF4B5563);
const Color _kDivider = Color(0xFFE5E7EB);

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  late final AddExpenseViewModel _viewModel;
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel = serviceLocator<AddExpenseViewModel>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.loadCars();
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: Scaffold(
        backgroundColor: _kBackground,
        appBar: AppBar(
          centerTitle: true,
          scrolledUnderElevation: 0,
          elevation: 0,
          backgroundColor: _kPrimary,
          foregroundColor: Colors.white,
          title: const Text(
            'إضافة مصروف جديد',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
          actions: [
            Consumer<AddExpenseViewModel>(
              builder: (context, viewModel, child) {
                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 400),
                  builder: (context, value, child) {
                    return Transform.scale(
                      scale: 0.7 + (0.3 * value),
                      child: Opacity(
                        opacity: value,
                        child: child,
                      ),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: Icon(
                        Icons.save_rounded,
                        size: 22,
                        color: viewModel.isLoading ? Colors.grey[400] : Colors.white,
                      ),
                      onPressed: viewModel.isLoading ? null : () => _saveExpense(context),
                      splashRadius: 24,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(width: 12),
          ],
        ),
        body: Consumer<AddExpenseViewModel>(
          builder: (context, viewModel, child) {
            if (viewModel.isLoading && viewModel.cars.isEmpty) {
              return Center(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 600),
                  builder: (context, value, child) {
                    return Opacity(
                      opacity: value,
                      child: Transform.scale(
                        scale: 0.8 + (0.2 * value),
                        child: child,
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: _kSurface,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: _kPrimary.withOpacity(0.08),
                          blurRadius: 20,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(_kPrimary),
                      strokeWidth: 3,
                    ),
                  ),
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _CarSelector(viewModel: viewModel),
                    const SizedBox(height: 20),
                    _ExpenseTypeSelector(viewModel: viewModel),
                    const SizedBox(height: 20),
                    _AmountField(controller: _amountController),
                    const SizedBox(height: 20),
                    _DateSelector(viewModel: viewModel),
                    const SizedBox(height: 20),
                    _RecurrenceSelector(viewModel: viewModel),
                    const SizedBox(height: 20),
                    _NotesField(controller: _notesController),
                    const SizedBox(height: 30),
                    if (viewModel.errorMessage != null)
                      _ErrorMessage(message: viewModel.errorMessage!),
                    _SaveButton(
                      viewModel: viewModel,
                      onPressed: () => _saveExpense(context),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _saveExpense(BuildContext context) async {
    final viewModel = Provider.of<AddExpenseViewModel>(context, listen: false);

    if (_formKey.currentState!.validate()) {
      final success = await viewModel.addExpense(
        amount: double.parse(_amountController.text),
        notes: _notesController.text.isEmpty ? null : _notesController.text,
      );

      if (success && context.mounted) {
        Navigator.pop(context);
      }
    }
  }
}

// =============== Enhanced Widgets (Fixed Interaction) ===============

class _CarSelector extends StatelessWidget {
  final AddExpenseViewModel viewModel;

  const _CarSelector({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: _kSurface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: _kDivider, width: 1),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'اختر السيارة:',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: _kTextPrimary,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: viewModel.selectedCarId,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: _kBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: _kDivider),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: _kPrimary, width: 2),
                  ),
                  prefixIcon: Container(
                    margin: const EdgeInsets.only(right: 4),
                    child: const Icon(Icons.directions_car_rounded, color: _kTextSecondary),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                ),
                items: viewModel.cars.map((car) {
                  return DropdownMenuItem<String>(
                    value: car.id,
                    child: Text(
                      '${car.name} (${car.plateNumber})',
                      style: const TextStyle(fontSize: 15, color: _kTextPrimary),
                    ),
                  );
                }).toList(),
                onChanged: (value) => viewModel.setSelectedCar(value),
                validator: (value) {
                  if (value == null) {
                    return 'الرجاء اختيار سيارة';
                  }
                  return null;
                },
                dropdownColor: _kSurface,
                icon: const Icon(Icons.arrow_drop_down, color: _kTextSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExpenseTypeSelector extends StatefulWidget {
  final AddExpenseViewModel viewModel;
  static const Map<ExpenseType, String> typeLabels = {
    ExpenseType.fuel: 'وقود',
    ExpenseType.maintenance: 'صيانة',
    ExpenseType.insurance: 'تأمين',
    ExpenseType.cleaning: 'غسيل',
    ExpenseType.other: 'أخرى',
  };

  const _ExpenseTypeSelector({required this.viewModel});

  @override
  State<_ExpenseTypeSelector> createState() => _ExpenseTypeSelectorState();
}

class _ExpenseTypeSelectorState extends State<_ExpenseTypeSelector> {
  late Map<ExpenseType, bool> _pressedStates;

  @override
  void initState() {
    super.initState();
    _pressedStates = {
      for (final type in ExpenseType.values) type: false,
    };
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: _kSurface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: _kDivider, width: 1),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'نوع المصروف:',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: _kTextPrimary,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: ExpenseType.values.map((type) {
                  final isSelected = widget.viewModel.selectedType == type;
                  final isPressed = _pressedStates[type]!;

                  return GestureDetector(
                    onTapDown: (_) => setState(() => _pressedStates[type] = true),
                    onTapUp: (_) => setState(() => _pressedStates[type] = false),
                    onTapCancel: () => setState(() => _pressedStates[type] = false),
                    onTap: () {
                      setState(() => _pressedStates[type] = false);
                      widget.viewModel.setSelectedType(type); // ✅ تم التصحيح: تحديث الـ ViewModel
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      curve: Curves.easeOut,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? _kPrimary.withOpacity(0.1)
                            : isPressed
                                ? Colors.grey.shade100
                                : _kBackground,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? _kPrimary.withOpacity(0.3)
                              : _kDivider,
                          width: isSelected ? 1.5 : 1,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: _kPrimary.withOpacity(0.15),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : [],
                      ),
                      child: Text(
                        _ExpenseTypeSelector.typeLabels[type]!,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                          color: isSelected ? _kPrimary : _kTextPrimary,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AmountField extends StatelessWidget {
  final TextEditingController controller;

  const _AmountField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 750),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: _kSurface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: _kDivider, width: 1),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'المبلغ (د.ل):',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: _kTextPrimary,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: controller,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: _kBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: _kDivider),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: _kPrimary, width: 2),
                  ),
                  prefixIcon: Container(
                    margin: const EdgeInsets.only(right: 4),
                    child: const Icon(Icons.attach_money_rounded, color: _kTextSecondary),
                  ),
                  labelText: 'أدخل المبلغ',
                  labelStyle: TextStyle(color: _kTextSecondary, fontSize: 14),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'الرجاء إدخال المبلغ';
                  }
                  final amount = double.tryParse(value);
                  if (amount == null || amount <= 0) {
                    return 'الرجاء إدخال مبلغ صحيح';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateSelector extends StatefulWidget {
  final AddExpenseViewModel viewModel;

  const _DateSelector({required this.viewModel});

  @override
  State<_DateSelector> createState() => _DateSelectorState();
}

class _DateSelectorState extends State<_DateSelector> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: _kSurface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: _kDivider, width: 1),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'تاريخ المصروف:',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: _kTextPrimary,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 14),
              GestureDetector(
                onTapDown: (_) => setState(() => _isPressed = true),
                onTapUp: (_) => setState(() => _isPressed = false),
                onTapCancel: () => setState(() => _isPressed = false),
                onTap: () => _showDatePicker(context),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  curve: Curves.easeOut,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  decoration: BoxDecoration(
                    color: _kBackground,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _kPrimary.withOpacity(_isPressed ? 0.6 : 0.3),
                      width: _isPressed ? 1.8 : 1.2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        color: _kPrimary,
                        size: 20,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          _formatDate(widget.viewModel.selectedDate),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: _kTextPrimary,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.arrow_drop_down_rounded,
                        color: _kTextSecondary,
                        size: 22,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDatePicker(BuildContext context) async {
    final viewModel = Provider.of<AddExpenseViewModel>(context, listen: false);
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: viewModel.selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: _kPrimary,
              onPrimary: Colors.white,
              surface: _kSurface,
              onSurface: _kTextPrimary,
            ),
            dialogTheme: const DialogThemeData( // ✅ تم التصحيح: DialogThemeData بدل DialogTheme
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      viewModel.setSelectedDate(pickedDate);
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}

class _RecurrenceSelector extends StatefulWidget {
  final AddExpenseViewModel viewModel;
  static const Map<RecurrenceType, String> recurrenceLabels = {
    RecurrenceType.none: 'مرة واحدة',
    RecurrenceType.weekly: 'أسبوعي',
    RecurrenceType.monthly: 'شهري',
    RecurrenceType.yearly: 'سنوي',
  };

  const _RecurrenceSelector({required this.viewModel});

  @override
  State<_RecurrenceSelector> createState() => _RecurrenceSelectorState();
}

class _RecurrenceSelectorState extends State<_RecurrenceSelector> {
  late Map<RecurrenceType, bool> _pressedStates;

  @override
  void initState() {
    super.initState();
    _pressedStates = {
      for (final type in RecurrenceType.values) type: false,
    };
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 850),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: _kSurface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: _kDivider, width: 1),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'التكرار:',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: _kTextPrimary,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: RecurrenceType.values.map((type) {
                  final isSelected = widget.viewModel.selectedRecurrence == type;
                  final isPressed = _pressedStates[type]!;

                  return GestureDetector(
                    onTapDown: (_) => setState(() => _pressedStates[type] = true),
                    onTapUp: (_) => setState(() => _pressedStates[type] = false),
                    onTapCancel: () => setState(() => _pressedStates[type] = false),
                    onTap: () {
                      setState(() => _pressedStates[type] = false);
                      widget.viewModel.setSelectedRecurrence(type); // ✅ تم التصحيح: تحديث الـ ViewModel
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      curve: Curves.easeOut,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.blueGrey.shade50
                            : isPressed
                                ? Colors.grey.shade100
                                : _kBackground,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? Colors.blueGrey.shade300
                              : _kDivider,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Text(
                        _RecurrenceSelector.recurrenceLabels[type]!,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                          color: isSelected ? Colors.blueGrey.shade800 : _kTextPrimary,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotesField extends StatelessWidget {
  final TextEditingController controller;

  const _NotesField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: _kSurface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: _kDivider, width: 1),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ملاحظات (اختياري):',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: _kTextPrimary,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: controller,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: _kBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: _kDivider),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: _kPrimary, width: 2),
                  ),
                  prefixIcon: Container(
                    margin: const EdgeInsets.only(right: 4),
                    child: const Icon(Icons.note_alt_rounded, color: _kTextSecondary),
                  ),
                  labelText: 'اكتب ملاحظاتك هنا',
                  labelStyle: TextStyle(color: _kTextSecondary, fontSize: 14),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                ),
                maxLines: 3,
                minLines: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorMessage extends StatelessWidget {
  final String message;

  const _ErrorMessage({required this.message});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 400),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 10 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF5F5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFFFD2D2), width: 1.5),
        ),
        child: Row(
          children: [
            Icon(Icons.error_outline, size: 20, color: const Color(0xFFEF4444)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFEF4444),
                ),
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SaveButton extends StatefulWidget {
  final AddExpenseViewModel viewModel;
  final VoidCallback onPressed;

  const _SaveButton({
    required this.viewModel,
    required this.onPressed,
  });

  @override
  State<_SaveButton> createState() => _SaveButtonState();
}

class _SaveButtonState extends State<_SaveButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 950),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          height: 56,
          decoration: BoxDecoration(
            gradient: widget.viewModel.isLoading
                ? const LinearGradient(
                    colors: [_kPrimary, _kPrimary],
                  )
                : LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      _kPrimary.withOpacity(_isPressed ? 0.85 : 1.0),
                      _kPrimaryLight.withOpacity(_isPressed ? 0.85 : 1.0),
                    ],
                  ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: _kPrimary.withOpacity(_isPressed ? 0.2 : 0.35),
                blurRadius: _isPressed ? 8 : 16,
                offset: Offset(0, _isPressed ? 3 : 6),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.viewModel.isLoading ? null : widget.onPressed,
              borderRadius: BorderRadius.circular(16),
              splashColor: Colors.white.withOpacity(0.3),
              child: widget.viewModel.isLoading
                  ? const Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          strokeWidth: 2.5,
                        ),
                      ),
                    )
                  : Center(
                      child: Text(
                        'حفظ المصروف',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}