local colors = import '../Constants/Colors.libsonnet';
local fonts = import '../Constants/Fonts.libsonnet';
local toolbarParams = import '../Buttons/Toolbar.libsonnet';
local settings = import '../Settings.libsonnet';
local utils = import '../Utils/Utils.libsonnet';

local buttonCornerRadius = 8.5;

local swipeTextCenterNameToCenter = {
  'top':         {          y: 0.23 },
  'topLeft':     { x: 0.25, y: 0.25 },
  'topRight':    { x: 0.75, y: 0.25 },
  'bottom':      {          y: 0.77 },
  'bottomLeft':  { x: 0.25, y: 0.75 },
  'bottomRight': { x: 0.75, y: 0.75 },
  'hide':        null,
  'disabled':    null,
};

local swipeUpTextCenter = std.get(swipeTextCenterNameToCenter, settings.swipeUpTextCenter, null);
local swipeDownTextCenter = std.get(swipeTextCenterNameToCenter, settings.swipeDownTextCenter, null);

local textCenterWhenShowSwipeText = utils.calcMainTextCenter(swipeUpTextCenter, swipeDownTextCenter);


local getKeyboardActionText(params={}, key='action', isUppercase=false) =
  if std.objectHas(params, 'text') then
    { text: params.text }
  else if std.objectHas(params, key) then
    local action = params[key];
    if std.type(action) == 'object' then
      if std.objectHas(action, 'character') then
        local text = if isUppercase then std.asciiUpper(action.character) else action.character;
        { text: text }
      else if std.objectHas(action, 'symbol') then
        local text = if isUppercase then std.asciiUpper(action.symbol) else action.symbol;
        { text: text }
      else
        {}
    else
      {}
  else
    {};

// 先确定哪一层提供显示内容，再把这一层的属性叠加到常态上。
local foregroundKind(p) =
  if 'systemImageName' in p && settings.preferIcon then 'systemImage'
  else if 'assetImageName' in p then 'assetImage'
  else if 'text' in getKeyboardActionText(p) then 'text'
  else if 'systemImageName' in p then 'systemImage'
  else null;

local foreground(defaults, isDark, params, override={}) =
  local overrideKind = foregroundKind(override);
  local source = if overrideKind != null then override else params;
  local kind = if overrideKind != null then overrideKind else foregroundKind(params);
  local appearance = params + override;
  if kind == 'text' then utils.newTextStyle(defaults.text + appearance + getKeyboardActionText(source), isDark)
  else if kind == 'systemImage' then utils.newSystemImageStyle(defaults.systemImage + appearance, isDark)
  else if kind == 'assetImage' then utils.newAssetImageStyle(defaults.assetImage + appearance, isDark)
  else error '按键缺少可显示的文字或图标：' + std.toString(params + override);

local foregroundDefaults(normal, highlight, textSize, imageSize, styleAsset=false) =
  local colors = { normalColor: normal, highlightColor: highlight };
  local image = colors + { fontSize: imageSize };
  { text: colors + { fontSize: textSize }, systemImage: image, assetImage: if styleAsset then image else {} };

// 通用键盘背景样式
local keyboardBackgroundStyleName = 'keyboardBackgroundStyle';
local newKeyboardBackgroundStyle(isDark=false, params={}) = {
  [keyboardBackgroundStyleName]: utils.newGeometryStyle({
    normalColor: colors.keyboardBackgroundColor,
  } + params, isDark),
};

// 浮动键盘按钮背景样式
local floatingKeyboardButtonBackgroundStyleName = 'floatingKeyboardButtonBackgroundStyle';
local newFloatingKeyboardButtonBackgroundStyle(isDark=false, isPad=false, params={}) = {
  [floatingKeyboardButtonBackgroundStyleName]: utils.newGeometryStyle({
    insets: toolbarParams.floatingKeyboard.button.backgroundInsets(isPad).portrait,
    normalColor: colors.standardButtonBackgroundColor,
    highlightColor: colors.standardButtonHighlightedBackgroundColor,
    cornerRadius: buttonCornerRadius,
    normalLowerEdgeColor: colors.lowerEdgeOfButtonNormalColor,
    highlightLowerEdgeColor: colors.lowerEdgeOfButtonHighlightColor,
  } + params, isDark),
};

// 字母键按键动画名称
local buttonAnimationName = 'scaleAnimation';
local newButtonAnimation() = {
  [buttonAnimationName]: {
    animationType: 'scale',
    isAutoReverse: true,
    scale: 0.87,
    pressDuration: 60,
    releaseDuration: 80,
  },
};

// 字母键按钮背景样式
local alphabeticButtonBackgroundStyleName = 'alphabeticButtonBackgroundStyle';
local geometry(normal, highlight) = {
  buttonStyleType: 'geometry',
  normalColor: normal, highlightColor: highlight, cornerRadius: buttonCornerRadius,
  normalLowerEdgeColor: colors.lowerEdgeOfButtonNormalColor,
  highlightLowerEdgeColor: colors.lowerEdgeOfButtonHighlightColor,
};


// 字母键按钮前景样式
local newAlphabeticButtonForegroundStyle(isDark=false, params={}, highPriorityParams={}) =
  foreground(foregroundDefaults(
    colors.standardButtonForegroundColor, colors.standardButtonHighlightedForegroundColor,
    fonts.standardButtonTextFontSize, fonts.standardButtonImageFontSize, styleAsset=true),
    isDark, params, highPriorityParams);

// 字母键按钮上下滑提示前景样式
local newAlphabeticButtonAlternativeForegroundStyle(isDark=false, params={}, highPriorityParams={}) =
  foreground(foregroundDefaults(
    colors.alternativeForegroundColor, colors.alternativeHighlightedForegroundColor,
    fonts.alternativeTextFontSize, fonts.alternativeImageFontSize),
    isDark, params, highPriorityParams);

// 生成上下滑提示前景名称
local generateSwipeForegroundStyleName(name, direction='Up', suffix='') =
  assert direction == 'Up' || direction == 'Down' : 'direction 必须是 Up 或 Down';
  name + suffix + 'Swipe' + direction + 'ForegroundStyle';



// 大写字母键按钮前景样式
local newAlphabeticButtonUppercaseForegroundStyle(isDark=false, params={}, highPriorityParams={}) =
  foreground(foregroundDefaults(
    colors.standardButtonForegroundColor, colors.standardButtonHighlightedForegroundColor,
    fonts.standardButtonUppercasedTextFontSize, fonts.standardButtonImageFontSize),
    isDark, params, highPriorityParams);

// 字母提示大小
local hintStyleSize = {
  hintStyle: {
    size: { width: self.height, height: toolbarParams.toolbar.height },
  },
};

// 字母提示背景样式
local alphabeticHintBackgroundStyleName = 'alphabeticHintBackgroundStyle';
local newAlphabeticHintBackgroundStyle(isDark=false, params={}) = {
  [alphabeticHintBackgroundStyleName]: utils.newGeometryStyle({
    normalColor: colors.standardCalloutBackgroundColor,
    normalBorderColor: colors.standardCalloutBorderColor,
    highlightBorderColor: colors.standardCalloutBorderColor,
    borderSize: 0.5,
    shadowRadius: 3,
    normalShadowColor: colors.standardButtonShadowColor,
    highlightShadowColor: colors.standardButtonShadowColor,
  } + params, isDark),
};

// 字母提示前景样式
local newAlphabeticButtonHintStyle(isDark=false, params={}, highPriorityParams={}) =
  foreground(foregroundDefaults(
    colors.standardCalloutForegroundColor, colors.standardCalloutHighlightedForegroundColor,
    fonts.hintTextFontSize, fonts.hintImageFontSize),
    isDark, params, highPriorityParams);

// 长按背景样式
local longPressSymbolsBackgroundStyleName = 'longPressSymbolsBackgroundStyle';
local newLongPressSymbolsBackgroundStyle(isDark=false, params={}) = {
  [longPressSymbolsBackgroundStyleName]: utils.newGeometryStyle({
    normalColor: colors.standardCalloutBackgroundColor,
    highlightColor: colors.standardCalloutSelectedBackgroundColor,
    cornerRadius: 10,
    normalBorderColor: colors.standardCalloutBorderColor,
    highlightBorderColor: colors.standardCalloutBorderColor,
    borderSize: 0.5,
    shadowRadius: 3,
    normalShadowColor: colors.standardButtonShadowColor,
    highlightShadowColor: colors.standardButtonShadowColor,
  } + params, isDark),
};

// 长按前景样式
local newLongPressSymbolsForegroundStyle(isDark=false, params={}, highPriorityParams={}) =
  newAlphabeticButtonHintStyle(isDark,
    utils.excludeProperties(params, ['center', 'normalColor', 'highlightColor', 'fontSize']), highPriorityParams);

// 长按高亮背景样式
local longPressSymbolsSelectedBackgroundStyleName = 'longPressSymbolsSelectedBackgroundStyle';
local newLongPressSymbolsSelectedBackgroundStyle(isDark=false, params={}) = {
  [longPressSymbolsSelectedBackgroundStyleName]: utils.newGeometryStyle({
    normalColor: colors.standardCalloutSelectedBackgroundColor,
    highlightColor: colors.standardCalloutSelectedBackgroundColor,
    cornerRadius: buttonCornerRadius,
    normalLowerEdgeColor: colors.lowerEdgeOfButtonNormalColor,
    highlightLowerEdgeColor: colors.lowerEdgeOfButtonHighlightColor,
  } + params, isDark),
};

// 系统功能键按钮背景样式
local systemButtonBackgroundStyleName = 'systemButtonBackgroundStyle';

// 系统键按钮前景样式
local newSystemButtonForegroundStyle(isDark=false, params={}, highPriorityParams={}) =
  foreground(foregroundDefaults(
    colors.systemButtonForegroundColor, colors.systemButtonHighlightedForegroundColor,
    fonts.systemButtonTextFontSize, fonts.systemButtonImageFontSize, styleAsset=true),
    isDark, params, highPriorityParams);

// 彩色功能键按钮背景样式
local colorButtonBackgroundStyleName = 'colorButtonBackgroundStyle';

local colorButtonForegroundStyleName = 'colorButtonForegroundStyle';
local newColorButtonForegroundStyle(isDark=false, params={}, highPriorityParams={}) =
  foreground(foregroundDefaults(
    colors.colorButtonForegroundColor, colors.colorButtonHighlightedForegroundColor,
    fonts.systemButtonTextFontSize, fonts.systemButtonImageFontSize),
    isDark, params, highPriorityParams);

// 状态参数已经合并给自定义函数。内置函数另外保留覆盖层，以判断文字与图标谁优先。
local defaultMain(factory) = function(p)
  local make = if std.get(p, 'uppercaseFont', false) then newAlphabeticButtonUppercaseForegroundStyle
               else factory;
  make(std.get(p, 'isDark', false), std.get(p, 'baseParams', p), std.get(p, 'overrideParams', {}));
local defaultSwipe(p) = newAlphabeticButtonAlternativeForegroundStyle(std.get(p, 'isDark', false), std.get(p, 'swipeDisplay', p));
local baseStyle = {
  foreground: defaultMain(newAlphabeticButtonForegroundStyle),
  background: geometry(colors.standardButtonBackgroundColor, colors.standardButtonHighlightedBackgroundColor),
  swipeUp: defaultSwipe, swipeDown: defaultSwipe,
  uppercased: {}, capsLocked: {},
};
local alphabeticStyle = baseStyle + { backgroundStyleName: alphabeticButtonBackgroundStyleName };
local systemStyle = std.mergePatch(baseStyle, {
  backgroundStyleName: systemButtonBackgroundStyleName,
  foreground: defaultMain(newSystemButtonForegroundStyle),
  background: { normalColor: colors.systemButtonBackgroundColor, highlightColor: colors.systemButtonHighlightedBackgroundColor },
});
local colorStyle = std.mergePatch(baseStyle, {
  backgroundStyleName: colorButtonBackgroundStyleName,
  foreground: defaultMain(newColorButtonForegroundStyle),
  background: { normalColor: colors.colorButtonBackgroundColor, highlightColor: colors.colorButtonHighlightedBackgroundColor },
});
local presets = { alphabetic: alphabeticStyle, system: systemStyle, color: colorStyle };
local resolve(slot, params, isDark) =
  local result = if std.isFunction(slot) then slot(params { isDark:: isDark }) else slot;
  assert std.isObject(result) : '按键样式必须是对象或返回对象的函数';
  result;
local resolveSwipe(slot, center, params, override, dark) =
  local position = { center: center };
  resolve(slot, (position + params + override) { swipeDisplay:: position + override }, dark);
local resolveMain(slot, params, override, dark, upper=false) =
  resolve(slot, (params + override) {
    baseParams:: params, overrideParams:: override, uppercaseFont:: upper,
  }, dark);

local renderBackground(value, defaults, isDark) =
  local merged = defaults + value;
  if std.get(value, 'buttonStyleType', '') == 'geometry' then merged + utils.newGeometryStyle(merged, isDark)
  else value;
local sharedBackground(style, params, isDark) =
  assert 'insets' in params : '必须提供 insets 参数';
  // 动态背景在具体按键上求值，共享节点提供当前设备及方向的默认边距。
  local slot = if std.isFunction(style.background) then {} else style.background;
  { [style.backgroundStyleName]: renderBackground(slot + params, {}, isDark) };
local newAlphabeticButtonBackgroundStyle(isDark=false, params={}) = sharedBackground(alphabeticStyle, params, isDark);
local newSystemButtonBackgroundStyle(isDark=false, params={}) = sharedBackground(systemStyle, params, isDark);
local newColorButtonBackgroundStyle(isDark=false, params={}) = sharedBackground(colorStyle, params, isDark);

local newFloatingKeyboardButton(name, isDark=false, params={}) =
  {
    [name]: utils.newBackgroundStyle(style=floatingKeyboardButtonBackgroundStyleName)
            +
            {
              foregroundStyle: [
                name + 'ForegroundStyleSystemImage',
                name + 'ForegroundStyleText',
              ],
            }
            + utils.extractProperties(
              params,
              [
                'size',
                'action',
              ]
            ),
    [name + 'ForegroundStyleSystemImage']: utils.newSystemImageStyle({
      normalColor: colors.systemButtonForegroundColor,
      highlightColor: colors.systemButtonHighlightedForegroundColor,
      fontSize: fonts.floatingKeyboardButtonImageFontSize,
      center: { y: 0.4 }
    } + params, isDark),
    [name + 'ForegroundStyleText']: utils.newTextStyle({
      normalColor: colors.systemButtonForegroundColor,
      highlightColor: colors.systemButtonHighlightedForegroundColor,
      fontSize: fonts.floatingKeyboardButtonTextFontSize,
      center: { y: 0.7 }
    } + params, isDark),
  };

local newToolbarButtonForegroundStyle(isDark=false, params={}) =
  if settings.preferIcon && std.objectHas(params, 'systemImageName') then
    utils.newSystemImageStyle({
    normalColor: colors.toolbarButtonForegroundColor,
    highlightColor: colors.toolbarButtonHighlightedForegroundColor,
    fontSize: fonts.toolbarButtonImageFontSize,
  } + params, isDark)
  else if std.objectHas(params, 'text') || std.objectHas(params, 'action') then
    utils.newTextStyle({
    normalColor: colors.toolbarButtonForegroundColor,
    highlightColor: colors.toolbarButtonHighlightedForegroundColor,
    fontSize: fonts.toolbarButtonTextFontSize,
  } + params + getKeyboardActionText(params), isDark)
  else
    assert false : 'toolbar button 必须指定 systemImageName、text 或 action 中的一个，当前参数为' + std.toString(params);
    {};

local toolbarSlideButtonsName = 'toolbarSlideButtons';
local newToolbarSlideButtons(buttons, slideButtonsMaxCount, isDark=false, fixedCount=2) =
  assert std.length(buttons) > slideButtonsMaxCount : '滑动按钮数量必须大于 slideButtonsMaxCount';
  {
    [toolbarSlideButtonsName]: {
      type: 'horizontalSymbols',
      size: { width: '%d/%d' % [slideButtonsMaxCount, slideButtonsMaxCount + fixedCount] },
      maxColumns: slideButtonsMaxCount,
      contentRightToLeft: false,
      // backgroundStyle: 'toolbarcollectionCellBackgroundStyle',
      dataSource: 'horizontalSymbolsToolbarButtonsDataSource',
      // 用于定义符号列表中每个符号的样式(仅支持文本)
      cellStyle: 'toolbarCollectionCellStyle',
    },
    horizontalSymbolsToolbarButtonsDataSource:
      [
        {
          label: button.name,
          action: button.params.action,
          styleName: button.name + 'Style',
        } for button in buttons
      ],
    toolbarCollectionCellStyle: utils.newBackgroundStyle(style=keyboardBackgroundStyleName)
      + utils.newForegroundStyle(style=keyboardBackgroundStyleName),
  } +
  std.foldl(
    function(acc, button) acc + {
      [button.name + 'Style']: utils.newForegroundStyle(style=button.name + 'ForegroundStyle'),
      [button.name + 'ForegroundStyle']: newToolbarButtonForegroundStyle(isDark, button.params),
    },
    buttons,
    {}
  );

local newClassifiedCollection(name, isDark=true, isPortrait=true, params={}) = {
    [name]: {
      type: 'classifiedSymbols',
      backgroundStyle: systemButtonBackgroundStyleName,
      cellStyle: 'classifiedSymbolsCellStyle',
    } + params,
    classifiedSymbolsCellStyle: {
      backgroundStyle: 'classifiedSymbolsCellBackgroundStyle',
      foregroundStyle: 'classifiedSymbolsCellForegroundStyle',
    },
    classifiedSymbolsCellBackgroundStyle: utils.newGeometryStyle({
      highlightColor: colors.systemButtonHighlightedBackgroundColor,
      cornerRadius: buttonCornerRadius,
    } + params + {
      insets: {
        top: 0,
        bottom: 0,
        left: 0,
        right: 0,
      }
    }, isDark),
    classifiedSymbolsCellForegroundStyle: utils.newTextStyle({
      normalColor: colors.systemButtonForegroundColor,
      highlightColor: colors.systemButtonHighlightedForegroundColor,
      fontSize: fonts.systemButtonTextFontSize,
    }, isDark),
  };

local newSubClassifiedCollection(name, isDark=true, isPortrait=true, params={}) = {
    [name]: {
      type: 'subClassifiedSymbols',
      backgroundStyle: systemButtonBackgroundStyleName,
      cellStyle: 'subClassifiedSymbolsCellStyle',
      maximumRow: 4,
      maximumColumn: if isPortrait then 5 else 10,
    } + params,
    subClassifiedSymbolsCellStyle: {
      backgroundStyle: 'subClassifiedSymbolsCellBackgroundStyle',
      foregroundStyle: 'subClassifiedSymbolsCellForegroundStyle',
    },
    subClassifiedSymbolsCellBackgroundStyle: utils.newGeometryStyle({
      highlightColor: colors.systemButtonHighlightedBackgroundColor,
      cornerRadius: buttonCornerRadius,
    } + params, isDark),
    subClassifiedSymbolsCellForegroundStyle: utils.newTextStyle({
      normalColor: colors.systemButtonForegroundColor,
      highlightColor: colors.systemButtonHighlightedForegroundColor,
      fontSize: fonts.systemButtonTextFontSize,
    }, isDark),
  };

// 例如：replaceGivenPairs(['a', 'b', 'c'], {'a': 'x', 'b':'y'}) 返回 ['x', 'y', 'c']
local replaceGivenPairs(arr, oldToNewPairs) =
  if std.length(std.objectFields(oldToNewPairs)) == 0 then
    arr
  else
    [if std.isString(item) then std.get(oldToNewPairs, item, item) else item for item in arr];

local hintReferences(prefix, p, baseHint, isDark, showUp, showDown, style) =
  local hint = prefix + 'HintStyle';
  local main = prefix + 'HintForegroundStyle';
  local up = if 'swipeUp' in p then prefix + 'HintSwipeUpForegroundStyle';
  local down = if 'swipeDown' in p then prefix + 'HintSwipeDownForegroundStyle';
  local label(item, slot) = if foregroundKind(item) == null then resolve(slot, item, isDark) else newAlphabeticButtonHintStyle(isDark, utils.excludeProperties(item, ['center']));
  {
    [hint]: baseHint + {
      backgroundStyle: alphabeticHintBackgroundStyleName,
      foregroundStyle: main,
      [if showUp && up != null then 'swipeUpForegroundStyle']: up,
      [if showDown && down != null then 'swipeDownForegroundStyle']: down,
    },
    [main]: label(p, style.foreground),
    [up]: label(p.swipeUp, style.swipeUp),
    [down]: label(p.swipeDown, style.swipeDown),
  };

// 单行菜单和网格共用菜单项的动作与前景样式。
local longPressItemRefs(entries, params, isDark) = {
  [entry.name + 'Style']: {
    action: entry.item.action,
    [if foregroundKind(entry.item) != null then 'foregroundStyle']: entry.name + 'ForegroundStyle',
  }
  for entry in entries
} + {
  [entry.name + 'ForegroundStyle']: newLongPressSymbolsForegroundStyle(isDark, params, entry.item)
  for entry in entries if foregroundKind(entry.item) != null
};

local longPress(name, params, isDark) =
  if !('longPress' in params) then { fields: {}, refs: {} }
  else
    local items = params.longPress;
    assert std.isArray(items) : 'longPress 必须是数组类型';
    local indices = std.range(0, std.length(items) - 1);
    local selected = [i for i in indices if std.get(items[i], 'selected', false) == true];
    local menu = name + 'LongPressSymbolsStyle';
    local entries = [{ name: name + 'LongPressSymbol' + i, item: items[i] } for i in indices];
    {
      fields: { hintSymbolsStyle: menu },
      refs: {
        [menu]: hintStyleSize.hintStyle + {
          insets: { left: 3, right: 3, top: 3, bottom: 3 },
          symbolStyles: [e.name + 'Style' for e in entries],
          selectedIndex: if selected == [] then std.floor(std.length(items) / 2) else selected[0],
          backgroundStyle: longPressSymbolsBackgroundStyleName,
          selectedBackgroundStyle: longPressSymbolsSelectedBackgroundStyleName,
        },
      } + longPressItemRefs(entries, params, isDark),
    };

local longPressGrid(name, params, isDark) =
  if !('longPressGrid' in params) then { fields: {}, refs: {} }
  else
    local grid = params.longPressGrid;
    assert std.isObject(grid) && 'rows' in grid && std.isArray(grid.rows) : 'longPressGrid.rows 必须是二维数组';
    local menu = name + 'LongPressSymbolsGridStyle';
    local cell(item, r, c) =
      if item == null || item == '~' then null
      else
        assert std.isObject(item) && 'action' in item : 'longPressGrid.rows[%d][%d] 必须包含 action' % [r, c];
        { name: name + 'LongPressSymbol%d_%d' % [r, c], item: item };
    local rows = std.mapWithIndex(function(r, row)
      assert std.isArray(row) : 'longPressGrid.rows[%d] 必须是数组' % r;
      std.mapWithIndex(function(c, item) cell(item, r, c), row), grid.rows);
    {
      fields: { hintSymbolsGridStyle: menu },
      refs: {
        [menu]: {
          backgroundStyle: longPressSymbolsBackgroundStyleName,
          selectedBackgroundStyle: longPressSymbolsSelectedBackgroundStyleName,
          symbolRows: [[if e == null then null else e.name + 'Style' for e in row] for row in rows],
        } + utils.extractProperties(grid, [
          'anchor', 'selected', 'size', 'spacing', 'insets', 'offset', 'moveStep', 'moveThreshold',
          'backgroundStyle', 'selectedBackgroundStyle',
        ]),
      } + longPressItemRefs([e for row in rows for e in row if e != null], params, isDark),
    };

local buildButton(name, kind, isDark, params, needHint=false, swipeTextFollowSetting=true, layoutStyle=null, buttonStyle={}) =
  local preset = std.get(presets, kind, baseStyle);
  local selected = if layoutStyle == null then preset else layoutStyle;
  local style = if buttonStyle == {} then selected else std.mergePatch(selected, buttonStyle);
  local sharedBackground = std.get(preset, 'backgroundStyleName', kind + 'ButtonBackgroundStyle');
  local background(slot, p, suffix) =
    local customBackground = std.isFunction(slot) || slot != preset.background;
    local id = if customBackground then name + suffix + 'BackgroundStyle'
               else std.get(p, 'backgroundStyleName', sharedBackground);
    local value = resolve(slot, p, isDark);
    { name: id, refs: {
      [if customBackground then id]:
        renderBackground(value, utils.extractProperty(std.get(self, sharedBackground, {}), 'insets'), isDark),
    } };
  local alphabetic = kind == 'alphabetic';
  local toolbar = kind == 'toolbar';
  local mainName = name + 'ForegroundStyle';
  local direction(key, name, setting, center, defaultPosition) = {
    key: key,
    direction: name,
    disabled: swipeTextFollowSetting && setting == 'disabled',
    show: !self.disabled && (toolbar || (alphabetic && (!swipeTextFollowSetting || center != null))),
    center: if swipeTextFollowSetting then center else swipeTextCenterNameToCenter[defaultPosition],
  };
  local directions = [
    direction('swipeUp', 'Up', settings.swipeUpTextCenter, swipeUpTextCenter, 'top'),
    direction('swipeDown', 'Down', settings.swipeDownTextCenter, swipeDownTextCenter, 'bottom'),
  ];
  local disabledSwipeFields = std.flattenArrays([
    [d.key, d.key + 'Action', d.key + 'ForegroundStyle'] for d in directions if d.disabled
  ]);
  local withoutDisabledSwipes(p) = std.foldl(std.objectRemoveKey, disabledSwipeFields, p);
  local buttonParams = withoutDisabledSwipes(params);
  local visibleSwipes(p) = [d for d in directions if d.show && d.key in p];
  local swipeName(d, suffix='') = generateSwipeForegroundStyleName(name, d.direction, suffix);
  local swipes(p) = { [d.key + 'Action']: p[d.key].action for d in directions if d.key in p && 'action' in p[d.key] };
  local hints(suffix, p, active=style) =
    // 常态气泡提供已配置的滑动文字，状态气泡沿用键帽的显示设置。
    hintReferences(name + suffix, p, withoutDisabledSwipes(std.get(buttonParams, 'hintStyle', {})), isDark,
                   suffix == '' || directions[0].show, suffix == '' || directions[1].show, active);

  // 常态的按键字段与同级样式定义分开收集。
  assert ('foregroundStyleName' in buttonParams) == ('foregroundStyle' in buttonParams) : 'foregroundStyleName 和 foregroundStyle 必须一起提供';
  local layers = std.get(buttonParams, 'foregroundStyleName', [mainName]);
  local foregroundNames = if 'foreground' in buttonStyle && !std.member(layers, mainName) then [mainName] else layers;
  assert std.isArray(foregroundNames) : 'foregroundStyleName 必须是数组';
  local baseBackground = background(style.background, buttonParams, '');
  local bg = baseBackground.name;
  assert toolbar || std.isString(bg) : 'backgroundStyleName 必须是字符串';
  local menu = if toolbar then { fields: {}, refs: {} } else longPress(name, buttonParams, isDark);
  local grid = if toolbar then { fields: {}, refs: {} } else longPressGrid(name, buttonParams, isDark);
  local base = utils.extractProperties(buttonParams, ['size', 'bounds', 'action', 'repeatAction'])
    + {
      [if !toolbar then 'backgroundStyle']: bg,
      foregroundStyle: foregroundNames + (if toolbar then [] else [swipeName(d) for d in visibleSwipes(buttonParams)]),
      [if needHint then 'hintStyle']: name + 'HintStyle',
      [if alphabetic then 'animation']: [buttonAnimationName],
    } + (if toolbar then {} else swipes(buttonParams)) + menu.fields + grid.fields;
  local legacyForeground = std.get(buttonParams, 'foregroundStyle', {});
  local mainForeground = if toolbar then newToolbarButtonForegroundStyle(isDark, buttonParams)
                         else resolveMain(style.foreground, buttonParams, {}, isDark);
  local baseRefs = (if toolbar then {} else std.get(buttonParams, 'backgroundStyle', {})) + {
    [if std.member(foregroundNames, mainName) then mainName]:
      mainForeground,
  } + (if 'foreground' in buttonStyle then std.objectRemoveKey(legacyForeground, mainName) else legacyForeground)
    + (if toolbar then {} else baseBackground.refs)
    + (if needHint then hints('', buttonParams) else {})
    + { [swipeName(d)]: resolve(style[d.key], { center: d.center } + buttonParams[d.key], isDark)
        for d in visibleSwipes(buttonParams) if !toolbar }
    + menu.refs + grid.refs;

  local asLayers(value) = if value == null then [] else if std.isArray(value) then value else [value];
  local displayKeys = ['text', 'systemImageName', 'assetImageName'];
  local inheritDisplay(previous, patch) =
    (if foregroundKind(patch) == null then previous else utils.excludeProperties(previous, displayKeys))
    + patch + getKeyboardActionText(patch);
  local nativeFields = [
    'action', 'repeatAction', 'swipeUpAction', 'swipeDownAction',
    'backgroundStyle', 'foregroundStyle', 'swipeUpForegroundStyle', 'swipeDownForegroundStyle',
    'hintStyle', 'hintSymbolsStyle', 'hintSymbolsGridStyle', 'animation', 'disabled', 'split',
  ];
  local root = {
    node: base, params: buttonParams, style: style,
    main: mainName, mainForeground: mainForeground, upper: false,
    swipes: { [d.key]: swipeName(d) for d in directions },
  };

  // 每个覆盖块只输出自身的改动，生成的样式定义仍放在文件顶层。
  local override(params, parent, suffix, uppercased=false) =
    local p = withoutDisabledSwipes(params);
    local patch = std.get(p, 'style', {});
    local active = std.mergePatch(parent.style, patch);
    local effective = inheritDisplay(parent.params, p);
    local inheritedForeground = asLayers(parent.node.foregroundStyle);
    local hiddenLayers = std.get(p, 'hiddenForegroundLayers', [], inc_hidden=true);
    local foreground = [layer for layer in inheritedForeground if !std.member(hiddenLayers, layer)];
    local autoForeground = !std.objectHas(p, 'foregroundStyle');
    local upper = parent.upper || (alphabetic && uppercased && foregroundKind(p) != null);
    local main = name + suffix + 'ForegroundStyle';
    local rendered =
      if toolbar then newToolbarButtonForegroundStyle(isDark, effective)
      else resolveMain(active.foreground, parent.params, p, isDark, upper=upper);
    local replaceMain = autoForeground && std.member(foreground, parent.main)
      && rendered != parent.mainForeground;
    local swipe(d) =
      local actionKey = d.key + 'Action';
      local previous = std.get(parent.params, d.key, {});
      local shorthand = std.get(p, d.key, {});
      local direct = utils.extractProperty(p, actionKey);
      local action = std.get(direct, actionKey, std.get(shorthand, 'action', null));
      local actionField = { [if actionKey in direct || 'action' in shorthand then actionKey]: action };
      local display = shorthand + { [if actionKey in actionField then 'action']: action };
      local merged = inheritDisplay(previous, display);
      local oldName = parent.swipes[d.key];
      local newName = swipeName(d, suffix);
      local generate = autoForeground && d.show && !toolbar && (d.key in p || d.key in patch)
        && (foregroundKind(merged) != null || d.key in patch)
        && (d.key in p || d.key in parent.params);
      {
        field: actionField,
        params: { [if d.key in p || actionKey in p then d.key]: merged },
        name: if generate then newName else oldName,
        substitutions: { [if generate && std.member(foreground, oldName) then oldName]: newName },
        added: if generate && !std.member(foreground, oldName) then [newName] else [],
        refs: { [if generate then newName]: resolveSwipe(active[d.key], d.center, previous, merged, isDark) },
      };
    local up = swipe(directions[0]);
    local down = swipe(directions[1]);
    local replacements = { [if replaceMain then parent.main]: main } + up.substitutions + down.substitutions;
    local added = up.added + down.added;
    local visualChange = replaceMain || up.refs != {} || down.refs != {};
    local hintParams = effective + up.params + down.params;
    local hasHint = needHint && std.get(parent.node, 'hintStyle', null) != null
      && !std.objectHas(p, 'hintStyle') && visualChange;
    local replaceBackground = !std.objectHas(p, 'backgroundStyle')
      && ('background' in patch || 'backgroundStyleName' in p || (std.isFunction(active.background) && p != {}));
    local bg = background(active.background, hintParams, suffix);
    local fields = up.field + down.field + {
      [if autoForeground && (foreground != inheritedForeground || replacements != {} || added != []) then 'foregroundStyle']:
        replaceGivenPairs(foreground, replacements) + added,
      [if replaceBackground then 'backgroundStyle']: bg.name,
      [if hasHint then 'hintStyle']: name + suffix + 'HintStyle',
    } + utils.extractProperties(p, nativeFields);
    local context = {
      node: parent.node + fields, params: hintParams, style: active, upper: upper,
      main: if replaceMain then main else parent.main,
      mainForeground: if replaceMain then rendered else parent.mainForeground,
      swipes: { swipeUp: up.name, swipeDown: down.name },
    };
    {
      fields: fields,
      refs: { [if replaceMain then main]: rendered } + up.refs + down.refs
            + (if replaceBackground then bg.refs else {})
            + (if hasHint then hints(suffix, hintParams, active) else {}),
      context: context,
    };

  local caseOverrides(p, parent, suffix, useStyleDefaults=false) =
    local child(key, inherited) =
      local args = std.get(p, key, null);
      local patch = std.get(parent.style, key, {});
      if args == null && (!useStyleDefaults || std.objectHas(p, key) || patch == {}) then
        { fields: {}, refs: {}, context: inherited }
      else
        local explicit = if args == null then {} else args;
        override(explicit + { style: std.mergePatch(patch, std.get(explicit, 'style', {})) },
                 inherited, suffix + utils.capitalize(key), uppercased=key == 'uppercased');
    local upper = child('uppercased', parent);
    local locked = child('capsLocked', upper.context);
    local editing = child('preediting', parent);
    {
      fields: {
        [if upper.fields != {} then 'uppercased']: upper.fields,
        [if locked.fields != {} then 'capsLocked']: locked.fields,
        [if editing.fields != {} then 'preediting']: editing.fields,
      },
      refs: upper.refs + locked.refs + editing.refs,
    };

  local baseCases = caseOverrides(buttonParams, root, '', useStyleDefaults=true);
  local entries = std.get(buttonParams, 'states', []);
  local states = [
    local entry = entries[i];
    assert std.isObject(std.get(entry, 'when', null)) : 'states 中的每条规则必须提供 when 对象';
    local suffix = 'State' + i;
    local condition = override(std.objectRemoveKey(entry, 'when'), root, suffix);
    local cases = caseOverrides(entry, condition.context, suffix);
    { fields: { when: entry.when } + condition.fields + cases.fields, refs: condition.refs + cases.refs }
    for i in std.range(0, std.length(entries) - 1)
  ];
  { [name]: base + baseCases.fields + { [if states != [] then 'states']: [s.fields for s in states] } }
  + baseRefs + baseCases.refs + std.foldl(function(acc, state) acc + state.refs, states, {});

local newToolbarButton(name, isDark=false, params={}) =
  buildButton(name, 'toolbar', isDark, params);

local spaceButtonRimeSchemaForegroundStyleName = 'spaceButtonRimeSchemaForegroundStyle';
local newSpaceButtonRimeSchemaForegroundStyle(schemaNameText, isDark=false) =
  {
    [spaceButtonRimeSchemaForegroundStyleName]: utils.newTextStyle({
      text: schemaNameText,
      fontSize: fonts.alternativeTextFontSize,
      center: settings.spaceButtonSchemaNameCenter,
      normalColor: colors.alternativeForegroundColor,
      highlightColor: colors.alternativeHighlightedForegroundColor,
    }, isDark),
  };

local showSchemaName = settings.spaceButtonSchemaNameCenter != null;
local showSchemaNameAtCenter = utils.normalizeCenter(settings.spaceButtonSchemaNameCenter) == utils.normalizeCenter({}); // 特殊处理显示在中间的，直接将其显示在空格文本上，不用额外增加一个前景样式
local needCornerSchemaName = showSchemaName && !showSchemaNameAtCenter;

local spaceButtonForegroundStyleName = 'spaceButtonForegroundStyle';
local spaceButtonForegroundStyle = [
  spaceButtonForegroundStyleName,
]
+ (
  if needCornerSchemaName then [
    spaceButtonRimeSchemaForegroundStyleName,
  ]
  else []
  );

local newSpaceButtonForegroundStyle(params, schemaNameText, isDark=false) =
  std.mergePatch(params,
    if needCornerSchemaName then {
      foregroundStyleName: spaceButtonForegroundStyle,

      foregroundStyle: newSpaceButtonRimeSchemaForegroundStyle(schemaNameText, isDark),
    }
    else if showSchemaName then {
      text: schemaNameText,
      systemImageName: null,
      fontSize: fonts.systemButtonTextFontSize,
    }
    else {})
  + (if needCornerSchemaName && std.isObject(std.get(params, 'preediting', null)) then {
    preediting+: { hiddenForegroundLayers:: [spaceButtonRimeSchemaForegroundStyleName] },
  } else {});


local rowStyle(kind) = presets[kind] + {
  renderButton(name, isDark, params, needHint, swipeTextFollowSetting, buttonStyle)::
    buildButton(name, kind, isDark, params,
      needHint=kind == 'alphabetic' && needHint,
      swipeTextFollowSetting=swipeTextFollowSetting,
      layoutStyle=self,
      buttonStyle=buttonStyle),
};

{
  baseStyle: baseStyle,
  alphabeticStyle: rowStyle('alphabetic'),
  systemStyle: rowStyle('system'),
  colorStyle: rowStyle('color'),
  floatingStyle: {
    renderButton(name, isDark, params, needHint, swipeTextFollowSetting, buttonStyle)::
      newFloatingKeyboardButton(name, isDark, params),
  },
  buildButton: buildButton,
  getKeyboardActionText: getKeyboardActionText,
  keyboardBackgroundStyleName: keyboardBackgroundStyleName,
  newKeyboardBackgroundStyle: newKeyboardBackgroundStyle,

  floatingKeyboardButtonBackgroundStyleName: floatingKeyboardButtonBackgroundStyleName,
  newFloatingKeyboardButtonBackgroundStyle: newFloatingKeyboardButtonBackgroundStyle,

  buttonAnimationName: buttonAnimationName,
  newButtonAnimation: newButtonAnimation,

  alphabeticButtonBackgroundStyleName: alphabeticButtonBackgroundStyleName,
  newAlphabeticButtonBackgroundStyle: newAlphabeticButtonBackgroundStyle,

  newAlphabeticButtonForegroundStyle: newAlphabeticButtonForegroundStyle,

  newAlphabeticButtonAlternativeForegroundStyle: newAlphabeticButtonAlternativeForegroundStyle,
  newAlphabeticButtonUppercaseForegroundStyle: newAlphabeticButtonUppercaseForegroundStyle,

  hintStyleSize: hintStyleSize,
  textCenterWhenShowSwipeText: textCenterWhenShowSwipeText,
  alphabeticHintBackgroundStyleName: alphabeticHintBackgroundStyleName,
  newAlphabeticHintBackgroundStyle: newAlphabeticHintBackgroundStyle,

  newAlphabeticButtonHintStyle: newAlphabeticButtonHintStyle,
  newLongPressSymbolsBackgroundStyle: newLongPressSymbolsBackgroundStyle,
  newLongPressSymbolsSelectedBackgroundStyle: newLongPressSymbolsSelectedBackgroundStyle,

  systemButtonBackgroundStyleName: systemButtonBackgroundStyleName,
  newSystemButtonBackgroundStyle: newSystemButtonBackgroundStyle,

  newColorButtonBackgroundStyle: newColorButtonBackgroundStyle,

  newFloatingKeyboardButton: newFloatingKeyboardButton,
  toolbarSlideButtonsName: toolbarSlideButtonsName,
  newToolbarSlideButtons: newToolbarSlideButtons,
  newToolbarButton: newToolbarButton,

  newSystemButtonForegroundStyle: newSystemButtonForegroundStyle,

  spaceButtonForegroundStyle: spaceButtonForegroundStyle,
  newSpaceButtonForegroundStyle: newSpaceButtonForegroundStyle,

  newClassifiedCollection: newClassifiedCollection,
  newSubClassifiedCollection: newSubClassifiedCollection,

}
