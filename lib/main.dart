import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math' as math;

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Enhanced Calculator',
      theme: ThemeData.light().copyWith(
        primaryColor: Colors.blue,
      ),
      darkTheme: ThemeData.dark().copyWith(
        primaryColor: Colors.blue,
      ),
      home: const EnhancedCalculator(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class EnhancedCalculator extends StatefulWidget {
  const EnhancedCalculator({super.key});

  @override
  State<EnhancedCalculator> createState() => _EnhancedCalculatorState();
}

class _EnhancedCalculatorState extends State<EnhancedCalculator> with TickerProviderStateMixin {
  String _display = '0';
  String _operation = '';
  double _previousValue = 0;
  bool _waitingForOperand = false;
  bool _isDarkMode = false;
  bool _showAdvanced = false;
  List<String> _history = [];
  
  // Visual effects options
  int _visualEffectIndex = 0;
  final List<String> _visualEffects = [
    'None', 'Glow', 'Shadow', 'Neon', 'Glass', 'Rainbow', 'Pulse', 'Fire', 'Ice', 'Matrix', 'Hologram'
  ];
  
  // Typography options
  int _fontIndex = 0;
  final List<String> _fontFamilies = [
    'Default', 'Roboto Mono', 'Courier', 'Orbitron', 'Digital', 'Futuristic', 'Elegant', 'Bold'
  ];
  final List<double> _fontSizes = [64.0, 58.0, 72.0, 52.0, 80.0, 68.0, 76.0, 84.0];
  
  late AnimationController _glowController;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _loadState();
    _glowController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    _glowAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  // Load the last display value from shared preferences
  // Note: Operations are NOT saved between uses as per assignment requirements
  _loadState() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _display = prefs.getString('calculator_display') ?? '0';
      // Ensure operation state is cleared on app restart (assignment requirement)
      _operation = '';
      _previousValue = 0;
      _waitingForOperand = false;
    });
  }

  // Save the current display value
  _saveState() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('calculator_display', _display);
  }

  void _onButtonPressed(String buttonText) {
    setState(() {
      if (buttonText == 'C') {
        // Clear all
        _display = '0';
        _operation = '';
        _previousValue = 0;
        _waitingForOperand = false;
      } else if (buttonText == 'CE') {
        // Clear entry
        _display = '0';
        _waitingForOperand = false;
      } else if (buttonText == '+' || buttonText == '-' || buttonText == '*' || buttonText == '/') {
        _performOperation(buttonText);
      } else if (buttonText == '=') {
        _calculateResult();
      } else if (buttonText == '√') {
        _calculateSquareRoot();
      } else if (buttonText == 'x²') {
        _calculateSquare();
      } else if (buttonText == '1/x') {
        _calculateReciprocal();
      } else if (buttonText == '%') {
        _calculatePercentage();
      } else if (buttonText == '+/-') {
        _toggleSign();
      } else if (buttonText == 'sin') {
        _calculateSin();
      } else if (buttonText == 'cos') {
        _calculateCos();
      } else if (buttonText == 'tan') {
        _calculateTan();
      } else if (buttonText == 'ln') {
        _calculateLn();
      } else if (buttonText == 'log') {
        _calculateLog();
      } else if (buttonText == 'e^x') {
        _calculateExp();
      } else if (buttonText == 'x^y') {
        _performOperation('^');
      } else if (buttonText == 'THEME') {
        _toggleTheme();
      } else if (buttonText == 'VISUAL') {
        _cycleVisualEffects();
      } else if (buttonText == 'FONT') {
        _cycleFonts();
      } else if (buttonText == 'HIST') {
        _showHistory();
      } else if (buttonText == 'ADV') {
        _toggleAdvanced();
      } else {
        _inputDigit(buttonText);
      }
    });
    _saveState();
  }

  void _inputDigit(String digit) {
    if (_waitingForOperand) {
      _display = digit;
      _waitingForOperand = false;
    } else {
      if (_display.length < 8) {
        _display = _display == '0' ? digit : _display + digit;
      }
    }
  }

  void _performOperation(String nextOperation) {
    double inputValue = double.tryParse(_display) ?? 0;

    if (_previousValue == 0) {
      _previousValue = inputValue;
    } else if (_operation.isNotEmpty) {
      double result = _calculate(_previousValue, inputValue, _operation);
      
      if (result.isInfinite || result.isNaN) {
        _display = 'ERROR';
        _clear();
        return;
      }
      
      if (result.abs() > 99999999) {
        _display = 'OVERFLOW';
        _clear();
        return;
      }

      _display = _formatResult(result);
      _previousValue = result;
    }

    _waitingForOperand = true;
    _operation = nextOperation;
  }

  void _calculateResult() {
    double inputValue = double.tryParse(_display) ?? 0;

    if (_previousValue != 0 && _operation.isNotEmpty) {
      double result = _calculate(_previousValue, inputValue, _operation);
      
      if (result.isInfinite || result.isNaN) {
        _display = 'ERROR';
        _clear();
        return;
      }
      
      if (result.abs() > 99999999) {
        _display = 'OVERFLOW';
        _clear();
        return;
      }

      String calculation = '${_formatResult(_previousValue)} $_operation ${_formatResult(inputValue)} = ${_formatResult(result)}';
      _addToHistory(calculation);
      _display = _formatResult(result);
      _previousValue = 0;
      _operation = '';
      _waitingForOperand = true;
    }
  }

  double _calculate(double firstOperand, double secondOperand, String operation) {
    switch (operation) {
      case '+':
        return firstOperand + secondOperand;
      case '-':
        return firstOperand - secondOperand;
      case '*':
        return firstOperand * secondOperand;
      case '/':
        return secondOperand != 0 ? firstOperand / secondOperand : double.infinity;
      case '^':
        return math.pow(firstOperand, secondOperand).toDouble();
      default:
        return secondOperand;
    }
  }

  void _clear() {
    _display = '0';
    _operation = '';
    _previousValue = 0;
    _waitingForOperand = false;
  }

  String _formatResult(double result) {
    if (result == result.floor() && result.toString().length <= 8) {
      return result.toInt().toString();
    }
    
    String formatted = result.toStringAsFixed(6);
    formatted = formatted.replaceAll(RegExp(r'0+$'), '');
    formatted = formatted.replaceAll(RegExp(r'\.$'), '');
    
    if (formatted.length > 8) {
      return result.toStringAsExponential(2);
    }
    
    return formatted;
  }

  // New scientific operations
  void _calculateSquareRoot() {
    double value = double.tryParse(_display) ?? 0;
    if (value < 0) {
      _display = 'ERROR';
      return;
    }
    double result = math.sqrt(value);
    _display = _formatResult(result);
    _addToHistory('√$value = $_display');
    _waitingForOperand = true;
  }

  void _calculateSquare() {
    double value = double.tryParse(_display) ?? 0;
    double result = value * value;
    if (result.abs() > 99999999) {
      _display = 'OVERFLOW';
      return;
    }
    _display = _formatResult(result);
    _addToHistory('$value² = $_display');
    _waitingForOperand = true;
  }

  void _calculateReciprocal() {
    double value = double.tryParse(_display) ?? 0;
    if (value == 0) {
      _display = 'ERROR';
      return;
    }
    double result = 1 / value;
    _display = _formatResult(result);
    _addToHistory('1/$value = $_display');
    _waitingForOperand = true;
  }

  void _calculatePercentage() {
    double value = double.tryParse(_display) ?? 0;
    double result = value / 100;
    _display = _formatResult(result);
    _addToHistory('$value% = $_display');
    _waitingForOperand = true;
  }

  void _toggleSign() {
    if (_display != '0' && _display != 'ERROR' && _display != 'OVERFLOW') {
      if (_display.startsWith('-')) {
        _display = _display.substring(1);
      } else {
        _display = '-$_display';
      }
    }
  }

  // Trigonometric functions
  void _calculateSin() {
    double value = double.tryParse(_display) ?? 0;
    double result = math.sin(value * math.pi / 180); // Convert to radians
    _display = _formatResult(result);
    _addToHistory('sin($value°) = $_display');
    _waitingForOperand = true;
  }

  void _calculateCos() {
    double value = double.tryParse(_display) ?? 0;
    double result = math.cos(value * math.pi / 180); // Convert to radians
    _display = _formatResult(result);
    _addToHistory('cos($value°) = $_display');
    _waitingForOperand = true;
  }

  void _calculateTan() {
    double value = double.tryParse(_display) ?? 0;
    if (value == 90 || value == -90 || (value % 180) == 90) {
      _display = 'ERROR';
      return;
    }
    double result = math.tan(value * math.pi / 180); // Convert to radians
    _display = _formatResult(result);
    _addToHistory('tan($value°) = $_display');
    _waitingForOperand = true;
  }

  // Logarithmic functions
  void _calculateLn() {
    double value = double.tryParse(_display) ?? 0;
    if (value <= 0) {
      _display = 'ERROR';
      return;
    }
    double result = math.log(value);
    _display = _formatResult(result);
    _addToHistory('ln($value) = $_display');
    _waitingForOperand = true;
  }

  void _calculateLog() {
    double value = double.tryParse(_display) ?? 0;
    if (value <= 0) {
      _display = 'ERROR';
      return;
    }
    double result = math.log(value) / math.log(10); // Base 10 logarithm
    _display = _formatResult(result);
    _addToHistory('log($value) = $_display');
    _waitingForOperand = true;
  }

  void _calculateExp() {
    double value = double.tryParse(_display) ?? 0;
    if (value > 700) { // Prevent overflow
      _display = 'OVERFLOW';
      return;
    }
    double result = math.exp(value);
    if (result.isInfinite) {
      _display = 'OVERFLOW';
      return;
    }
    _display = _formatResult(result);
    _addToHistory('e^$value = $_display');
    _waitingForOperand = true;
  }

  void _toggleTheme() {
    _isDarkMode = !_isDarkMode;
  }

  void _toggleAdvanced() {
    _showAdvanced = !_showAdvanced;
  }

  void _addToHistory(String calculation) {
    _history.insert(0, calculation);
    if (_history.length > 10) {
      _history = _history.take(10).toList();
    }
  }

  void _showHistory() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: Colors.transparent,
          child: Container(
            width: MediaQuery.of(context).size.width * 0.9,
            height: MediaQuery.of(context).size.height * 0.7,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: _isDarkMode 
                  ? [Colors.grey[900]!, Colors.grey[800]!, Colors.grey[900]!]
                  : [Colors.blue[50]!, Colors.white, Colors.blue[50]!],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _isDarkMode ? Colors.cyanAccent : Colors.blue,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: (_isDarkMode ? Colors.cyanAccent : Colors.blue).withValues(alpha: 0.3),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              children: [
                // Header with visual effects
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: _isDarkMode 
                        ? [Colors.cyanAccent.withValues(alpha: 0.3), Colors.transparent]
                        : [Colors.blue.withValues(alpha: 0.3), Colors.transparent],
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(18),
                      topRight: Radius.circular(18),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.history,
                        color: _isDarkMode ? Colors.cyanAccent : Colors.blue,
                        size: 32,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'History',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: _isDarkMode ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                      Text(
                        '${_history.length}',
                        style: TextStyle(
                          fontSize: 14,
                          color: _isDarkMode ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                // History list with enhanced styling
                Expanded(
                  child: _history.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.calculate_outlined,
                                size: 64,
                                color: _isDarkMode ? Colors.grey[600] : Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No calculations yet',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: _isDarkMode ? Colors.grey[400] : Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Start calculating to see your history here',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: _isDarkMode ? Colors.grey[500] : Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                          itemCount: _history.length,
                          itemBuilder: (context, index) {
                            int reverseIndex = _history.length - 1 - index;
                            String calculation = _history[reverseIndex];
                            bool isEven = index % 2 == 0;
                            
                            return Container(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: isEven
                                    ? (_isDarkMode 
                                        ? [Colors.grey[800]!.withValues(alpha: 0.5), Colors.transparent]
                                        : [Colors.blue[50]!.withValues(alpha: 0.5), Colors.transparent])
                                    : [Colors.transparent, Colors.transparent],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _isDarkMode 
                                    ? Colors.grey[700]!.withValues(alpha: 0.3) 
                                    : Colors.grey[300]!.withValues(alpha: 0.3),
                                ),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                leading: CircleAvatar(
                                  backgroundColor: _isDarkMode ? Colors.cyanAccent : Colors.blue,
                                  child: Text(
                                    '${reverseIndex + 1}',
                                    style: TextStyle(
                                      color: _isDarkMode ? Colors.black : Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  calculation,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontFamily: 'RobotoMono',
                                    color: _isDarkMode ? Colors.white : Colors.black87,
                                  ),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: Icon(
                                        Icons.content_copy,
                                        color: _isDarkMode ? Colors.cyanAccent : Colors.blue,
                                        size: 20,
                                      ),
                                      onPressed: () {
                                        String result = calculation.split(' = ').last;
                                        Navigator.of(context).pop();
                                        // Copy to clipboard functionality would go here
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text('Copied: $result'),
                                            duration: const Duration(seconds: 1),
                                          ),
                                        );
                                      },
                                      tooltip: 'Copy result',
                                    ),
                                    Icon(
                                      Icons.arrow_forward_ios,
                                      color: _isDarkMode ? Colors.grey[500] : Colors.grey[400],
                                      size: 16,
                                    ),
                                  ],
                                ),
                                onTap: () {
                                  Navigator.of(context).pop();
                                  String result = calculation.split(' = ').last;
                                  setState(() {
                                    _display = result;
                                    _waitingForOperand = false;
                                  });
                                },
                              ),
                            );
                          },
                        ),
                ),
                // Action buttons with enhanced styling
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: _isDarkMode ? Colors.grey[700]! : Colors.grey[300]!,
                        width: 1,
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildHistoryButton(
                        'Export',
                        Icons.download,
                        () {
                          Navigator.of(context).pop();
                          // Export functionality would go here
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Export feature coming soon!'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        },
                      ),
                      _buildHistoryButton(
                        'Clear All',
                        Icons.delete_sweep,
                        () {
                          setState(() {
                            _history.clear();
                          });
                          Navigator.of(context).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('History cleared'),
                              duration: Duration(seconds: 1),
                            ),
                          );
                        },
                      ),
                      _buildHistoryButton(
                        'Close',
                        Icons.close,
                        () => Navigator.of(context).pop(),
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

  Widget _buildHistoryButton(String text, IconData icon, VoidCallback onPressed) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(text),
      style: ElevatedButton.styleFrom(
        backgroundColor: _isDarkMode ? Colors.grey[800] : Colors.grey[100],
        foregroundColor: _isDarkMode ? Colors.cyanAccent : Colors.blue,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        elevation: 5,
      ),
    );
  }

  void _cycleVisualEffects() {
    setState(() {
      _visualEffectIndex = (_visualEffectIndex + 1) % _visualEffects.length;
    });
  }

  void _cycleFonts() {
    setState(() {
      _fontIndex = (_fontIndex + 1) % _fontFamilies.length;
    });
  }

  BoxDecoration _getDisplayDecoration() {
    Color baseColor = _isDarkMode ? Colors.grey[850]! : Colors.grey[100]!;
    double animValue = _glowAnimation.value;
    
    switch (_visualEffects[_visualEffectIndex]) {
      case 'Glow':
        return BoxDecoration(
          color: baseColor,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: (_isDarkMode ? Colors.cyanAccent : Colors.blueAccent)
                  .withValues(alpha: 0.3 + (0.7 * animValue)),
              blurRadius: 20 + (15 * animValue),
              spreadRadius: 5 + (5 * animValue),
            ),
          ],
        );
      case 'Shadow':
        return BoxDecoration(
          color: baseColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              color: Colors.black87,
              blurRadius: 20,
              offset: Offset(8, 8),
            ),
            BoxShadow(
              color: Colors.black54,
              blurRadius: 15,
              offset: Offset(-3, -3),
            ),
          ],
        );
      case 'Neon':
        return BoxDecoration(
          color: baseColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Colors.cyan.withValues(alpha: 0.5 + (0.5 * animValue)), 
            width: 3,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.cyan.withValues(alpha: 0.6 + (0.4 * animValue)),
              blurRadius: 25 + (20 * animValue),
              spreadRadius: 3 + (4 * animValue),
            ),
            BoxShadow(
              color: Colors.purple.withValues(alpha: 0.3 * animValue),
              blurRadius: 15,
              spreadRadius: 1,
            ),
          ],
        );
      case 'Glass':
        return BoxDecoration(
          color: baseColor.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.1),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        );
      case 'Rainbow':
        return BoxDecoration(
          color: baseColor,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            width: 4,
            color: HSVColor.fromAHSV(1.0, (animValue * 360) % 360, 1.0, 1.0).toColor(),
          ),
          boxShadow: [
            BoxShadow(
              color: HSVColor.fromAHSV(0.8, (animValue * 360) % 360, 1.0, 1.0).toColor(),
              blurRadius: 25,
              spreadRadius: 3,
            ),
          ],
        );
      case 'Pulse':
        return BoxDecoration(
          color: Color.lerp(baseColor, Colors.deepPurple, 0.3 * animValue)!,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.deepPurple.withValues(alpha: 0.5 * animValue),
              blurRadius: 30 * animValue,
              spreadRadius: 8 * animValue,
            ),
          ],
        );
      case 'Fire':
        return BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.red.withValues(alpha: 0.8 + 0.2 * animValue),
              Colors.orange.withValues(alpha: 0.7 + 0.3 * animValue),
              Colors.yellow.withValues(alpha: 0.5 + 0.5 * animValue),
              baseColor,
            ],
          ),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.red.withValues(alpha: 0.6 * animValue),
              blurRadius: 20 + 10 * animValue,
              spreadRadius: 2 + 3 * animValue,
            ),
          ],
        );
      case 'Ice':
        return BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.lightBlue.withValues(alpha: 0.3 + 0.4 * animValue),
              Colors.white.withValues(alpha: 0.1 + 0.2 * animValue),
              baseColor,
            ],
          ),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.lightBlue.withValues(alpha: 0.7), width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.lightBlue.withValues(alpha: 0.4 * animValue),
              blurRadius: 15 + 10 * animValue,
              spreadRadius: 2,
            ),
          ],
        );
      case 'Matrix':
        return BoxDecoration(
          color: _isDarkMode ? Colors.grey[900]! : Colors.black87,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: Colors.green.withValues(alpha: 0.8), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.green.withValues(alpha: 0.3 + 0.4 * animValue),
              blurRadius: 10 + 8 * animValue,
              spreadRadius: 1,
            ),
          ],
        );
      case 'Hologram':
        return BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.cyan.withValues(alpha: 0.2 + 0.3 * animValue),
              Colors.purple.withValues(alpha: 0.1 + 0.2 * animValue),
              Colors.pink.withValues(alpha: 0.15 + 0.25 * animValue),
              baseColor.withValues(alpha: 0.8),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.cyan.withValues(alpha: 0.4 + 0.4 * animValue), 
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.cyan.withValues(alpha: 0.3 * animValue),
              blurRadius: 20,
              spreadRadius: 2,
            ),
            BoxShadow(
              color: Colors.purple.withValues(alpha: 0.2 * animValue),
              blurRadius: 15,
              offset: const Offset(5, 5),
            ),
          ],
        );
      default:
        return BoxDecoration(
          color: baseColor,
          borderRadius: BorderRadius.circular(8),
        );
    }
  }

  TextStyle _getDisplayTextStyle() {
    String fontFamily;
    FontWeight fontWeight = FontWeight.bold;
    
    switch (_fontFamilies[_fontIndex]) {
      case 'Roboto Mono':
        fontFamily = 'RobotoMono';
        break;
      case 'Courier':
        fontFamily = 'Courier';
        fontWeight = FontWeight.w600;
        break;
      case 'Orbitron':
        fontFamily = 'Orbitron';
        fontWeight = FontWeight.w800;
        break;
      case 'Digital':
        fontFamily = 'Digital';
        fontWeight = FontWeight.w700;
        break;
      case 'Futuristic':
        fontFamily = 'Orbitron'; // Fallback to available font
        fontWeight = FontWeight.w900;
        break;
      case 'Elegant':
        fontFamily = 'serif';
        fontWeight = FontWeight.w300;
        break;
      case 'Bold':
        fontFamily = '';
        fontWeight = FontWeight.w900;
        break;
      default:
        fontFamily = '';
    }

    // Dynamic color and effects based on visual effect
    Color textColor;
    List<Shadow> shadows = [];
    double animValue = _glowAnimation.value;
    
    switch (_visualEffects[_visualEffectIndex]) {
      case 'Neon':
        textColor = Colors.cyan;
        shadows = [
          Shadow(
            color: Colors.cyan,
            blurRadius: 15 + 10 * animValue,
          ),
          Shadow(
            color: Colors.purple.withValues(alpha: 0.5),
            blurRadius: 8,
            offset: const Offset(2, 2),
          ),
        ];
        break;
      case 'Fire':
        textColor = Colors.orange;
        shadows = [
          Shadow(
            color: Colors.red.withValues(alpha: 0.8),
            blurRadius: 12,
          ),
          Shadow(
            color: Colors.yellow.withValues(alpha: 0.6),
            blurRadius: 6,
            offset: const Offset(1, 1),
          ),
        ];
        break;
      case 'Ice':
        textColor = _isDarkMode ? Colors.lightBlue[100]! : Colors.lightBlue[800]!;
        shadows = [
          Shadow(
            color: _isDarkMode ? Colors.lightBlue : Colors.lightBlue[300]!,
            blurRadius: 10,
          ),
          Shadow(
            color: (_isDarkMode ? Colors.white : Colors.black).withValues(alpha: 0.3),
            blurRadius: 5,
            offset: const Offset(-1, -1),
          ),
        ];
        break;
      case 'Matrix':
        textColor = Colors.green;
        shadows = [
          Shadow(
            color: Colors.green,
            blurRadius: 8 + 5 * animValue,
          ),
        ];
        break;
      case 'Rainbow':
        textColor = HSVColor.fromAHSV(1.0, (animValue * 360) % 360, 1.0, 1.0).toColor();
        shadows = [
          Shadow(
            color: HSVColor.fromAHSV(0.8, ((animValue * 360) + 60) % 360, 1.0, 1.0).toColor(),
            blurRadius: 8,
          ),
        ];
        break;
      case 'Glow':
        textColor = _isDarkMode ? Colors.cyanAccent : Colors.black87;
        shadows = [
          Shadow(
            color: (_isDarkMode ? Colors.cyanAccent : Colors.blueAccent)
                .withValues(alpha: 0.8 + 0.2 * animValue),
            blurRadius: 12 + 8 * animValue,
          ),
        ];
        break;
      case 'Hologram':
        textColor = _isDarkMode ? Colors.cyan[200]! : Colors.cyan[800]!;
        shadows = [
          Shadow(
            color: Colors.cyan.withValues(alpha: 0.7),
            blurRadius: 10,
          ),
          Shadow(
            color: Colors.purple.withValues(alpha: 0.5),
            blurRadius: 6,
            offset: const Offset(2, 2),
          ),
        ];
        break;
      case 'Pulse':
        textColor = Color.lerp(
          _isDarkMode ? Colors.white : Colors.black87, 
          Colors.deepPurple, 
          0.3 + 0.4 * animValue
        )!;
        shadows = [
          Shadow(
            color: Colors.deepPurple.withValues(alpha: 0.8 * animValue),
            blurRadius: 15 * animValue,
          ),
        ];
        break;
      default:
        textColor = _isDarkMode ? Colors.white : Colors.black87;
    }

    return TextStyle(
      fontSize: _fontSizes[_fontIndex],
      color: textColor,
      fontWeight: fontWeight,
      fontFamily: fontFamily.isNotEmpty ? fontFamily : null,
      shadows: shadows.isNotEmpty ? shadows : null,
      letterSpacing: _visualEffects[_visualEffectIndex] == 'Matrix' ? 2.0 : 1.0,
    );
  }

  Widget _buildButton(String text, {Color? color, Color? textColor}) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(4),
        child: ElevatedButton(
          onPressed: () => _onButtonPressed(text),
          style: ElevatedButton.styleFrom(
            backgroundColor: color ?? (_isDarkMode ? Colors.grey[700] : Colors.grey[300]),
            foregroundColor: textColor ?? (_isDarkMode ? Colors.white : Colors.black),
            padding: const EdgeInsets.all(20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }



  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: _isDarkMode ? ThemeData.dark() : ThemeData.light(),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Enhanced Calculator'),
          backgroundColor: _isDarkMode ? Colors.grey[900] : Colors.blue,
          foregroundColor: Colors.white,
          actions: [
            // Theme toggle button
            IconButton(
              icon: Icon(_isDarkMode ? Icons.light_mode : Icons.dark_mode),
              onPressed: () => _onButtonPressed('THEME'),
              tooltip: 'Toggle Theme',
            ),
            // Visual effects button
            IconButton(
              icon: const Icon(Icons.auto_awesome),
              onPressed: () => _onButtonPressed('VISUAL'),
              tooltip: 'Visual Effects: ${_visualEffects[_visualEffectIndex]}',
            ),
            // Typography button
            IconButton(
              icon: const Icon(Icons.font_download),
              onPressed: () => _onButtonPressed('FONT'),
              tooltip: 'Font: ${_fontFamilies[_fontIndex]}',
            ),
            // History button
            IconButton(
              icon: const Icon(Icons.history),
              onPressed: () => _onButtonPressed('HIST'),
              tooltip: 'Show History',
            ),
            // Advanced features toggle
            IconButton(
              icon: const Icon(Icons.functions),
              onPressed: () => _onButtonPressed('ADV'),
              tooltip: _showAdvanced ? 'Hide Advanced' : 'Show Advanced',
            ),
          ],
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            // Check if the calculator is too small
            bool isTooSmall = constraints.maxWidth < 280 || constraints.maxHeight < 400;
            
            if (isTooSmall) {
              return Container(
                decoration: _getDisplayDecoration(),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedBuilder(
                        animation: _glowAnimation,
                        builder: (context, child) {
                          return Text(
                            '◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢',
                            style: TextStyle(
                              fontSize: 16 + (8 * _glowAnimation.value),
                              color: _isDarkMode ? Colors.cyanAccent : Colors.blue,
                              fontWeight: FontWeight.bold,
                              shadows: [
                                Shadow(
                                  color: (_isDarkMode ? Colors.cyanAccent : Colors.blue)
                                      .withValues(alpha: 0.8 * _glowAnimation.value),
                                  blurRadius: 10 * _glowAnimation.value,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      Icon(
                        Icons.zoom_out_map,
                        size: 48,
                        color: _isDarkMode ? Colors.grey[400] : Colors.grey[600],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Calculator too small!',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _isDarkMode ? Colors.white : Colors.black87,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Please increase window size\nto use the calculator',
                        style: TextStyle(
                          fontSize: 14,
                          color: _isDarkMode ? Colors.grey[400] : Colors.grey[600],
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: (_isDarkMode ? Colors.grey[800] : Colors.grey[200])!.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _isDarkMode ? Colors.grey[600]! : Colors.grey[400]!,
                          ),
                        ),
                        child: Text(
                          _display,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: _isDarkMode ? Colors.white : Colors.black87,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      AnimatedBuilder(
                        animation: _glowAnimation,
                        builder: (context, child) {
                          return Text(
                            '◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢',
                            style: TextStyle(
                              fontSize: 16 + (8 * _glowAnimation.value),
                              color: _isDarkMode ? Colors.cyanAccent : Colors.blue,
                              fontWeight: FontWeight.bold,
                              shadows: [
                                Shadow(
                                  color: (_isDarkMode ? Colors.cyanAccent : Colors.blue)
                                      .withValues(alpha: 0.8 * _glowAnimation.value),
                                  blurRadius: 10 * _glowAnimation.value,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            }
            
            return Column(
              children: [
                // Enhanced Display Area
                Expanded(
                  flex: 3,
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.all(8),
                    padding: const EdgeInsets.all(25),
                    decoration: _getDisplayDecoration(),
                    child: Column(
                      children: [
                        // Visual effect indicator
                        if (_visualEffects[_visualEffectIndex] != 'None')
                          Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.auto_awesome,
                                  size: 16,
                                  color: _isDarkMode ? Colors.cyanAccent : Colors.blue,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _visualEffects[_visualEffectIndex],
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: _isDarkMode ? Colors.grey[400] : Colors.grey[600],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        // Main display - Right aligned
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                _display,
                                style: _getDisplayTextStyle(),
                                maxLines: 1,
                                textAlign: TextAlign.right,
                              ),
                            ),
                          ),
                        ),
                        // Font and size indicator
                        Container(
                          margin: const EdgeInsets.only(top: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _fontFamilies[_fontIndex],
                                style: TextStyle(
                                  fontSize: 10,
                                  color: _isDarkMode ? Colors.grey[500] : Colors.grey[500],
                                ),
                              ),
                              Text(
                                '${_fontSizes[_fontIndex].toInt()}pt',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: _isDarkMode ? Colors.grey[500] : Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Button Grid
                Expanded(
                  flex: _showAdvanced ? 6 : 3,
                  child: Column(
                    children: [
                      // Advanced functions rows (conditional)
                      if (_showAdvanced) ...[
                        // Row 1: Basic scientific functions
                        Expanded(
                          child: Row(
                            children: [
                              _buildButton('√', color: Colors.purple, textColor: Colors.white),
                              _buildButton('x²', color: Colors.purple, textColor: Colors.white),
                              _buildButton('1/x', color: Colors.purple, textColor: Colors.white),
                              _buildButton('%', color: Colors.purple, textColor: Colors.white),
                            ],
                          ),
                        ),
                        // Row 2: Trigonometric functions
                        Expanded(
                          child: Row(
                            children: [
                              _buildButton('sin', color: Colors.deepPurple, textColor: Colors.white),
                              _buildButton('cos', color: Colors.deepPurple, textColor: Colors.white),
                              _buildButton('tan', color: Colors.deepPurple, textColor: Colors.white),
                              _buildButton('+/-', color: Colors.deepPurple, textColor: Colors.white),
                            ],
                          ),
                        ),
                        // Row 3: Additional scientific functions  
                        Expanded(
                          child: Row(
                            children: [
                              _buildButton('ln', color: Colors.indigo, textColor: Colors.white),
                              _buildButton('log', color: Colors.indigo, textColor: Colors.white),
                              _buildButton('e^x', color: Colors.indigo, textColor: Colors.white),
                              _buildButton('x^y', color: Colors.indigo, textColor: Colors.white),
                            ],
                          ),
                        ),
                      ],
                      // Row 1: 7, 8, 9, /
                      Expanded(
                        child: Row(
                          children: [
                            _buildButton('7'),
                            _buildButton('8'),
                            _buildButton('9'),
                            _buildButton('/', color: Colors.orange, textColor: Colors.white),
                          ],
                        ),
                      ),
                      // Row 2: 4, 5, 6, *
                      Expanded(
                        child: Row(
                          children: [
                            _buildButton('4'),
                            _buildButton('5'),
                            _buildButton('6'),
                            _buildButton('*', color: Colors.orange, textColor: Colors.white),
                          ],
                        ),
                      ),
                      // Row 3: 1, 2, 3, -
                      Expanded(
                        child: Row(
                          children: [
                            _buildButton('1'),
                            _buildButton('2'),
                            _buildButton('3'),
                            _buildButton('-', color: Colors.orange, textColor: Colors.white),
                          ],
                        ),
                      ),
                      // Row 4: CE, 0, C, +
                      Expanded(
                        child: Row(
                          children: [
                            _buildButton('CE', color: Colors.red, textColor: Colors.white),
                            _buildButton('0'),
                            _buildButton('C', color: Colors.red, textColor: Colors.white),
                            _buildButton('+', color: Colors.orange, textColor: Colors.white),
                          ],
                        ),
                      ),
                      // Row 5: = (spanning full width)
                      Expanded(
                        child: Container(
                          margin: const EdgeInsets.all(4),
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => _onButtonPressed('='),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.all(20),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              '=',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}