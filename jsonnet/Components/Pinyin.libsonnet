local settings = import '../Settings.libsonnet';
local layout9  = import './Pinyin/Pinyin9.libsonnet';
local layout14 = import './Pinyin/Pinyin14.libsonnet';
local layout17 = import './Pinyin/Pinyin17.libsonnet';
local layoutKoukou = import './Pinyin/PinyinKouKou.libsonnet';
local layout18 = import './Pinyin/Pinyin18.libsonnet';
local layout26 = import './Pinyin/Pinyin26.libsonnet';
local layoutBopomofo = import './Pinyin/PinyinBopomofo.libsonnet';
local layoutSigma = import './Pinyin/PinyinSigma.libsonnet';

{
  new(isDark, isPad, isPortrait):
    if settings.keyboardLayout == '9' then
      layout9.new(isDark, isPad, isPortrait)
    else if settings.keyboardLayout == '14' then
      layout14.new(isDark, isPad, isPortrait)
    else if settings.keyboardLayout == '17' then
      layout17.new(isDark, isPad, isPortrait)
    else if settings.keyboardLayout == 'koukou' then
      layoutKoukou.new(isDark, isPad, isPortrait)
    else if settings.keyboardLayout == '18' then
      layout18.new(isDark, isPad, isPortrait)
    else if settings.keyboardLayout == 'bopomofo' then
      layoutBopomofo.new(isDark, isPad, isPortrait)
    else if settings.keyboardLayout == 'sigma' then
      layoutSigma.new(isDark, isPad, isPortrait)
    else
      layout26.new(isDark, isPad, isPortrait),
}
