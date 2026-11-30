local settings = import '../../Settings.libsonnet';
local numericRow = import 'NumericRow.libsonnet';

{
  new(isDark, isPad, isPortrait):
    numericRow.new(isDark, isPad, isPortrait, numericRow.KeyboardType.English)
}
