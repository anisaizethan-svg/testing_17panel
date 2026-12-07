enum Operation {
  adding('Adding', '+'),
  subtracting('Subtracting', '−'),
  multiplying('Multiplying', '×'),
  dividing('Dividing', '÷');

  const Operation(this.label, this.symbol);

  final String label;
  final String symbol;
}
