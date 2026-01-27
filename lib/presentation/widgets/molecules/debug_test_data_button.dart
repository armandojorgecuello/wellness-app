import 'package:flutter/material.dart';
import '../../../utils/test_data_generator.dart';
import '../../../config/constants.dart';

/// Widget de debug para generar datos de prueba
/// Solo debe usarse en desarrollo
class DebugTestDataButton extends StatefulWidget {
  final String userId;

  const DebugTestDataButton({
    super.key,
    required this.userId,
  });

  @override
  State<DebugTestDataButton> createState() => _DebugTestDataButtonState();
}

class _DebugTestDataButtonState extends State<DebugTestDataButton> {
  final _testDataGenerator = TestDataGenerator();
  bool _isGenerating = false;
  String? _lastMessage;

  Future<void> _generateData(String type) async {
    setState(() {
      _isGenerating = true;
      _lastMessage = null;
    });

    try {
      switch (type) {
        case 'low_mood':
          await _testDataGenerator.generateLowMoodData(widget.userId);
          _lastMessage = '✅ Datos de bajo ánimo generados';
          break;
        case 'high_stress':
          await _testDataGenerator.generateHighStressData(widget.userId);
          _lastMessage = '✅ Datos de alto estrés generados';
          break;
        case 'poor_sleep':
          await _testDataGenerator.generatePoorSleepData(widget.userId);
          _lastMessage = '✅ Datos de poco sueño generados';
          break;
        case 'financial_worry':
          await _testDataGenerator.generateFinancialWorryData(widget.userId);
          _lastMessage = '✅ Datos de preocupaciones financieras generados';
          break;
        case 'combined':
          await _testDataGenerator.generateCombinedPatternData(widget.userId);
          _lastMessage = '✅ Datos de patrón combinado generados';
          break;
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_lastMessage ?? 'Datos generados'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Solo mostrar en modo debug
    // assert(() {
    //   return true;
    // }());

    return Card(
      color: Colors.orange.shade50,
      margin: const EdgeInsets.all(AppConstants.paddingM),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.bug_report, color: Colors.orange.shade700),
                const SizedBox(width: AppConstants.paddingS),
                Text(
                  'Debug: Generar Datos de Prueba',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.paddingM),
            Wrap(
              spacing: AppConstants.paddingS,
              runSpacing: AppConstants.paddingS,
              children: [
                _buildButton(
                  'Bajo Ánimo',
                  Icons.sentiment_very_dissatisfied,
                  'low_mood',
                  Colors.blue,
                ),
                _buildButton(
                  'Alto Estrés',
                  Icons.warning,
                  'high_stress',
                  Colors.red,
                ),
                _buildButton(
                  'Poco Sueño',
                  Icons.bedtime,
                  'poor_sleep',
                  Colors.purple,
                ),
                _buildButton(
                  'Preoc. Financieras',
                  Icons.account_balance_wallet,
                  'financial_worry',
                  Colors.orange,
                ),
                _buildButton(
                  'Patrón Combinado',
                  Icons.insights,
                  'combined',
                  Colors.deepPurple,
                ),
              ],
            ),
            if (_isGenerating)
              const Padding(
                padding: EdgeInsets.only(top: AppConstants.paddingM),
                child: LinearProgressIndicator(),
              ),
            if (_lastMessage != null && !_isGenerating)
              Padding(
                padding: const EdgeInsets.only(top: AppConstants.paddingS),
                child: Text(
                  _lastMessage!,
                  style: TextStyle(
                    color: Colors.green.shade700,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildButton(
    String label,
    IconData icon,
    String type,
    Color color,
  ) {
    return ElevatedButton.icon(
      onPressed: _isGenerating ? null : () => _generateData(type),
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.paddingM,
          vertical: AppConstants.paddingS,
        ),
      ),
    );
  }
}
