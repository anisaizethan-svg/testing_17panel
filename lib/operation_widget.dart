import 'package:flutter/material.dart';

import 'calculator.dart';
import 'operation.dart';
import 'service/number_api_service.dart';

class OperationWidget extends StatefulWidget {
  const OperationWidget({
    super.key,
    required this.operation,
    required this.service,
  });

  final Operation operation;
  final NumberApiService service;

  @override
  State<OperationWidget> createState() => _OperationWidgetState();
}

class _OperationWidgetState extends State<OperationWidget> {
  String _first = '';
  String _second = '';
  String? _result;
  String? _calculationError;
  String? _info;
  String? _requestError;
  bool _loading = false;
  int _inputRevision = 0;

  void _updateInputs() {
    setState(() {
      _inputRevision++;
      _result = _calculationError = _info = _requestError = null;
      _loading = false;
      if (_first.trim().isEmpty || _second.trim().isEmpty) return;
      try {
        _result = Calculator.format(
          const Calculator().calculate(widget.operation, _first, _second),
        );
      } on FormatException catch (error) {
        _calculationError = error.message;
      }
    });
  }

  Future<void> _getInfo(String result) async {
    FocusScope.of(context).unfocus();
    final revision = _inputRevision;
    setState(() {
      _loading = true;
      _info = _requestError = null;
    });
    String? info;
    String? error;
    try {
      info = (await widget.service.getNumberInfo(result)).text;
    } on NumberApiException catch (exception) {
      error = exception.message;
    }
    if (!mounted || revision != _inputRevision) return;
    setState(() {
      _loading = false;
      _info = info;
      _requestError = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final operation = widget.operation;
    final label = operation.label;
    final result = _result;
    final error = _calculationError ?? _requestError;
    const keyboard = TextInputType.numberWithOptions(
      decimal: true,
      signed: true,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ExcludeSemantics(
                child: SizedBox(
                  width: 28,
                  child: Text(
                    operation.symbol,
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
              ),
              Text(label, style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
          TextField(
            key: ValueKey('textField_top_$label'),
            keyboardType: keyboard,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(hintText: 'Enter 1st number'),
            onChanged: (value) {
              _first = value;
              _updateInputs();
            },
          ),
          TextField(
            key: ValueKey('textField_bottom_$label'),
            keyboardType: keyboard,
            decoration: const InputDecoration(hintText: 'Enter 2nd number'),
            onChanged: (value) {
              _second = value;
              _updateInputs();
            },
          ),
          const SizedBox(height: 8),
          Text(result == null ? 'Result:' : 'Result: $result'),
          ElevatedButton(
            key: ValueKey('elevated_button_$label'),
            onPressed: result == null || _loading
                ? null
                : () => _getInfo(result),
            child: const Text('Get Number Info'),
          ),
          if (_loading) const LinearProgressIndicator(),
          if (_info case final info?) Text(info),
          if (error != null)
            Text(
              error,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
    );
  }
}
