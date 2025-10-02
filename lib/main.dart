import 'package:flutter/material.dart';

void main() => runApp(const CalculatorApp());

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CalculatorApp',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.grey),
        useMaterial3: true,
      ),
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
  String _display = '0';
  String _first = '';
  String _second = '';
  String? _op;
  bool _justEvaluated = false;
  bool _error = false;

  void _clear() {
    setState(() {
      _display = '0';
      _first = '';
      _second = '';
      _op = null;
      _justEvaluated = false;
      _error = false;
    });
  }

  void _onDigit(String d) {
    if (_error) return;
    setState(() {
      if (_justEvaluated && _op == null) {
        _first = '';
        _display = '0';
        _justEvaluated = false;
      }
      if (_op == null) {
        if (_first == '0') _first = '';
        _first += d;
        _display = _first.isEmpty ? '0' : _first;
      } else {
        if (_second == '0') _second = '';
        _second += d;
        _display = _second;
      }
    });
  }

  void _onOperator(String op) {
    if (_error) return;
    setState(() {
      if (_first.isEmpty) _first = _display == '0' ? '' : _display;
      if (_first.isEmpty) return;
      if (_op != null && _second.isNotEmpty) _equalsInternal();
      _op = op;
      _justEvaluated = false;
    });
  }

  void _onEquals() {
    if (_error) return;
    setState(_equalsInternal);
  }

  void _equalsInternal() {
    if (_first.isEmpty || _op == null || _second.isEmpty) return;
    final a = double.tryParse(_first) ?? 0;
    final b = double.tryParse(_second) ?? 0;

    if (_op == '/' && b == 0) {
      _display = 'Error';
      _error = true;
      _first = '';
      _second = '';
      _op = null;
      _justEvaluated = false;
      return;
    }

    double res = switch (_op) {
      '+' => a + b,
      '-' => a - b,
      '*' => a * b,
      '/' => a / b,
      _ => 0,
    };

    final out = (res % 1 == 0) ? res.toInt().toString() : res.toString();
    _display = out;
    _first = out;
    _second = '';
    _op = null;
    _justEvaluated = true;
  }

  Widget _key(String label, {bool operator = false}) {
    return InkWell(
      onTap: () {
        if (label == 'C') return _clear();
        if (label == '=') return _onEquals();
        if (<String>{'+', '-', '*', '/'}.contains(label)) {
          return _onOperator(label);
        }
        _onDigit(label);
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: operator ? Colors.blueGrey.shade100 : Colors.grey.shade200,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final expr = [
      if (_first.isNotEmpty) _first,
      if (_op != null) _op!,
      if (_second.isNotEmpty) _second,
    ].join(' ');

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              AnswerPanel(expression: expr.isEmpty ? ' ' : expr, result: _display),
              const SizedBox(height: 10),

              Expanded(
                child: GridView.count(
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 4,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 1.3,
                  children: [
                    _key('7'),
                    _key('8'),
                    _key('9'),
                    _key('/', operator: true),
                    _key('4'),
                    _key('5'),
                    _key('6'),
                    _key('*', operator: true),
                    _key('1'),
                    _key('2'),
                    _key('3'),
                    _key('-', operator: true),
                    _key('C', operator: true),
                    _key('0'),
                    _key('=', operator: true),
                    _key('+', operator: true),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AnswerPanel extends StatelessWidget {
  final String expression;
  final String result;
  const AnswerPanel({super.key, required this.expression, required this.result});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            expression,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            result,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
