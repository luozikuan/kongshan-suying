local symbolicRow = import 'SymbolicRow.libsonnet';

{
  new(isDark, isPad, isPortrait):
    symbolicRow.new(isDark, isPad, isPortrait, symbolicRow.KeyboardType.English),
}
