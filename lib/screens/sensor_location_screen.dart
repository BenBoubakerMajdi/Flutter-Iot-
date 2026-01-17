import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/iot_provider.dart';
import '../models/sensor_position.dart';
import 'dart:math' as math;

/// Screen showing physical sensor locations on ESP32 breadboard
class SensorLocationScreen extends StatefulWidget {
  const SensorLocationScreen({Key? key}) : super(key: key);

  @override
  State<SensorLocationScreen> createState() => _SensorLocationScreenState();
}

class _SensorLocationScreenState extends State<SensorLocationScreen> {
  String? _selectedSensor;

  // Define physical positions of components on breadboard
  final List<SensorPosition> _sensorPositions = [
    // ESP32 TTGO (center)
    SensorPosition(
      id: 'esp32',
      name: 'ESP32 TTGO',
      type: 'Microcontroller',
      gpioPin: '-',
      x: 0.5,
      y: 0.4,
    ),

    // Temperature Sensor (NTC)
    SensorPosition(
      id: 'temperature',
      name: 'Temperature Sensor',
      type: 'NTC Thermistor',
      gpioPin: 'GPIO32',
      x: 0.25,
      y: 0.25,
      unit: '°C',
    ),

    // Light Sensor (LDR)
    SensorPosition(
      id: 'light',
      name: 'Light Sensor',
      type: 'Photoresistor (LDR)',
      gpioPin: 'GPIO33',
      x: 0.75,
      y: 0.25,
      unit: 'lux',
    ),

    // LED
    SensorPosition(
      id: 'led',
      name: 'LED Indicator',
      type: 'LED',
      gpioPin: 'GPIO13',
      x: 0.5,
      y: 0.7,
    ),

    // Button
    SensorPosition(
      id: 'button',
      name: 'Push Button',
      type: 'Tactile Button',
      gpioPin: 'GPIO15',
      x: 0.3,
      y: 0.55,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Circuit Visualization'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showInfoDialog(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Title
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    'ESP32 Breadboard Layout',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Physical sensor positions on the circuit',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),

            // Breadboard visualization
            _buildBreadboardVisualization(context),

            const SizedBox(height: 16),

            // Component list with pins
            _buildComponentList(context),

            const SizedBox(height: 16),

            // Wiring diagram reference
            _buildWiringReference(context),
          ],
        ),
      ),
    );
  }

  Widget _buildBreadboardVisualization(BuildContext context) {
    return Consumer<IoTProvider>(
      builder: (context, provider, child) {
        // Update sensor values
        final updatedPositions = _sensorPositions.map((pos) {
          if (pos.id == 'temperature') {
            return pos.copyWith(
              isActive: provider.temperature != null,
              currentValue: provider.temperature,
            );
          } else if (pos.id == 'light') {
            return pos.copyWith(
              isActive: provider.light != null,
              currentValue: provider.light?.toDouble(),
            );
          } else if (pos.id == 'led') {
            return pos.copyWith(
              isActive: provider.ledStatus?.isOn ?? false,
            );
          }
          return pos;
        }).toList();

        return Card(
          margin: const EdgeInsets.all(16),
          elevation: 4,
          child: AspectRatio(
            aspectRatio: 1.5,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(12),
              ),
              child: CustomPaint(
                painter: BreadboardPainter(
                  sensors: updatedPositions,
                  selectedSensor: _selectedSensor,
                ),
                child: GestureDetector(
                  onTapDown: (details) {
                    _handleTap(context, details, updatedPositions);
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _handleTap(BuildContext context, TapDownDetails details,
      List<SensorPosition> positions) {
    final RenderBox box = context.findRenderObject() as RenderBox;
    final localPosition = box.globalToLocal(details.globalPosition);
    final size = box.size;

    final tapX = localPosition.dx / size.width;
    final tapY = localPosition.dy / size.height;

    // Find closest sensor
    SensorPosition? closest;
    double minDistance = double.infinity;

    for (final sensor in positions) {
      final distance = math.sqrt(
          math.pow(sensor.x - tapX, 2) + math.pow(sensor.y - tapY, 2)
      );

      if (distance < 0.1 && distance < minDistance) {
        minDistance = distance;
        closest = sensor;
      }
    }

    if (closest != null) {
      setState(() {
        _selectedSensor = closest!.id;
      });
      _showSensorDetails(context, closest);
    }
  }

  void _showSensorDetails(BuildContext context, SensorPosition sensor) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _getSensorIcon(sensor.id),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sensor.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        sensor.type,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            _buildDetailRow('GPIO Pin', sensor.gpioPin),
            if (sensor.currentValue != null)
              _buildDetailRow(
                'Current Value',
                '${sensor.currentValue!.toStringAsFixed(1)} ${sensor.unit ?? ''}',
              ),
            _buildDetailRow(
              'Status',
              sensor.isActive ? 'Active' : 'Inactive',
            ),
            if (sensor.id == 'temperature')
              _buildDetailRow('Connection', '3.3V → NTC → GPIO32 → 10kΩ → GND'),
            if (sensor.id == 'light')
              _buildDetailRow('Connection', '3.3V → LDR → GPIO33 → 10kΩ → GND'),
            if (sensor.id == 'led')
              _buildDetailRow('Connection', 'GPIO13 → 560Ω → LED → GND'),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComponentList(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Component List',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            ..._sensorPositions.map((sensor) => _buildComponentTile(sensor)),
          ],
        ),
      ),
    );
  }

  Widget _buildComponentTile(SensorPosition sensor) {
    return Consumer<IoTProvider>(
      builder: (context, provider, child) {
        String? status;
        Color statusColor = Colors.grey;

        if (sensor.id == 'temperature' && provider.temperature != null) {
          status = '${provider.temperature!.toStringAsFixed(1)}°C';
          statusColor = Colors.orange;
        } else if (sensor.id == 'light' && provider.light != null) {
          status = '${provider.light} lux';
          statusColor = Colors.yellow[700]!;
        } else if (sensor.id == 'led') {
          status = provider.ledStatus?.isOn == true ? 'ON' : 'OFF';
          statusColor = provider.ledStatus?.isOn == true
              ? Colors.green
              : Colors.red;
        }

        return ListTile(
          leading: _getSensorIcon(sensor.id),
          title: Text(sensor.name),
          subtitle: Text('${sensor.type} - Pin: ${sensor.gpioPin}'),
          trailing: status != null
              ? Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              status,
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          )
              : null,
          onTap: () => _showSensorDetails(context, sensor),
        );
      },
    );
  }

  Widget _buildWiringReference(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Wiring Reference',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            _buildWiringRow('Power Rails', '3.3V (red) / GND (black)'),
            _buildWiringRow('Temperature', 'GPIO32 with 10kΩ pull-down'),
            _buildWiringRow('Light', 'GPIO33 with 10kΩ pull-down'),
            _buildWiringRow('LED', 'GPIO13 with 560Ω resistor'),
            _buildWiringRow('Button', 'GPIO15 with internal pull-up'),
          ],
        ),
      ),
    );
  }

  Widget _buildWiringRow(String component, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.circle, size: 8, color: Colors.blue[300]),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 14, color: Colors.black87),
                children: [
                  TextSpan(
                    text: '$component: ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: description),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Icon _getSensorIcon(String id) {
    switch (id) {
      case 'esp32':
        return const Icon(Icons.memory, color: Colors.blue, size: 32);
      case 'temperature':
        return const Icon(Icons.thermostat, color: Colors.orange, size: 32);
      case 'light':
        return Icon(Icons.light_mode, color: Colors.yellow[700], size: 32);
      case 'led':
        return const Icon(Icons.lightbulb, color: Colors.green, size: 32);
      case 'button':
        return const Icon(Icons.touch_app, color: Colors.purple, size: 32);
      default:
        return const Icon(Icons.device_unknown, color: Colors.grey, size: 32);
    }
  }

  void _showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Circuit Information'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'This visualization shows the physical layout of sensors and components on the ESP32 breadboard.',
                style: TextStyle(fontSize: 14),
              ),
              SizedBox(height: 12),
              Text(
                'Tap on any component to see detailed connection information.',
                style: TextStyle(fontSize: 14),
              ),
              SizedBox(height: 12),
              Text(
                'Real-time values are displayed when sensors are active.',
                style: TextStyle(fontSize: 14, fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

/// Custom painter for breadboard visualization
class BreadboardPainter extends CustomPainter {
  final List<SensorPosition> sensors;
  final String? selectedSensor;

  BreadboardPainter({
    required this.sensors,
    this.selectedSensor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Draw breadboard background
    final breadboardPaint = Paint()
      ..color = const Color(0xFF2C2C2C)
      ..style = PaintingStyle.fill;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      breadboardPaint,
    );

    // Draw grid pattern
    final gridPaint = Paint()
      ..color = Colors.grey[800]!
      ..strokeWidth = 1;

    for (int i = 0; i < 20; i++) {
      final x = (i / 20) * size.width;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        gridPaint,
      );
    }

    for (int i = 0; i < 10; i++) {
      final y = (i / 10) * size.height;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        gridPaint,
      );
    }

    // Draw power rails
    final powerRailPaint = Paint()
      ..color = Colors.red
      ..strokeWidth = 4;

    canvas.drawLine(
      Offset(10, size.height * 0.1),
      Offset(size.width - 10, size.height * 0.1),
      powerRailPaint,
    );

    final groundRailPaint = Paint()
      ..color = Colors.black
      ..strokeWidth = 4;

    canvas.drawLine(
      Offset(10, size.height * 0.9),
      Offset(size.width - 10, size.height * 0.9),
      groundRailPaint,
    );

    // Draw connection wires
    _drawWires(canvas, size);

    // Draw components
    for (final sensor in sensors) {
      _drawComponent(canvas, size, sensor);
    }
  }

  void _drawWires(Canvas canvas, Size size) {
    final wirePaint = Paint()
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Temperature sensor wire (orange)
    wirePaint.color = Colors.orange.withOpacity(0.6);
    final tempSensor = sensors.firstWhere((s) => s.id == 'temperature');
    _drawWire(canvas, size, 0.5, 0.4, tempSensor.x, tempSensor.y, wirePaint);

    // Light sensor wire (yellow)
    wirePaint.color = Colors.yellow.withOpacity(0.6);
    final lightSensor = sensors.firstWhere((s) => s.id == 'light');
    _drawWire(canvas, size, 0.5, 0.4, lightSensor.x, lightSensor.y, wirePaint);

    // LED wire (green)
    wirePaint.color = Colors.green.withOpacity(0.6);
    final led = sensors.firstWhere((s) => s.id == 'led');
    _drawWire(canvas, size, 0.5, 0.4, led.x, led.y, wirePaint);
  }

  void _drawWire(Canvas canvas, Size size, double x1, double y1,
      double x2, double y2, Paint paint) {
    final path = Path();
    path.moveTo(x1 * size.width, y1 * size.height);

    // Curved wire
    final midX = (x1 + x2) / 2 * size.width;
    final midY = (y1 + y2) / 2 * size.height;

    path.quadraticBezierTo(
      midX,
      midY,
      x2 * size.width,
      y2 * size.height,
    );

    canvas.drawPath(path, paint);
  }

  void _drawComponent(Canvas canvas, Size size, SensorPosition sensor) {
    final x = sensor.x * size.width;
    final y = sensor.y * size.height;

    Color color;
    double radius;

    switch (sensor.id) {
      case 'esp32':
        color = Colors.blue;
        radius = 40;
        break;
      case 'temperature':
        color = Colors.orange;
        radius = 20;
        break;
      case 'light':
        color = Colors.yellow;
        radius = 20;
        break;
      case 'led':
        color = sensor.isActive ? Colors.green : Colors.red;
        radius = 15;
        break;
      case 'button':
        color = Colors.purple;
        radius = 15;
        break;
      default:
        color = Colors.grey;
        radius = 15;
    }

    // Highlight if selected
    if (sensor.id == selectedSensor) {
      final highlightPaint = Paint()
        ..color = Colors.white.withOpacity(0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;

      canvas.drawCircle(Offset(x, y), radius + 5, highlightPaint);
    }

    // Draw component
    final componentPaint = Paint()
      ..color = color.withOpacity(0.8)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(x, y), radius, componentPaint);

    // Draw border
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawCircle(Offset(x, y), radius, borderPaint);

    // Draw label
    final textPainter = TextPainter(
      text: TextSpan(
        text: sensor.gpioPin,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(x - textPainter.width / 2, y + radius + 5),
    );

    // Draw current value if available
    if (sensor.currentValue != null) {
      final valuePainter = TextPainter(
        text: TextSpan(
          text: '${sensor.currentValue!.toStringAsFixed(1)}${sensor.unit ?? ''}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );

      valuePainter.layout();
      valuePainter.paint(
        canvas,
        Offset(x - valuePainter.width / 2, y - radius - 20),
      );
    }
  }

  @override
  bool shouldRepaint(covariant BreadboardPainter oldDelegate) {
    return sensors != oldDelegate.sensors ||
        selectedSensor != oldDelegate.selectedSensor;
  }
}