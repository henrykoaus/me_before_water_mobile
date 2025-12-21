import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:provider/provider.dart';
import 'package:me_before_water/theme.dart';
import 'package:me_before_water/water_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _customAmountController = TextEditingController();
  String? _customAmountError;

  @override
  void dispose() {
    _customAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        if (_customAmountError != null) {
          setState(() {
            _customAmountError = null;
          });
        }
      },
      child: Stack(
        children: [
          Image.asset(
            "assets/background.png",
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width,
            fit: BoxFit.fill,
          ),
          Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              title: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset('assets/cropped_icon.png', height: 35),
                  const SizedBox(width: 8),
                  const Text('Me Before Water'),
                ],
              ),
            ),
            body: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Consumer<WaterProvider>(
                    builder: (context, waterProvider, child) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHydrationCard(
                            context,
                            waterProvider,
                            constraints,
                          ),
                          const SizedBox(height: 24),
                          _buildLogWaterCard(
                            context,
                            waterProvider,
                            constraints,
                          ),
                          const SizedBox(height: 24),
                          _buildTodaysEntries(context, waterProvider),
                        ],
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHydrationCard(
    BuildContext context,
    WaterProvider waterProvider,
    BoxConstraints constraints,
  ) {
    final isSmallScreen = constraints.maxWidth < 600;
    return Card(
      elevation: 0,
      color: AppTheme.secondaryColor.withAlpha(128),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Today's Hydration",
              style: isSmallScreen
                  ? Theme.of(context).textTheme.headlineMedium
                  : Theme.of(context).textTheme.displayMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Log your water intake and track your progress.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 32),
            Center(
              child: CircularPercentIndicator(
                radius: isSmallScreen ? 60.0 : 80.0,
                lineWidth: 12.0,
                percent: waterProvider.progress,
                center: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${(waterProvider.todayIntake / waterProvider.goal * 100).toStringAsFixed(0)}%',
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    Text(
                      'achieved',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
                progressColor: AppTheme.primaryColor,
                backgroundColor: Colors.white,
                circularStrokeCap: CircularStrokeCap.round,
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildInfoColumn('Goal', '${waterProvider.goal} ml', context),
                _buildInfoColumn(
                  'Intake',
                  '${waterProvider.todayIntake} ml',
                  context,
                ),
                _buildInfoColumn(
                  'Remaining',
                  '${waterProvider.remainingIntake} ml',
                  context,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogWaterCard(
    BuildContext context,
    WaterProvider waterProvider,
    BoxConstraints constraints,
  ) {
    final isSmallScreen = constraints.maxWidth < 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Log Water', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            _buildWaterButton(250, context, waterProvider),
            _buildWaterButton(500, context, waterProvider),
            _buildWaterButton(750, context, waterProvider),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _customAmountController,
                keyboardType: TextInputType.number,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly,
                ],
                onTap: () {
                  if (_customAmountError != null) {
                    setState(() {
                      _customAmountError = null;
                    });
                  }
                },
                decoration: InputDecoration(
                  labelText: 'Custom amount (ml)',
                  errorText: _customAmountError,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            ElevatedButton.icon(
              onPressed: () {
                final text = _customAmountController.text;
                if (text.isEmpty) {
                  setState(() {
                    _customAmountError = 'Please enter an amount';
                  });
                  return;
                }
                final amount = int.tryParse(text);
                if (amount == null || amount <= 9 || amount >= 5001) {
                  setState(() {
                    _customAmountError =
                        'Please enter a valid amount \n between 10 ml and 5000 ml';
                  });
                } else {
                  waterProvider.addIntake(amount);
                  _customAmountController.clear();
                  FocusScope.of(context).unfocus();
                  setState(() {
                    _customAmountError = null;
                  });
                }
              },
              icon: const Icon(Icons.add),
              label: Text(isSmallScreen ? '' : 'Add'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: isSmallScreen
                    ? const EdgeInsets.all(16)
                    : const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTodaysEntries(
    BuildContext context,
    WaterProvider waterProvider,
  ) {
    final todaysIntakes = waterProvider.intakes.where((intake) {
      final now = DateTime.now();
      return intake.date.year == now.year &&
          intake.date.month == now.month &&
          intake.date.day == now.day;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Today's Entries", style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        if (todaysIntakes.isEmpty)
          const Text('No entries yet today.')
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: todaysIntakes.length,
            itemBuilder: (context, index) {
              final intake = todaysIntakes[index];
              return ListTile(
                leading: const Icon(
                  Icons.local_drink,
                  color: AppTheme.primaryColor,
                ),
                title: Text('${intake.amount} ml'),
                subtitle: Text(
                  TimeOfDay.fromDateTime(intake.date).format(context),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.close, color: Colors.red),
                  onPressed: () => waterProvider.removeIntake(intake),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildInfoColumn(String title, String value, BuildContext context) {
    return Column(
      children: [
        Text(title, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 4),
        Text(value, style: Theme.of(context).textTheme.titleSmall),
      ],
    );
  }

  Widget _buildWaterButton(
    int amount,
    BuildContext context,
    WaterProvider waterProvider,
  ) {
    return OutlinedButton.icon(
      onPressed: () => waterProvider.addIntake(amount),
      icon: const Icon(Icons.local_drink_outlined),
      label: Text('${amount}ml'),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppTheme.primaryColor,
        side: const BorderSide(color: AppTheme.primaryColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      ),
    );
  }
}
