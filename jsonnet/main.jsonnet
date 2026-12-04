local pinyinComponent = import 'Components/Pinyin.libsonnet';
local temp26Component = import 'Components/Pinyin/PinyinTemp26.libsonnet';
local alphabeticComponent = import 'Components/Alphabetic.libsonnet';
local numericComponent = import 'Components/Numeric.libsonnet';
local numericRowEnComponent = import 'Components/Numeric/NumericRowEn.libsonnet';
local symbolicComponent = import 'Components/Symbolic.libsonnet';
local symbolicRowEnComponent = import 'Components/Symbolic/SymbolicRowEn.libsonnet';
local panelComponent = import 'Components/Panel.libsonnet';
local settings = import 'Settings.libsonnet';
local utils = import 'Utils/Utils.libsonnet';

local nameToComponent = {
  pinyin: pinyinComponent,
  alphabetic: alphabeticComponent,
  numeric: numericComponent,
  panel: panelComponent,
  [if settings.symbolicLayout != 'default' then 'symbolic']: symbolicComponent,

   // 这几个组件只有在特定条件下才会被使用
  [if !std.startsWith(settings.keyboardLayout, '26') then 'temp26Key']: temp26Component,
  [if settings.numericLayout == 'row' then 'numericRowEn']: numericRowEnComponent,
  [if settings.symbolicLayout == 'row' then 'symbolicRowEn']: symbolicRowEnComponent,
};

local getFileName(componentName, isPad, isPortrait) =
  (if isPad then 'pad' else '') + utils.capitalize(componentName) + (if isPortrait then 'Portrait' else 'Landscape');

local keySoundConfig = {
  // keySound: {
  //   input: "key.wav",
  //   delete: "delete.wav",
  //   system: "system.wav",
  //   actions: [
  //     {
  //       action: { character: 'f' },
  //       url: "key_f.wav",
  //     },
  //     {
  //       action: { character: 'h' },
  //       url: "key_h.wav",
  //     },
  //   ]
  // }
};

local config = {
  author: '罗滋宽',
  schemaVersion: 2,
} + {
  [name]: {
    phone: {
      portrait: getFileName(name, isPad=false, isPortrait=true),
      landscape: getFileName(name, isPad=false, isPortrait=false),
    },
    pad: {
      portrait: getFileName(name, isPad=true, isPortrait=true),
      landscape: getFileName(name, isPad=true, isPortrait=false),
      floating: getFileName(name, isPad=false, isPortrait=true), // 浮动键盘始终为非 Pad 模式
    },
  } for name in std.objectFields(nameToComponent)
} + keySoundConfig;

// std.toString 生成的内容紧凑，生成速度快，但不易阅读，适合发布时使用
// std.manifestYamlDoc 生成的内容格式化良好，易于阅读，但生成速度慢，也更占用内存，适合在电脑上调试时使用
// 如果想让 debug=false，需要在命令行中使用 --tla-code debug=false 参数传入
function(debug=true)
  local toString =
    if debug then
      function(x) std.manifestYamlDoc(x, indent_array_in_object=true, quote_keys=false)
    else
      function(x) std.toString(x);
{
  'config.yaml': std.manifestYamlDoc(config, indent_array_in_object=true, quote_keys=false),
}
// 键盘布局文件: light/dark × portrait/landscape
+ std.foldl(function(acc, x) acc + x, [
  {
    [theme + '/' + getFileName(name, isPad=isPad, isPortrait=isPortrait) + '.yaml']:
      toString(nameToComponent[name].new(isDark=(theme == 'dark'), isPad=isPad, isPortrait=isPortrait))
    for name in std.objectFields(nameToComponent)
  }
  for theme in ['light', 'dark']
  for isPortrait in [true, false]
  for isPad in [false, true]
], {})
