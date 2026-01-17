import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/iot_provider.dart';
import '../widgets/sensor_card.dart';
import '../widgets/led_control_card.dart';
import '../widgets/threshold_card.dart';

/// Main dashboard screen
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch initial data when screen loads
    Future.microtask(() {
      Provider.of<IoTProvider>(context, listen: false).initialize();
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ESP32 IoT Dashboard'),
        actions: [
          // Connection status indicator
          Consumer<IoTProvider>(
            builder: (context, provider, child) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Center(
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: provider.isConnected ? Colors.green : Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              );
            },
          ),

          // Statistics button - ADD THIS
          IconButton(
            icon: const Icon(Icons.bar_chart),
            tooltip: 'Statistics',
            onPressed: () {
              Navigator.pushNamed(context, '/statistics');
            },
          ),

          // Location button
          IconButton(
            icon: const Icon(Icons.location_on),
            tooltip: 'Circuit Visualization',
            onPressed: () {
              Navigator.pushNamed(context, '/location');
            },
          ),

          // Refresh button
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh Data',
            onPressed: () {
              Provider.of<IoTProvider>(context, listen: false).fetchStatus();
            },
          ),

          // Settings button
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            onPressed: () {
              Navigator.pushNamed(context, '/settings');
            },
          ),
        ],
      ),
      body: Consumer<IoTProvider>(
        builder: (context, provider, child) {
          // Show loading indicator on first load
          if (provider.isLoading && provider.temperature == null) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Connecting to ESP32...'),
                ],
              ),
            );
          }

          // Show error screen if not connected and no data
          if (provider.error != null && provider.temperature == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.cloud_off,
                      size: 64,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Cannot Connect to ESP32',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      provider.error ?? 'Unknown error',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () => provider.fetchStatus(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry Connection'),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pushNamed(context, '/settings');
                      },
                      icon: const Icon(Icons.settings),
                      label: const Text('Configure ESP32 IP'),
                    ),
                  ],
                ),
              ),
            );
          }

          // Main content with RefreshIndicator
          return RefreshIndicator(
            onRefresh: () => provider.fetchStatus(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Error banner
                  if (provider.error != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline, color: Colors.red),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              provider.error!,
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 20),
                            onPressed: () => provider.clearError(),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                    ),

                  // Temperature sensor card
                  SensorCard(
                    title: 'Temperature',
                    value: provider.temperature != null
                        ? '${provider.temperature!.toStringAsFixed(1)}°C'
                        : '--°C',
                    icon: Icons.thermostat,
                    color: Colors.orange,
                    subtitle: provider.temperature != null && provider.temperature! > 30
                        ? 'High temperature'
                        : null,
                  ),
                  const SizedBox(height: 16),

                  // Light sensor card
                  SensorCard(
                    title: 'Light',
                    value: provider.light != null
                        ? '${provider.light} lux'
                        : '-- lux',
                    icon: Icons.light_mode,
                    color: Colors.yellow[700]!,
                    subtitle: provider.light != null && provider.light! < 300
                        ? 'Low light conditions'
                        : null,
                  ),
                  const SizedBox(height: 24),

                  // LED control card
                  const LEDControlCard(),
                  const SizedBox(height: 24),

                  // Threshold configuration card
                  const ThresholdCard(),
                  const SizedBox(height: 16),

                  // System info card
                  if (provider.systemInfo != null)
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'System Information',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Divider(),
                            _buildInfoRow('Device', provider.systemInfo!.device),
                            _buildInfoRow('Version', provider.systemInfo!.version),
                            _buildInfoRow('Uptime', provider.systemInfo!.uptimeFormatted),
                            _buildInfoRow('WiFi SSID', provider.systemInfo!.wifi.ssid),
                            _buildInfoRow('IP Address', provider.systemInfo!.wifi.ip),
                            _buildInfoRow('Signal', provider.systemInfo!.wifi.signalStrength),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: Consumer<IoTProvider>(
        builder: (context, provider, child) {
          return FloatingActionButton(
            onPressed: () => provider.toggleLED(),
            tooltip: 'Quick Toggle LED',
            child: Icon(
              provider.ledStatus?.isOn == true
                  ? Icons.lightbulb
                  : Icons.lightbulb_outline,
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.grey[600]),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}