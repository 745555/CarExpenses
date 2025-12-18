// presentation/ui/screens/reports_screen.dart

// ignore_for_file: deprecated_member_use, unnecessary_to_list_in_spreads

import 'package:ezoo/core/entities/statistics.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../view_models/reports_view_model.dart';
import '../../../shared/di/service_locator.dart';
import '../../../core/entities/expense.dart';
import '../../../core/entities/car.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  late final ReportsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = serviceLocator<ReportsViewModel>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FE),
        appBar: AppBar(
          centerTitle: true,
          scrolledUnderElevation: 0,
          elevation: 0,
          backgroundColor: const Color(0xFF1E40AF),
          foregroundColor: Colors.white,
          title: const Text(
            'التقارير والإحصائيات',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
          actions: [
            Consumer<ReportsViewModel>(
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
                      icon: const Icon(Icons.refresh_rounded),
                      iconSize: 22,
                      onPressed: viewModel.isLoading ? null : () => viewModel.loadData(),
                      splashRadius: 24,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(width: 12),
          ],
        ),
        body: Consumer<ReportsViewModel>(
          builder: (context, viewModel, child) {
            return _ReportsBody(viewModel: viewModel);
          },
        ),
      ),
    );
  }
}

class _ReportsBody extends StatelessWidget {
  final ReportsViewModel viewModel;

  const _ReportsBody({required this.viewModel});

  @override
  Widget build(BuildContext context) {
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
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1E40AF).withOpacity(0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1E40AF)),
              strokeWidth: 3,
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: const Color(0xFF1E40AF),
      backgroundColor: Colors.white,
      strokeWidth: 2.5,
      displacement: 50,
      onRefresh: () async {
        await viewModel.loadData();
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
          child: Column(
            children: [
              _FiltersSection(viewModel: viewModel),
              const SizedBox(height: 20),
              _ReportsContent(viewModel: viewModel),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _FiltersSection extends StatelessWidget {
  final ReportsViewModel viewModel;

  const _FiltersSection({required this.viewModel});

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
            offset: Offset(0, 30 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.filter_alt_rounded,
                    color: Color(0xFF1E40AF),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'تصفية التقارير',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _CarFilter(viewModel: viewModel),
              const SizedBox(height: 16),
              _PeriodFilter(viewModel: viewModel),
            ],
          ),
        ),
      ),
    );
  }
}

class _CarFilter extends StatelessWidget {
  final ReportsViewModel viewModel;

  const _CarFilter({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'السيارة',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Colors.grey[50],
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: viewModel.selectedCarId,
              isExpanded: true,
              icon: const Icon(Icons.arrow_drop_down_rounded),
              iconSize: 24,
              elevation: 0,
              dropdownColor: Colors.white,
              borderRadius: BorderRadius.circular(12),
              style: const TextStyle(
                color: Color(0xFF111827),
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
              items: [
                const DropdownMenuItem<String>(
                  value: null,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Icon(Icons.directions_car_rounded, size: 20, color: Color(0xFF6B7280)),
                        SizedBox(width: 12),
                        Text('جميع السيارات'),
                      ],
                    ),
                  ),
                ),
                ...viewModel.cars.map((car) {
                  return DropdownMenuItem<String>(
                    value: car.id,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          const Icon(Icons.directions_car_rounded, size: 20, color: Color(0xFF1E40AF)),
                          const SizedBox(width: 12),
                          Text(car.name),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ],
              onChanged: (value) {
                viewModel.setSelectedCar(value);
                viewModel.loadData();
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _PeriodFilter extends StatelessWidget {
  final ReportsViewModel viewModel;
  static const Map<ReportPeriod, String> periodLabels = {
    ReportPeriod.thisMonth: 'هذا الشهر',
    ReportPeriod.lastMonth: 'الشهر الماضي',
    ReportPeriod.thisYear: 'هذه السنة',
    ReportPeriod.lastYear: 'السنة الماضية',
    ReportPeriod.allTime: 'كل الفترات',
    ReportPeriod.custom: 'مخصص',
  };

  const _PeriodFilter({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'الفترة الزمنية',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Colors.grey[50],
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<ReportPeriod>(
              value: viewModel.selectedPeriod,
              isExpanded: true,
              icon: const Icon(Icons.arrow_drop_down_rounded),
              iconSize: 24,
              elevation: 0,
              dropdownColor: Colors.white,
              borderRadius: BorderRadius.circular(12),
              style: const TextStyle(
                color: Color(0xFF111827),
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
              items: ReportPeriod.values.map((period) {
                return DropdownMenuItem<ReportPeriod>(
                  value: period,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded, size: 20, color: Color(0xFF1E40AF)),
                        const SizedBox(width: 12),
                        Text(periodLabels[period] ?? period.toString()),
                      ],
                    ),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  viewModel.setSelectedPeriod(value);
                  viewModel.loadData();
                }
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _ReportsContent extends StatelessWidget {
  final ReportsViewModel viewModel;

  const _ReportsContent({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    if (viewModel.isLoading) {
      return Center(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1E40AF).withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1E40AF)),
            strokeWidth: 3,
          ),
        ),
      );
    }

    if (viewModel.errorMessage != null) {
      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) {
          return Opacity(
            opacity: value,
            child: Transform.translate(
              offset: Offset(0, 30 * (1 - value)),
              child: child,
            ),
          );
        },
        child: Container(
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFEF4444).withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFEF4444).withOpacity(0.08),
                ),
                child: const Icon(
                  Icons.error_outline_rounded,
                  size: 48,
                  color: Color(0xFFEF4444),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                viewModel.errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF111827),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        if (viewModel.statistics != null)
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 30 * (1 - value)),
                  child: child,
                ),
              );
            },
            child: _StatisticsCard(statistics: viewModel.statistics!),
          ),
        if (viewModel.statistics != null) const SizedBox(height: 20),
        if (viewModel.expenses.isEmpty)
          _EmptyExpensesPlaceholder(viewModel: viewModel)
        else
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 30 * (1 - value)),
                  child: child,
                ),
              );
            },
            child: _ExpensesList(viewModel: viewModel),
          ),
      ],
    );
  }
}

class _StatisticsCard extends StatelessWidget {
  final ExpenseStatistics statistics;

  const _StatisticsCard({required this.statistics});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(5.0),
        child: Column(
          children: [
            const Text(
              'الإحصائيات',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111827),
                letterSpacing: 0.2,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.grey.shade200,
                  width: 1.5,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _StatItem(
                    label: 'الإجمالي',
                    value: '${statistics.totalAmount.toStringAsFixed(2)} د.ل',
                    delay: 0,
                  ),
                  Container(
                    width: 1.5,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.grey.withOpacity(0.0),
                          Colors.grey.withOpacity(0.3),
                          Colors.grey.withOpacity(0.0),
                        ],
                      ),
                    ),
                  ),
                  _StatItem(
                    label: 'المتوسط الشهري',
                    value: '${statistics.monthlyAverage.toStringAsFixed(2)} د.ل',
                    delay: 200,
                  ),
                  Container(
                    width: 1.5,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.grey.withOpacity(0.0),
                          Colors.grey.withOpacity(0.3),
                          Colors.grey.withOpacity(0.0),
                        ],
                      ),
                    ),
                  ),
                  _StatItem(
                    label: 'عدد المصروفات',
                    value: statistics.totalExpenses.toString(),
                    delay: 400,
                  ),
                ],
              ),
            ),
            if (statistics.amountByType.isNotEmpty) ...[
              const SizedBox(height: 28),
              _TypeDistribution(statistics: statistics),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final int delay;

  const _StatItem({
    required this.label,
    required this.value,
    this.delay = 0,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 600 + delay),
      curve: Curves.easeOutCubic,
      builder: (context, animValue, child) {
        return Opacity(
          opacity: animValue,
          child: Transform.translate(
            offset: Offset(0, 15 * (1 - animValue)),
            child: child,
          ),
        );
      },
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1E40AF),
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w500,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeDistribution extends StatelessWidget {
  final ExpenseStatistics statistics;

  const _TypeDistribution({required this.statistics});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.pie_chart_rounded, size: 20, color: Color(0xFF1E40AF)),
            SizedBox(width: 8),
            Text(
              'التوزيع حسب النوع',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111827),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...statistics.amountByType.entries.map((entry) {
          final percentage = (entry.value / statistics.totalAmount * 100).toStringAsFixed(1);
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: _getExpenseTypeColor(entry.key),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _getExpenseTypeLabel(entry.key),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF111827),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '$percentage%',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E40AF),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: entry.value / statistics.totalAmount,
                  minHeight: 8,
                  backgroundColor: Colors.grey[200],
                  borderRadius: BorderRadius.circular(4),
                  valueColor: AlwaysStoppedAnimation(
                    _getExpenseTypeColor(entry.key),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      '${entry.value.toStringAsFixed(2)} د.ل',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF6B7280),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

  String _getExpenseTypeLabel(ExpenseType type) {
    switch (type) {
      case ExpenseType.fuel:
        return 'وقود';
      case ExpenseType.maintenance:
        return 'صيانة';
      case ExpenseType.insurance:
        return 'تأمين';
      case ExpenseType.cleaning:
        return 'غسيل';
      case ExpenseType.other:
        return 'أخرى';
    }
  }

  Color _getExpenseTypeColor(ExpenseType type) {
    switch (type) {
      case ExpenseType.fuel:
        return const Color(0xFFF59E0B);
      case ExpenseType.maintenance:
        return const Color(0xFFEF4444);
      case ExpenseType.insurance:
        return const Color(0xFF3B82F6);
      case ExpenseType.cleaning:
        return const Color(0xFF14B8A6);
      case ExpenseType.other:
        return const Color(0xFF6B7280);
    }
  }
}

class _EmptyExpensesPlaceholder extends StatelessWidget {
  final ReportsViewModel viewModel;

  const _EmptyExpensesPlaceholder({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.scale(
            scale: 0.9 + (0.1 * value),
            child: child,
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF1E40AF).withOpacity(0.05),
                    const Color(0xFF3B82F6).withOpacity(0.05),
                  ],
                ),
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF1E40AF).withOpacity(0.1),
                  width: 2,
                ),
              ),
              child: Icon(
                Icons.bar_chart_rounded,
                size: 60,
                color: Colors.grey[400],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'لا توجد مصروفات في هذه الفترة',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 15,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'جرب تغيير الفترة أو السيارة',
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 13,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpensesList extends StatelessWidget {
  final ReportsViewModel viewModel;

  const _ExpensesList({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.receipt_long_rounded, size: 20, color: Color(0xFF1E40AF)),
                SizedBox(width: 8),
                Text(
                  'آخر المصروفات',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Column(
              children: viewModel.expenses.asMap().entries.map((entry) {
                final index = entry.key;
                final expense = entry.value;
                return _ExpenseItem(
                  expense: expense,
                  index: index,
                  viewModel: viewModel,
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpenseItem extends StatelessWidget {
  final Expense expense;
  final int index;
  final ReportsViewModel viewModel;

  const _ExpenseItem({
    required this.expense,
    required this.index,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final car = viewModel.cars.firstWhere(
      (car) => car.id == expense.carId,
      orElse: () => Car(
        id: '',
        name: 'غير معروف',
        model: '',
        year: 0,
        plateNumber: '',
        createdAt: DateTime.now(),
      ),
    );

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 400 + (index * 100)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(20 * (1 - value), 0),
            child: child,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          border: Border.all(
            color: Colors.grey.shade200,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    _getExpenseTypeColor(expense.type).withOpacity(0.15),
                    _getExpenseTypeColor(expense.type).withOpacity(0.08),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _getExpenseTypeColor(expense.type).withOpacity(0.2),
                  width: 1.5,
                ),
              ),
              child: Icon(
                _getExpenseTypeIcon(expense.type),
                size: 26,
                color: _getExpenseTypeColor(expense.type),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getExpenseTypeLabel(expense.type),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: Color(0xFF111827),
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.directions_car_rounded,
                        size: 12,
                        color: Colors.grey[500],
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          car.name,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 12,
                        color: Colors.grey[500],
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _formatDate(expense.date),
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  if (expense.notes != null && expense.notes!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.note_rounded,
                          size: 12,
                          color: Colors.grey[500],
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            expense.notes!,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF10B981).withOpacity(0.15),
                  width: 1,
                ),
              ),
              child: Text(
                '${expense.amount.toStringAsFixed(2)} د.ل',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: Color(0xFF059669),
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getExpenseTypeLabel(ExpenseType type) {
    switch (type) {
      case ExpenseType.fuel:
        return 'وقود';
      case ExpenseType.maintenance:
        return 'صيانة';
      case ExpenseType.insurance:
        return 'تأمين';
      case ExpenseType.cleaning:
        return 'غسيل';
      case ExpenseType.other:
        return 'أخرى';
    }
  }

  Color _getExpenseTypeColor(ExpenseType type) {
    switch (type) {
      case ExpenseType.fuel:
        return const Color(0xFFF59E0B);
      case ExpenseType.maintenance:
        return const Color(0xFFEF4444);
      case ExpenseType.insurance:
        return const Color(0xFF3B82F6);
      case ExpenseType.cleaning:
        return const Color(0xFF14B8A6);
      case ExpenseType.other:
        return const Color(0xFF6B7280);
    }
  }

  IconData _getExpenseTypeIcon(ExpenseType type) {
    switch (type) {
      case ExpenseType.fuel:
        return Icons.local_gas_station_rounded;
      case ExpenseType.maintenance:
        return Icons.build_rounded;
      case ExpenseType.insurance:
        return Icons.security_rounded;
      case ExpenseType.cleaning:
        return Icons.cleaning_services_rounded;
      case ExpenseType.other:
        return Icons.more_horiz_rounded;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}