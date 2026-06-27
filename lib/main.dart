import 'package:flutter/material.dart';
import 'dart:math' as math;

void main() {
  runApp(const ScientificCalculatorApp());
}

class ScientificCalculatorApp extends StatelessWidget {
  const ScientificCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Scientific Calculator',
      theme: ThemeData.dark(), // Clean dark mode interface
      home: const CalculatorHome(),
    );
  }
}

class CalculatorHome extends StatefulWidget {
  const CalculatorHome({super.key});

  @override
  State<CalculatorHome> createState() => _CalculatorHomeState();
}

class _CalculatorHomeState extends State<CalculatorHome> {
  String equation = "0";
  String result = "0";

  void buttonPressed(String buttonText) {
    setState(() {
      if (buttonText == "C") {
        equation = "0";
        result = "0";
      } else if (buttonText == "⌫") {
        equation = equation.substring(0, equation.length - 1);
        if (equation.isEmpty) equation = "0";
      } else if (buttonText == "=") {
        try {
          result = _calculateScientific(equation);
        } catch (e) {
          result = "Error";
        }
      } else {
        if (equation == "0" && buttonText != ".") {
          equation = buttonText;
        } else {
          equation = equation + buttonText;
        }
      }
    });
  }

  String _calculateScientific(String expr) {
    try {
      // 1. Handle Scientific Functions first
      if (expr.startsWith('sin(') && expr.endsWith(')')) {
        double val = double.parse(expr.substring(4, expr.length - 1));
        return math.sin(val * math.pi / 180).toStringAsFixed(4); 
      }
      if (expr.startsWith('cos(') && expr.endsWith(')')) {
        double val = double.parse(expr.substring(4, expr.length - 1));
        return math.cos(val * math.pi / 180).toStringAsFixed(4);
      }
      if (expr.startsWith('tan(') && expr.endsWith(')')) {
        double val = double.parse(expr.substring(4, expr.length - 1));
        return math.tan(val * math.pi / 180).toStringAsFixed(4);
      }
      if (expr.startsWith('√(') && expr.endsWith(')')) {
        double val = double.parse(expr.substring(2, expr.length - 1));
        return math.sqrt(val).toString();
      }
      if (expr.contains('^2')) {
        double val = double.parse(expr.replaceAll('^2', ''));
        return math.pow(val, 2).toString();
      }

      // 2. Arithmetic parsing fallback
      String parsedExpr = expr.replaceAll('×', '*').replaceAll('÷', '/');
      final RegExp regExp = RegExp(r'(\d+\.?\d*)|([+\-*/])');
      final matches = regExp.allMatches(parsedExpr).map((m) => m.group(0)!).toList();
      
      if (matches.isEmpty) return "0";
      
      double total = double.parse(matches[0]);
      for (int i = 1; i < matches.length; i += 2) {
        String op = matches[i];
        double nextVal = double.parse(matches[i + 1]);
        if (op == '+') total += nextVal;
        if (op == '-') total -= nextVal;
        if (op == '*') total *= nextVal;
        if (op == '/') total /= nextVal;
      }
      
      return (total % 1 == 0) ? total.toInt().toString() : total.toStringAsFixed(4);
    } catch (e) {
      return "Error";
    }
  }

  Widget buildButton(String buttonText, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(4.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 22),
            backgroundColor: color,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: () => buttonPressed(buttonText),
          child: Text(buttonText, style: const TextStyle(fontSize: 20, color: Colors.white)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scientific Calculator')),
      body: Column(
        children: <Widget>[
          Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.fromLTRB(10, 30, 20, 0),
            child: Text(equation, style: const TextStyle(fontSize: 32.0, color: Colors.grey)),
          ),
          Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.fromLTRB(10, 20, 20, 20),
            child: Text(result, style: const TextStyle(fontSize: 48.0, fontWeight: FontWeight.bold)),
          ),
          const Expanded(child: Divider()),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Row(children: [buildButton("sin(", Colors.blueGrey), buildButton("cos(", Colors.blueGrey), buildButton("tan(", Colors.blueGrey), buildButton("⌫", Colors.redAccent)]),
                Row(children: [buildButton("√(", Colors.blueGrey), buildButton("^2", Colors.blueGrey), buildButton(")", Colors.blueGrey), buildButton("÷", Colors.orange)]),
                Row(children: [buildButton("7", Colors.grey[800]!), buildButton("8", Colors.grey[800]!), buildButton("9", Colors.grey[800]!), buildButton("×", Colors.orange)]),
                Row(children: [buildButton("4", Colors.grey[800]!), buildButton("5", Colors.grey[800]!), buildButton("6", Colors.grey[800]!), buildButton("-", Colors.orange)]),
                Row(children: [buildButton("1", Colors.grey[800]!), buildButton("2", Colors.grey[800]!), buildButton("3", Colors.grey[800]!), buildButton("+", Colors.orange)]),
                Row(children: [buildButton("C", Colors.grey[700]!), buildButton("0", Colors.grey[800]!), buildButton(".", Colors.grey[800]!), buildButton("=", Colors.green)]),
              ],
            ),
          )
        ],
      ),
    );
  }
}
