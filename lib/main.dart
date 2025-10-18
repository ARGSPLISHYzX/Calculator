import 'package:flutter/material.dart';
import 'dart:math' as math;

void main()
{
  runApp(const CalculatorApp());
}
class CalculatorApp extends StatelessWidget
{
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context)
  {
    return MaterialApp(
      title: 'Calculator',
      theme: ThemeData.dark(),
      home: const CalculatorScreen(),
    );
  }
}
class CalculatorScreen extends StatefulWidget
{
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen>
{
  String _displayText = '0';
  double? _firstNumber;
  String? _operation;
  String _secondInput = '';
  bool _isWaitingForSecondOperand = false;
  final Map<String, bool> _pressedButtons = {};

  void _onButtonPress(String value)
  {
    setState(()
    {
      _pressedButtons[value] = true;
    });

    Future.delayed(const Duration(milliseconds: 150), ()
    {
      if (mounted)
      {
        setState(()
        {
          _pressedButtons[value] = false;
        });
      }
    });

    if (value == 'C')
    {
      _clear();
    }
    else
    if (['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'].contains(value))
    {
      _inputDigit(value);
    }
    else if (value == '.')
    {
      _inputDot();
    }
    else if (['+', '-', '×', '÷', '^'].contains(value))
    {
      _setOperation(value);
    }
    else if (value == '=')
    {
      _calculateResult();
    }
    else if (value == '√')
    {
      _calculateSquareRoot();
    }
  }

  void _clear()
  {
    _displayText = '0';
    _firstNumber = null;
    _operation = null;
    _secondInput = '';
    _isWaitingForSecondOperand = false;
  }

  void _inputDigit(String digit)
  {
    if (_isWaitingForSecondOperand)
    {
      _secondInput = digit;
      _isWaitingForSecondOperand = false;
    }
    else
    {
      _secondInput = _secondInput.isEmpty ? digit : _secondInput + digit;
    }
    _updateDisplay();
  }

  void _inputDot()
  {
    if (_isWaitingForSecondOperand)
    {
      _secondInput = '0.';
      _isWaitingForSecondOperand = false;
    } else if (!_secondInput.contains('.'))
    {
      _secondInput += '.';
    }
    _updateDisplay();
  }

  void _setOperation(String op)
  {
    if (_firstNumber == null)
    {
      _firstNumber = double.tryParse(_secondInput) ?? 0;
    }
    else if (!_isWaitingForSecondOperand && _secondInput.isNotEmpty)
    {
      _performCalculation();
    }
    _operation = op;
    _isWaitingForSecondOperand = true;
    _secondInput = '';
    _updateDisplay();
  }

  void _updateDisplay()
  {
    if (_operation != null && _secondInput.isNotEmpty)
    {
      _displayText = '${_formatNumber(_firstNumber!)} $_operation $_secondInput';
    }
    else if (_operation != null)
    {
      _displayText = '${_formatNumber(_firstNumber!)} $_operation';
    }
    else
    {
      _displayText = _secondInput.isEmpty ? '0' : _secondInput;
    }
  }

  void _performCalculation()
  {
    final second = double.tryParse(_secondInput) ?? 0;
    try
    {
      final result = _calculateResultInternal(_firstNumber!, _operation!, second);
      _firstNumber = result;
      _secondInput = _formatNumber(result);
      _operation = null;
      _isWaitingForSecondOperand = false;
      _updateDisplay();
    }
    catch (e)
    {
      _displayText = 'Error';
      _clear();
    }
  }

  void _calculateResult()
  {
    if (_firstNumber == null || _operation == null || _secondInput.isEmpty)
    {
      return;
    }

    double second = double.tryParse(_secondInput) ?? 0;
    try
    {
      double result = _calculateResultInternal(
          _firstNumber!, _operation!, second);
      _displayText = _formatNumber(result);
      _firstNumber = null;
      _operation = null;
      _secondInput = _displayText;
      _isWaitingForSecondOperand = false;
    }
    catch (e)
    {
      _displayText = 'Error';
      _clear();
    }
  }
  void _calculateSquareRoot()
  {
    double current = double.tryParse(_secondInput) ??
        (_firstNumber ?? 0);

    if (current < 0)
    {
      _displayText = 'Error';
      _clear();
      return;
    }

    double result = math.sqrt(current);
    _displayText = _formatNumber(result);
    _firstNumber = null;
    _operation = null;
    _secondInput = _displayText;
    _isWaitingForSecondOperand = false;
  }

  double _calculateResultInternal(double first, String op, double second)
  {
    switch (op)
    {
      case '+':
        return first + second;
      case '-':
        return first - second;
      case '×':
        return first * second;
      case '÷':
        if (second == 0) throw Exception('Division by zero');
        return first / second;
      case '^':
        final result = math.pow(first, second);
        return result.toDouble();
      default:
        throw Exception('Unknown operation');
    }
  }

  String _formatNumber(double number)
  {
    if (number == number.toInt())
    {
      return number.toInt().toString();
    }
    else
    {
      return number
          .toStringAsFixed(6)
          .replaceAll(RegExp(r'0*$'), '')
          .replaceAll(RegExp(r'\.$'), '');
    }
  }

  Color _getButtonColor(String value)
  {
    if (value == 'C') return Colors.grey.shade300;
    if (['+', '-', '×', '÷', '=', '^','√'].contains(value))
    {
      return Colors.orange.shade300;
    }
    return Colors.grey.shade700;
  }

  Color _getPressedColor(String value)
  {
    if (value == 'C') return Colors.grey.shade500;
    if (['+', '-', '×', '÷', '=', '^'].contains(value))
    {
      return Colors.orange.shade600;
    }
    return Colors.grey.shade800;
  }

  Widget _buildButton(String value)
  {
    return GestureDetector(
      onTap: () => _onButtonPress(value),
      child: Container(
        decoration: BoxDecoration(
          color: _pressedButtons[value] == true
              ? _getPressedColor(value)
              : _getButtonColor(value),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 4,
              spreadRadius: 1,
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Center(
          child: Text(
            value,
            style: TextStyle(
              fontSize: MediaQuery.of(context).size.width / 15,
              fontWeight: FontWeight.bold,
              color: value == 'C' ? Colors.black : Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context)
  {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculator'),
        backgroundColor: Colors.black,
      ),
      body: Container(
        color: Colors.black,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              flex: 2, //
              child: Container(
                alignment: Alignment.bottomRight,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.grey.shade900,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _displayText,
                    style: TextStyle( //
                      fontSize: MediaQuery.of(context).size.width * 0.15,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: _buildButton('C')),
                          SizedBox(width: MediaQuery.of(context).orientation == Orientation.portrait ? 4 : 2),
                          Expanded(child: _buildButton('÷')),
                          SizedBox(width: MediaQuery.of(context).orientation == Orientation.portrait ? 4 : 2),
                          Expanded(child: _buildButton('^')),
                          SizedBox(width: MediaQuery.of(context).orientation == Orientation.portrait ? 4 : 2),
                          Expanded(child: _buildButton('√')),
                          SizedBox(width: MediaQuery.of(context).orientation == Orientation.portrait ? 4 : 2),
                        ],
                      ),
                      SizedBox(height: MediaQuery.of(context).orientation == Orientation.portrait ? 8 : 4),
                      Row(
                        children: [
                          Expanded(child: _buildButton('7')),
                          SizedBox(width: MediaQuery.of(context).orientation == Orientation.portrait ? 8 : 4),
                          Expanded(child: _buildButton('8')),
                          SizedBox(width: MediaQuery.of(context).orientation == Orientation.portrait ? 8 : 4),
                          Expanded(child: _buildButton('9')),
                          SizedBox(width: MediaQuery.of(context).orientation == Orientation.portrait ? 8 : 4),
                          Expanded(child: _buildButton('×')),
                        ],
                      ),
                      SizedBox(height: MediaQuery.of(context).orientation == Orientation.portrait ? 8 : 4),
                      Row(
                        children: [
                          Expanded(child: _buildButton('4')),
                          SizedBox(width: MediaQuery.of(context).orientation == Orientation.portrait ? 8 : 4),
                          Expanded(child: _buildButton('5')),
                          SizedBox(width: MediaQuery.of(context).orientation == Orientation.portrait ? 8 : 4),
                          Expanded(child: _buildButton('6')),
                          SizedBox(width: MediaQuery.of(context).orientation == Orientation.portrait ? 8 : 4),
                          Expanded(child: _buildButton('-')),
                        ],
                      ),
                      SizedBox(height: MediaQuery.of(context).orientation == Orientation.portrait ? 8 : 4),
                      Row(
                        children: [
                          Expanded(child: _buildButton('1')),
                          SizedBox(width: MediaQuery.of(context).orientation == Orientation.portrait ? 8 : 4),
                          Expanded(child: _buildButton('2')),
                          SizedBox(width: MediaQuery.of(context).orientation == Orientation.portrait ? 8 : 4),
                          Expanded(child: _buildButton('3')),
                          SizedBox(width: MediaQuery.of(context).orientation == Orientation.portrait ? 8 : 4),
                          Expanded(child: _buildButton('+')),
                        ],
                      ),
                      SizedBox(height: MediaQuery.of(context).orientation == Orientation.portrait ? 8 : 4),
                      Row(
                        children: [
                          Expanded(flex: 2, child: _buildButton('0')),
                          SizedBox(width: MediaQuery.of(context).orientation == Orientation.portrait ? 8 : 4),
                          Expanded(child: _buildButton('.')),
                          SizedBox(width: MediaQuery.of(context).orientation == Orientation.portrait ? 8 : 4),
                          Expanded(child: _buildButton('=')),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}