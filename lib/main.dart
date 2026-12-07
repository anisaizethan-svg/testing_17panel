import 'package:flutter/material.dart';

import 'operation.dart';
import 'operation_widget.dart';
import 'service/number_api_service.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({
    super.key,
    this.numberApiService = const NumberApiService(),
  });

  final NumberApiService numberApiService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: false,
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: Scaffold(
        appBar: AppBar(title: const Text('Calculator')),
        body: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              children: [
                for (final operation in Operation.values)
                  OperationWidget(
                    operation: operation,
                    service: numberApiService,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
