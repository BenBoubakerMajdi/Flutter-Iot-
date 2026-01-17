import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../services/firebase_service.dart';
import '../models/sensor_reading.dart';

/// Statistics screen showing sensor data charts and analytics
class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({Key? key}) : super(key: key);

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  final FirebaseService _firebase = FirebaseService();

  String _selectedSensor = 'temperature';
  int _selectedPeriod = 24; // hours
  List<SensorReading> _readings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    final readings = await _firebase.getRecentReadings(
      sensorType: _selectedSensor,
      hours: _selectedPeriod,
    );

    setState(() {
      _readings = readings;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics & Analytics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Sensor selector
            _buildSensorSelector(),
            const SizedBox(height: 16),

            // Period selector
            _buildPeriodSelector(),
            const SizedBox(height: 24),

            // Statistics cards
            _buildStatisticsCards(),
            const SizedBox(height: 24),

            // Chart
            _buildChart(),
            const SizedBox(height: 24),

            // Data table
            _buildDataTable(),
          ],
        ),
      ),
    );
  }

  Widget _buildSensorSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Sensor',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildSensorButton(
                    'temperature',
                    'Temperature',
                    Icons.thermostat,
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSensorButton(
                    'light',
                    'Light',
                    Icons.light_mode,
                    Colors.yellow[700]!,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSensorButton(
      String value,
      String label,
      IconData icon,
      Color color,
      ) {
    final isSelected = _selectedSensor == value;

    return ElevatedButton.icon(
      onPressed: () {
        setState(() => _selectedSensor = value);
        _loadData();
      },
      icon: Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? color : Colors.grey[300],
        foregroundColor: isSelected ? Colors.white : Colors.black87,
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Time Period',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                _buildPeriodChip('1h', 1),
                _buildPeriodChip('6h', 6),
                _buildPeriodChip('24h', 24),
                _buildPeriodChip('7d', 168),
                _buildPeriodChip('30d', 720),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodChip(String label, int hours) {
    final isSelected = _selectedPeriod == hours;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          setState(() => _selectedPeriod = hours);
          _loadData();
        }
      },
    );
  }

  Widget _buildStatisticsCards() {
    if (_readings.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Center(
            child: Text('No data available for selected period'),
          ),
        ),
      );
    }

    final values = _readings.map((r) => r.value).toList();
    final average = values.reduce((a, b) => a + b) / values.length;
    final min = values.reduce((a, b) => a < b ? a : b);
    final max = values.reduce((a, b) => a > b ? a : b);
    final unit = _readings.first.unit;

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Average',
            '${average.toStringAsFixed(1)} $unit',
            Icons.analytics,
            Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Min',
            '${min.toStringAsFixed(1)} $unit',
            Icons.arrow_downward,
            Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Max',
            '${max.toStringAsFixed(1)} $unit',
            Icons.arrow_upward,
            Colors.red,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChart() {
    if (_readings.isEmpty) {
      return const SizedBox.shrink();
    }

    // Prepare data points
    final spots = _readings.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.value);
    }).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_selectedSensor == 'temperature' ? 'Temperature' : 'Light'} Over Time',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 250,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toStringAsFixed(0),
                            style: const TextStyle(fontSize: 10),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() >= _readings.length) {
                            return const Text('');
                          }
                          final reading = _readings[value.toInt()];
                          final time = DateFormat('HH:mm').format(reading.timestamp);
                          return Text(
                            time,
                            style: const TextStyle(fontSize: 9),
                          );
                        },
                        interval: (_readings.length / 5).ceilToDouble(),
                      ),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: true),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: _selectedSensor == 'temperature'
                          ? Colors.orange
                          : Colors.yellow[700],
                      barWidth: 3,
                      dotData: FlDotData(
                        show: _readings.length < 50,
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        color: (_selectedSensor == 'temperature'
                            ? Colors.orange
                            : Colors.yellow[700])!
                            .withOpacity(0.1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataTable() {
    if (_readings.isEmpty) {
      return const SizedBox.shrink();
    }

    // Show only last 10 readings
    final recentReadings = _readings.take(10).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Recent Readings',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Time')),
                  DataColumn(label: Text('Value')),
                  DataColumn(label: Text('Location')),
                ],
                rows: recentReadings.map((reading) {
                  return DataRow(
                    cells: [
                      DataCell(
                        Text(DateFormat('MMM dd, HH:mm:ss').format(reading.timestamp)),
                      ),
                      DataCell(
                        Text('${reading.value.toStringAsFixed(1)} ${reading.unit}'),
                      ),
                      DataCell(
                        Text(reading.location ?? 'Unknown'),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Showing ${recentReadings.length} of ${_readings.length} total readings',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}