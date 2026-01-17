import 'package:flutter/material.dart';
import '../models/led_status.dart';
import '../providers/iot_provider.dart';
import 'package:provider/provider.dart';

/// Widget for controlling LED
class LEDControlCard extends StatelessWidget {
  const LEDControlCard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<IoTProvider>(
      builder: (context, provider, child) {
        final ledStatus = provider.ledStatus;
        final isOn = ledStatus?.isOn ?? false;
        final isAutomatic = ledStatus?.isAutomatic ?? false;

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
                      'LED Control',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Icon(
                      Icons.lightbulb,
                      color: isOn ? Colors.yellow : Colors.grey,
                      size: 32,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Status display
                Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: isOn ? Colors.green : Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Status: ${isOn ? "ON" : "OFF"}',
                      style: const TextStyle(fontSize: 16),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isAutomatic ? Colors.blue.withOpacity(0.2) : Colors.grey.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        isAutomatic ? 'AUTO' : 'MANUAL',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isAutomatic ? Colors.blue : Colors.grey[700],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Control buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: (isAutomatic || provider.isLoading)
                            ? null
                            : () => provider.turnOnLED(),
                        icon: const Icon(Icons.power_settings_new),
                        label: const Text('ON'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: (isAutomatic || provider.isLoading)
                            ? null
                            : () => provider.turnOffLED(),
                        icon: const Icon(Icons.power_off),
                        label: const Text('OFF'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

// Toggle button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: (isAutomatic || provider.isLoading)
                        ? null
                        : () => provider.toggleLED(),
                    icon: const Icon(Icons.sync),
                    label: const Text('TOGGLE'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const Divider(height: 32),

                // Mode toggle
                SwitchListTile(
                  title: const Text('Automatic Mode'),
                  subtitle: const Text('Control LED based on threshold'),
                  value: isAutomatic,
                  activeColor: Colors.blue,
                  onChanged: (value) {
                    provider.setLEDMode(value ? 'automatic' : 'manual');
                  },
                  contentPadding: EdgeInsets.zero,
                ),

                if (isAutomatic)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, size: 16, color: Colors.blue),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'LED is controlled automatically by threshold rules',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blue[700],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}