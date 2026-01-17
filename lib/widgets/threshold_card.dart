import 'package:flutter/material.dart';
import '../models/threshold_config.dart';
import '../providers/iot_provider.dart';
import 'package:provider/provider.dart';

/// Widget for displaying and configuring threshold
class ThresholdCard extends StatelessWidget {
  const ThresholdCard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<IoTProvider>(
      builder: (context, provider, child) {
        final threshold = provider.threshold;

        // Show loading only if threshold is null AND we're loading
        if (threshold == null && provider.isLoading) {
          return Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Padding(
              padding: EdgeInsets.all(40),
              child: Center(
                child: CircularProgressIndicator(),
              ),
            ),
          );
        }

        // If threshold is still null after loading, show error
        if (threshold == null) {
          return Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 12),
                  const Text('Failed to load threshold configuration'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => provider.fetchStatus(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        return Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Automatic Threshold',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Icon(
                      Icons.settings_suggest,
                      color: threshold.enabled ? Colors.blue : Colors.grey,
                      size: 28,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Enable/Disable switch
                SwitchListTile(
                  title: const Text('Enable Threshold'),
                  subtitle: Text(
                    threshold.enabled
                        ? 'Threshold is active'
                        : 'Threshold is disabled',
                  ),
                  value: threshold.enabled,
                  activeColor: Colors.blue,
                  onChanged: (value) {
                    provider.updateThreshold(
                      threshold.copyWith(enabled: value),
                    );
                  },
                  contentPadding: EdgeInsets.zero,
                ),
                const Divider(),

                // Threshold details
                ListTile(
                  leading: const Icon(Icons.sensors),
                  title: const Text('Sensor'),
                  trailing: Text(
                    threshold.sensor.toUpperCase(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  contentPadding: EdgeInsets.zero,
                ),
                ListTile(
                  leading: const Icon(Icons.compare_arrows),
                  title: const Text('Condition'),
                  trailing: Text(
                    '${threshold.operator} ${threshold.value}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  contentPadding: EdgeInsets.zero,
                ),
                const SizedBox(height: 8),

                // Description
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.lightbulb_outline, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          threshold.description,
                          style: const TextStyle(
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Configure button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _showThresholdDialog(context, provider, threshold),
                    icon: const Icon(Icons.settings),
                    label: const Text('Configure Threshold'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showThresholdDialog(
      BuildContext context,
      IoTProvider provider,
      ThresholdConfig threshold,
      ) {
    String selectedSensor = threshold.sensor;
    String selectedOperator = threshold.operator;
    double thresholdValue = threshold.value;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Configure Threshold'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Sensor selection
                DropdownButtonFormField<String>(
                  value: selectedSensor,
                  decoration: const InputDecoration(
                    labelText: 'Sensor',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'temperature',
                      child: Text('Temperature'),
                    ),
                    DropdownMenuItem(
                      value: 'light',
                      child: Text('Light'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() => selectedSensor = value!);
                  },
                ),
                const SizedBox(height: 16),

                // Operator selection
                DropdownButtonFormField<String>(
                  value: selectedOperator,
                  decoration: const InputDecoration(
                    labelText: 'Operator',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: '<', child: Text('Less than (<)')),
                    DropdownMenuItem(value: '>', child: Text('Greater than (>)')),
                    DropdownMenuItem(value: '==', child: Text('Equal to (==)')),
                    DropdownMenuItem(value: '<=', child: Text('Less or equal (<=)')),
                    DropdownMenuItem(value: '>=', child: Text('Greater or equal (>=)')),
                  ],
                  onChanged: (value) {
                    setState(() => selectedOperator = value!);
                  },
                ),
                const SizedBox(height: 16),

                // Value input
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Threshold Value',
                    border: OutlineInputBorder(),
                    helperText: 'Enter numeric value',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  controller: TextEditingController(text: thresholdValue.toString()),
                  onChanged: (value) {
                    thresholdValue = double.tryParse(value) ?? thresholdValue;
                  },
                ),
                const SizedBox(height: 16),

                // Preview
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Preview:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'LED turns ON when $selectedSensor $selectedOperator $thresholdValue',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                provider.updateThreshold(
                  ThresholdConfig(
                    enabled: threshold.enabled,
                    sensor: selectedSensor,
                    operator: selectedOperator,
                    value: thresholdValue,
                  ),
                );
                Navigator.pop(context);

                // Show success message
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Threshold updated successfully'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}