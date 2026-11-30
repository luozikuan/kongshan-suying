local settings = import '../Settings.libsonnet';
local symbolicRow = import './Symbolic/SymbolicRow.libsonnet';
local symbolicClassified = import './Symbolic/SymbolicClassified.libsonnet';

{
  new(isDark, isPad, isPortrait):
  if settings.symbolicLayout == 'row' then
    symbolicRow.new(isDark, isPad, isPortrait, symbolicRow.KeyboardType.Chinese)
  else if settings.symbolicLayout == 'classified' then
    symbolicClassified.new(isDark, isPad, isPortrait)
  else
    assert false : 'wrong symbolic layout type, settings.symbolicLayout=' + settings.symbolicLayout;
    {}
}
