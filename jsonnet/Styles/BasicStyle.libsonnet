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
  local appearance = params + (if overrideKind != null then override else {});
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
               else if std.get(p, 'rimeEvent', false) then newAlphabeticButtonForegroundStyle
               else factory;
  make(std.get(p, 'isDark', false), std.get(p, 'baseParams', p), std.get(p, 'overrideParams', {}));
local defaultSwipe(p) = newAlphabeticButtonAlternativeForegroundStyle(std.get(p, 'isDark', false), std.get(p, 'swipeDisplay', p));
local baseStyle = {
  kind: 'alphabetic',
  foreground: defaultMain(newAlphabeticButtonForegroundStyle),
  background: geometry(colors.standardButtonBackgroundColor, colors.standardButtonHighlightedBackgroundColor),
  swipeUp: defaultSwipe, swipeDown: defaultSwipe,
  uppercased: {}, capsLocked: {},
};
local alphabeticStyle = baseStyle;
local systemStyle = std.mergePatch(baseStyle, {
  kind: 'system', foreground: defaultMain(newSystemButtonForegroundStyle),
  background: { normalColor: colors.systemButtonBackgroundColor, highlightColor: colors.systemButtonHighlightedBackgroundColor },
});
local colorStyle = std.mergePatch(baseStyle, {
  kind: 'color', foreground: defaultMain(newColorButtonForegroundStyle),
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
local resolveMain(slot, params, override, dark, upper=false, rime=false) =
  resolve(slot, (params + override) {
    baseParams:: params, overrideParams:: override, uppercaseFont:: upper, rimeEvent:: rime,
  }, dark);

local renderBackground(value, defaults, isDark) =
  local merged = defaults + value;
  if std.get(value, 'buttonStyleType', '') == 'geometry' then merged + utils.newGeometryStyle(merged, isDark)
  else value;
local sharedBackground(style, params, isDark) =
  assert 'insets' in params : '必须提供 insets 参数';
  // 动态背景在具体按键上求值，共享节点提供当前设备及方向的默认边距。
  local slot = if std.isFunction(style.background) then {} else style.background;
  { [style.kind + 'ButtonBackgroundStyle']: renderBackground(slot + params, {}, isDark) };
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

local buildCaseOverride(name, state, button, baseParams, isDark, showUp, showDown, style, hasCustomStyle, background) =
  local patch = std.mergePatch(style[state], std.get(std.get(baseParams, state, {}), 'style', {}));
  if !(state in baseParams) && patch == {} then { fields: {}, refs: {} }
  else
    local params = std.get(baseParams, state, {});
    local effective = baseParams + params;
    local active = std.mergePatch(style, patch);
    local suffix = utils.capitalize(state);
    local inheritedForeground = std.get(std.get(button, 'uppercased', {}), 'foregroundStyle', button.foregroundStyle);
    local foreground =
      if inheritedForeground == null then []
      else if std.isArray(inheritedForeground) then inheritedForeground
      else [inheritedForeground];
    local inheritedStyleName(baseName, uppercasedName) =
      if state == 'capsLocked' && std.member(foreground, uppercasedName) then uppercasedName else baseName;
    local mainStyleName = name + suffix + 'ForegroundStyle';
    local previousMainStyle = inheritedStyleName(name + 'ForegroundStyle', name + 'UppercasedForegroundStyle');
    local hasDisplayContent(p) = foregroundKind(p) != null;
    local useGeneratedForeground = !std.objectHas(params, 'foregroundStyle');
    local stateMain = resolveMain(active.foreground, baseParams, params, isDark,
                                  upper=state == 'uppercased' && style.kind == 'alphabetic');
    local changedByParams = hasCustomStyle && state in baseParams &&
      resolveMain(active.foreground, baseParams, params, isDark) != resolveMain(active.foreground, baseParams, {}, isDark);
    local replaceMain = useGeneratedForeground && std.member(foreground, previousMainStyle)
                        && (hasDisplayContent(params) || 'foreground' in patch || changedByParams);
    local swipeOverrides(showText, direction, center) =
      local key = 'swipe' + direction;
      local swipe = std.get(params, key, {});
      local actionKey = key + 'Action';
      local shorthandAction = utils.extractProperty(swipe, 'action');
      local displayParams = swipe + (
        if std.objectHas(params, actionKey) then { action: params[actionKey] } else {}
      );
      local styleName = generateSwipeForegroundStyleName(name, direction, suffix);
      local previousStyle = inheritedStyleName(
        generateSwipeForegroundStyleName(name, direction),
        generateSwipeForegroundStyleName(name, direction, 'Uppercased')
      );
      local hasPreviousStyle = std.member(foreground, previousStyle);
      local generateHint = useGeneratedForeground && showText && (key in params || (key in patch && key in baseParams))
        && !std.objectHas(params, key + 'ForegroundStyle') && (hasDisplayContent(displayParams) || key in patch || (hasCustomStyle && foregroundKind(std.get(baseParams, key, {})) != null));
      {
        fields: { [if std.objectHas(shorthandAction, 'action') then actionKey]: shorthandAction.action },
        replacements: { [if generateHint && hasPreviousStyle then previousStyle]: styleName },
        addedStyles: if generateHint && !hasPreviousStyle then [styleName] else [],
        references: {
          [if generateHint then styleName]:
            resolveSwipe(active[key], center, std.get(baseParams, key, {}), displayParams, isDark),
        },
      };
    local up = swipeOverrides(showUp, 'Up', swipeUpTextCenter);
    local down = swipeOverrides(showDown, 'Down', swipeDownTextCenter);
    local replacements = { [if replaceMain then previousMainStyle]: mainStyleName } + up.replacements + down.replacements;
    local addedStyles = up.addedStyles + down.addedStyles;
    local bg = background(active.background, effective, suffix);
    local replaceBackground = 'background' in patch || std.isFunction(active.background);
    local overrides =
      up.fields + down.fields
      + {
        [if replacements != {} || addedStyles != [] then 'foregroundStyle']:
          replaceGivenPairs(foreground, replacements) + addedStyles,
      }
      + utils.extractProperties(params, [
        'action', 'repeatAction', 'swipeUpAction', 'swipeDownAction',
        'backgroundStyle', 'foregroundStyle', 'swipeUpForegroundStyle', 'swipeDownForegroundStyle',
        'hintStyle', 'hintSymbolsStyle', 'hintSymbolsGridStyle', 'animation',
      ]);
    {
      fields: { [if overrides != {} || replaceBackground then state]:
        overrides + { [if replaceBackground then 'backgroundStyle']: bg.name } },
      refs: {
        [if replaceMain then mainStyleName]: stateMain,
      } + up.references + down.references + (if replaceBackground then bg.refs else {}),
    };

// 每条规则描述一个独立通知；数组的顺序就是最终的注册顺序。
local eventRules(params) =
  local rule(suffix, p, match) = { suffix: suffix, params: p, match: match };
  local indexed(key, suffix, match) =
    local entries = std.get(params, key, []);
    assert std.isArray(entries) : key + ' 必须是数组';
    [rule(suffix + i, entries[i], match(entries[i])) for i in std.range(0, std.length(entries) - 1)];
  (if 'whenPreeditChanged' in params then
     [rule('PreeditChanged', params.whenPreeditChanged, { notificationType: 'preeditChanged' })]
   else [])
  + indexed('whenKeyboardAction', 'KeyboardAction', function(p)
      { notificationType: 'keyboardAction' }
      + utils.extractProperties(p, ['lockedNotificationMatchState', 'notificationKeyboardAction']))
  + indexed('whenReturnKeyChanged', 'ReturnKeyType', function(p)
      assert 'returnKeyType' in p : '必须提供 returnKeyType';
      { notificationType: 'returnKeyType', returnKeyType: if std.isArray(p.returnKeyType) then p.returnKeyType else [p.returnKeyType] })
  + (if 'whenRimeOptionChanged' in params then
       local p = params.whenRimeOptionChanged;
       assert 'optionName' in p && 'optionValue' in p && std.isBoolean(p.optionValue) : '必须提供 optionName 和布尔值 optionValue';
       [rule(p.optionName + (if p.optionValue then 'On' else 'Off'), p, {
         notificationType: 'rime', rimeNotificationType: 'optionChanged',
         rimeOptionName: p.optionName, rimeOptionValue: p.optionValue,
       })]
     else [])
  + (if 'whenRimeSchemaChanged' in params then
       local p = params.whenRimeSchemaChanged;
       assert 'rimeSchemaID' in p || 'rimeSchemaName' in p : '必须提供 rimeSchemaID 或 rimeSchemaName';
       [rule('RimeSchemaChangedTo' + (if 'rimeSchemaID' in p then p.rimeSchemaID else p.rimeSchemaName), p,
         { notificationType: 'rime', rimeNotificationType: 'schemaChanged' }
         + utils.extractProperties(p, ['rimeSchemaID', 'rimeSchemaName']))]
     else []);

local buildButton(name, kind, isDark, params, needHint=false, swipeTextFollowSetting=true, layoutStyle=null, buttonStyle={}) =
  local preset = std.get(presets, kind, baseStyle);
  local selected = if layoutStyle == null then preset else layoutStyle;
  local style = if buttonStyle == {} then selected else std.mergePatch(selected, buttonStyle);
  local custom = layoutStyle != null || buttonStyle != {};
  local sharedBackground = kind + 'ButtonBackgroundStyle';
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
  local showUp = toolbar || (alphabetic && (!swipeTextFollowSetting || swipeUpTextCenter != null));
  local showDown = toolbar || (alphabetic && (!swipeTextFollowSetting || swipeDownTextCenter != null));
  local directions = [
    { key: 'swipeUp', direction: 'Up', show: showUp, center: swipeUpTextCenter },
    { key: 'swipeDown', direction: 'Down', show: showDown, center: swipeDownTextCenter },
  ];
  local visibleSwipes(p) = [d for d in directions if d.show && d.key in p];
  local swipeName(d, suffix='') = generateSwipeForegroundStyleName(name, d.direction, suffix);
  local swipes(p) = { [d.key + 'Action']: p[d.key].action for d in directions if d.key in p && 'action' in p[d.key] };
  local hints(suffix, p, active=style) =
    // 常态气泡始终提供已配置的滑动文字；通知气泡沿用键帽的显示设置。
    hintReferences(name + suffix, p, std.get(params, 'hintStyle', {}), isDark,
                   suffix == '' || showUp, suffix == '' || showDown, active);

  // 常态的按键字段与同级样式定义分开收集。
  assert ('foregroundStyleName' in params) == ('foregroundStyle' in params) : 'foregroundStyleName 和 foregroundStyle 必须一起提供';
  local layers = std.get(params, 'foregroundStyleName', [mainName]);
  local foregroundNames = if 'foreground' in buttonStyle && !std.member(layers, mainName) then [mainName] else layers;
  assert std.isArray(foregroundNames) : 'foregroundStyleName 必须是数组';
  local baseBackground = background(style.background, params, '');
  local bg = baseBackground.name;
  assert toolbar || std.isString(bg) : 'backgroundStyleName 必须是字符串';
  local menu = if toolbar then { fields: {}, refs: {} } else longPress(name, params, isDark);
  local grid = if toolbar then { fields: {}, refs: {} } else longPressGrid(name, params, isDark);
  local base = utils.extractProperties(params, ['size', 'bounds', 'action', 'repeatAction', 'notification'])
    + {
      [if !toolbar then 'backgroundStyle']: bg,
      foregroundStyle: foregroundNames + (if toolbar then [] else [swipeName(d) for d in visibleSwipes(params)]),
      [if needHint then 'hintStyle']: name + 'HintStyle',
      [if alphabetic then 'animation']: [buttonAnimationName],
    } + (if toolbar then {} else swipes(params)) + menu.fields + grid.fields;
  local legacyForeground = std.get(params, 'foregroundStyle', {});
  local baseRefs = (if toolbar then {} else std.get(params, 'backgroundStyle', {})) + {
    [if std.member(foregroundNames, mainName) then mainName]:
      if toolbar then newToolbarButtonForegroundStyle(isDark, params) else resolveMain(style.foreground, params, {}, isDark),
  } + (if 'foreground' in buttonStyle then std.objectRemoveKey(legacyForeground, mainName) else legacyForeground)
    + (if toolbar then {} else baseBackground.refs)
    + (if needHint then hints('', params) else {})
    + { [swipeName(d)]: resolve(style[d.key], { center: d.center } + params[d.key], isDark)
        for d in visibleSwipes(params) if !toolbar }
    + menu.refs + grid.refs;

  // 锁定态的前景层可以继承大写态已经替换的图层。
  local caseState(state, inherited) =
    if toolbar then { fields: {}, refs: {} }
    else buildCaseOverride(name, state, inherited, params, isDark, showUp, showDown, style, custom, background);
  local upper = caseState('uppercased', base);
  local locked = caseState('capsLocked', base + upper.fields);

  // 事件独立编译；Rime 选项额外提供按键首次显示时的条件前景。
  local notification(rule) =
    local p = rule.params;
    local suffix = rule.suffix;
    local patch = std.get(p, 'style', {});
    local eventStyle = std.mergePatch(style, patch);
    local replaceBackground = 'background' in patch || std.isFunction(eventStyle.background);
    local eventParams = params + p;
    local eventBg = background(eventStyle.background, eventParams, suffix);
    local eventName = name + suffix + 'Notification';
    local eventMain = name + suffix + 'ForegroundStyle';
    local match = rule.match;
    local rime = match.notificationType == 'rime';
    local option = rime && match.rimeNotificationType == 'optionChanged';
    local visible = [d for d in directions if d.show && (d.key in p || (d.key in patch && d.key in params))];
    local replacements = { [mainName]: eventMain } + { [swipeName(d)]: swipeName(d, suffix) for d in visible };
    local inherited = base.foregroundStyle;
    local layers =
      if match.notificationType == 'keyboardAction' then
        replaceGivenPairs(if inherited == [] || std.isString(inherited[0]) then inherited else inherited[0].styleName, replacements)
      else if rime then replaceGivenPairs(inherited, replacements)
      else (if custom || 'style' in p then replaceGivenPairs(foregroundNames, replacements) else [eventMain]) + [swipeName(d, suffix) for d in visible];
    {
      name: eventName,
      fields: if option then {
        foregroundStyle: [
          { styleName: inherited, conditionKey: 'rime$' + p.optionName, conditionValue: !p.optionValue },
          { styleName: layers, conditionKey: 'rime$' + p.optionName, conditionValue: p.optionValue },
        ],
      } else {},
      refs: {
        [eventName]: match + std.prune({
          backgroundStyle: if replaceBackground then eventBg.name
                           else std.get(p, 'backgroundStyle', std.get(base, 'backgroundStyle', null)),
          foregroundStyle: layers,
        })
          + std.prune(swipes(p)) + utils.extractProperty(p, 'action') + utils.extractProperty(params, 'bounds')
          + { [if needHint then 'hintStyle']: name + suffix + 'HintStyle' },
        [eventMain]: if toolbar && !rime then foreground(foregroundDefaults(
          colors.toolbarButtonForegroundColor, colors.toolbarButtonHighlightedForegroundColor,
          fonts.toolbarButtonTextFontSize, fonts.toolbarButtonImageFontSize), isDark, params, p)
          else resolveMain(eventStyle.foreground, params, p, isDark, rime=rime),
      } + (if replaceBackground then eventBg.refs else {})
        + { [swipeName(d, suffix)]: resolveSwipe(eventStyle[d.key], d.center, std.get(params, d.key, {}), std.get(p, d.key, {}), isDark)
            for d in visible }
        + (if needHint then hints(suffix, eventParams, eventStyle) else {}),
    };
  local events = [notification(rule) for rule in eventRules(params)];
  local button = base + upper.fields + locked.fields
    + std.foldl(function(fields, event) fields + event.fields, events, {})
    + { [if events != [] then 'notification']: std.get(base, 'notification', []) + [e.name for e in events] };
  { [name]: button } + baseRefs + upper.refs + locked.refs
    + std.foldl(function(refs, event) refs + event.refs, events, {});

local newToolbarButton(name, isDark=false, params={}) =
  buildButton(name, 'toolbar', isDark, params);

local newAlphabeticButton(name, isDark=false, params={}, needHint=true, swipeTextFollowSetting=true, style={}) =
  buildButton(name, 'alphabetic', isDark, params, needHint, swipeTextFollowSetting, buttonStyle=style);

local newSystemButton(name, isDark=false, params={}, style={}) =
  buildButton(name, 'system', isDark, params, buttonStyle=style);

local newColorButton(name, isDark=false, params={}, style={}) =
  buildButton(name, 'color', isDark, params, buttonStyle=style);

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

      foregroundStyle: {
        [spaceButtonRimeSchemaForegroundStyleName]: utils.newTextStyle({
          text: schemaNameText,
          fontSize: fonts.alternativeTextFontSize,
          center: settings.spaceButtonSchemaNameCenter,
          normalColor: colors.alternativeForegroundColor,
          highlightColor: colors.alternativeHighlightedForegroundColor,
        }, isDark),
      },
    }
    else if showSchemaName then {
      text: schemaNameText,
      systemImageName: null,
      fontSize: fonts.systemButtonTextFontSize,
    }
    else {});

local rimeSchemaChangedNotification =
  {
    [if settings.spaceButtonSchemaNameCenter != null then 'rimeSchemaChangedNotification']: {
      notificationType: 'rime',
      rimeNotificationType: 'schemaChanged',
      backgroundStyle: alphabeticButtonBackgroundStyleName,
      foregroundStyle: spaceButtonForegroundStyle,
    },
  };

{
  baseStyle: baseStyle,
  alphabeticStyle: alphabeticStyle,
  systemStyle: systemStyle,
  colorStyle: colorStyle,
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

  newAlphabeticButton: newAlphabeticButton,
  newSystemButton: newSystemButton,
  newColorButton: newColorButton,

  newSystemButtonForegroundStyle: newSystemButtonForegroundStyle,

  spaceButtonForegroundStyle: spaceButtonForegroundStyle,
  newSpaceButtonForegroundStyle: newSpaceButtonForegroundStyle,

  newClassifiedCollection: newClassifiedCollection,
  newSubClassifiedCollection: newSubClassifiedCollection,

  // notification
  rimeSchemaChangedNotification: rimeSchemaChangedNotification,
}
