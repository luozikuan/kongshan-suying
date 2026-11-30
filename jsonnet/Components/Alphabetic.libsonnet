local layout26 = import './Pinyin/Pinyin26.libsonnet';

{
  new(isDark, isPad, isPortrait):
    layout26.new(isDark, isPad, isPortrait, layout26.KeyboardType.English),
}
