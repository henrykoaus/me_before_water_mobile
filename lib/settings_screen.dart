import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:me_before_water/water_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  SettingsScreenState createState() => SettingsScreenState();
}

class SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _goalController;
  String? _goalError;

  @override
  void initState() {
    super.initState();
    final waterProvider = Provider.of<WaterProvider>(context, listen: false);
    _goalController = TextEditingController(
      text: waterProvider.goal.toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        if (_goalError != null) {
          setState(() {
            _goalError = null;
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
              title: const Text('Settings'),
            ),
            body: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Consumer<WaterProvider>(
                      builder: (context, waterProvider, child) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Adjust your daily hydration goals.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 32),
                            TextField(
                              controller: _goalController,
                              keyboardType: TextInputType.number,
                              inputFormatters: <TextInputFormatter>[
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              onTap: () {
                                if (_goalError != null) {
                                  setState(() {
                                    _goalError = null;
                                  });
                                }
                              },
                              decoration: InputDecoration(
                                labelText: 'Daily Goal (ml)',
                                errorText: _goalError,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton(
                              onPressed: () {
                                final newGoal = int.tryParse(
                                  _goalController.text,
                                );
                                if (newGoal == null || newGoal <= 499) {
                                  setState(() {
                                    _goalError = 'Goal must be at least 500 ml';
                                  });
                                } else if (newGoal >= 10001) {
                                  setState(() {
                                    _goalError = 'Max goal is 10000 ml';
                                  });
                                } else {
                                  waterProvider.setGoal(newGoal);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Goal updated successfully!',
                                      ),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                  FocusScope.of(context).unfocus();
                                  setState(() {
                                    _goalError = null;
                                  });
                                }
                              },
                              child: const Text('Save Changes'),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
