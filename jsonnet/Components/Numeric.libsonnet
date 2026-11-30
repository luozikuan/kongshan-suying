local settings = import '../Settings.libsonnet';
local numeric9 = import './Numeric/Numeric9.libsonnet';
local numericRow = import './Numeric/NumericRow.libsonnet';
local numericHex = import './Numeric/NumericHex.libsonnet';

{
  new(isDark, isPad, isPortrait):
    if settings.numericLayout == 'row' then
      numericRow.new(isDark, isPad, isPortrait, numericRow.KeyboardType.Chinese)
    else if settings.numericLayout == 'hex' then
      numericHex.new(isDark, isPad, isPortrait)
    else
      numeric9.new(isDark, isPad, isPortrait)
}
