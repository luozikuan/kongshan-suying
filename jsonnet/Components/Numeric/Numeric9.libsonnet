local keyboardLayoutBuilder = import '../../Styles/KeyboardLayout.libsonnet';
local numeric9Buttons = import '../../Buttons/LayoutNumeric.libsonnet';
local commonButtons = import '../../Buttons/Common.libsonnet';
local fonts = import '../../Constants/Fonts.libsonnet';
local basicStyle = import '../../Styles/BasicStyle.libsonnet';
local preedit = import '../Preedit.libsonnet';
local toolbar = import '../Toolbar.libsonnet';
local utils = import '../../Utils/Utils.libsonnet';
local settings = import '../../Settings.libsonnet';

local numberCell(button) = {
  Cell: button {
    params: { fontSize: fonts.numericButtonTextFontSize } + button.params
      + (if utils.numericActionNeedSymbol(settings.keyboardLayout) then {
        action: utils.replaceCharacterToSymbolRecursive(button.params.action),
        preediting: { action: button.params.action },
      } else {}),
  },
  style: basicStyle.alphabeticStyle,
  extraParam: { needHint: false },
};

// 窄 VStack 宽度样式
local narrowVStackStyle = {
  local this = self,
  name: 'narrowVStackStyle',
  style: {
    [this.name]: {
      size: {
        width: { percentage: 0.18 },
      },
    },
  },
};

// 半宽 VStack 宽度样式，横屏时一半显示数字，一半显示符号
local halfVStackStyle = {
  local this = self,
  name: 'halfVStackStyle',
  style: {
    [this.name]: {
      size: {
        width: { percentage: 0.48 },
      },
    },
  },
};

// 9 键布局
local numericLayout = {
  keyboardLayout: [
    {
      VStack: {
        style: narrowVStackStyle.name,
        subviews: [
          { Cell: numeric9Buttons.numericSymbolsCollection.name, },
          {
            Cell: commonButtons.gotoPrimaryKeyboardButton { params+: { size: { height: '1/4' } } },
            style: basicStyle.colorStyle,
          },
        ],
      },
    },
    {
      VStack: {
        subviews: [
          numberCell(numeric9Buttons.oneButton),
          numberCell(numeric9Buttons.fourButton),
          numberCell(numeric9Buttons.sevenButton),
          { Cell: numeric9Buttons.numericSpaceButton, style: basicStyle.systemStyle },
        ],
      },
    },
    {
      VStack: {
        subviews: [
          numberCell(numeric9Buttons.twoButton),
          numberCell(numeric9Buttons.fiveButton),
          numberCell(numeric9Buttons.eightButton),
          numberCell(numeric9Buttons.zeroButton),
        ],
      },
    },
    {
      VStack: {
        subviews: [
          numberCell(numeric9Buttons.threeButton),
          numberCell(numeric9Buttons.sixButton),
          numberCell(numeric9Buttons.nineButton),
          { Cell: numeric9Buttons.dotButton, style: basicStyle.systemStyle },
        ],
      },
    },
    {
      VStack: {
        style: narrowVStackStyle.name,
        subviews: [
          { Cell: commonButtons.backspaceButton, style: basicStyle.systemStyle },
          { Cell: numeric9Buttons.numericEqualButton, style: basicStyle.systemStyle },
          { Cell: numeric9Buttons.numericColonButton, style: basicStyle.systemStyle },
          { Cell: commonButtons.enterButton, style: basicStyle.systemStyle },
        ],
      },
    },
  ],
};

local totalKeyboardLayout(isPortrait=false) =
  if isPortrait then
    numericLayout
  else {
    local numberPart = {
        VStack: {
          style: halfVStackStyle.name,
          subviews: numericLayout.keyboardLayout,
        }
      },
    local symbolPart = {
        VStack: {
          style: halfVStackStyle.name,
          subviews: [
            { Cell: numeric9Buttons.numericCategorySymbolCollection.name, },
          ],
        }
      },
    keyboardLayout: if settings.keyboardLayout=='9' then
      [
        symbolPart,
        { VStack: {} }, // 中间留白
        numberPart,
      ]
    else
      [
        numberPart,
        { VStack: {} }, // 中间留白
        symbolPart,
      ],
  };


local newKeyLayout(isDark=false, isPad=false, isPortrait=false, extraParams={}) =
  local keyboardHeightVar = commonButtons.keyboardHeight(isPad);
  {
    keyboardHeight: if isPortrait then keyboardHeightVar.portrait else keyboardHeightVar.landscape,
    keyboardStyle: utils.newBackgroundStyle(style=basicStyle.keyboardBackgroundStyleName),
  }

  + {
    [numeric9Buttons.numericSymbolsCollection.name]:
      utils.newBackgroundStyle(style=basicStyle.systemButtonBackgroundStyleName)
      + numeric9Buttons.numericSymbolsCollection.params + extraParams,

    [if !isPortrait then numeric9Buttons.numericCategorySymbolCollection.name]:
      utils.newBackgroundStyle(style=basicStyle.systemButtonBackgroundStyleName)
      + numeric9Buttons.numericCategorySymbolCollection.params + extraParams,
  }
  + keyboardLayoutBuilder.newStackedLayout(totalKeyboardLayout(isPortrait).keyboardLayout, isDark);

local backgroundInsets(isPad=false) = if !isPad then
{
  portrait: { top: 3, left: 4, bottom: 3, right: 4 },
  landscape: { top: 3, left: 3, bottom: 3, right: 3 },
}
else
{
  portrait: { top: 3, left: 3, bottom: 3, right: 3 },
  landscape: { top: 4, left: 6, bottom: 4, right: 6 },
};

{
  new(isDark, isPad, isPortrait):
    local backgroundInsetsVar = backgroundInsets(isPad);
    local insets = if isPortrait then backgroundInsetsVar.portrait else backgroundInsetsVar.landscape;

    local extraParams = {
      insets: insets,
    };

    preedit.new(isDark)
    + toolbar.new(isDark, isPad, isPortrait, 'numeric')
    + (
      if !isPortrait then halfVStackStyle.style else {}
    )
    + narrowVStackStyle.style
    + basicStyle.newKeyboardBackgroundStyle(isDark)
    + basicStyle.newAlphabeticButtonBackgroundStyle(isDark, extraParams)
    + basicStyle.newSystemButtonBackgroundStyle(isDark, extraParams)
    + basicStyle.newColorButtonBackgroundStyle(isDark, extraParams)
    + basicStyle.newAlphabeticHintBackgroundStyle(isDark, { cornerRadius: 10 })
    + basicStyle.newLongPressSymbolsBackgroundStyle(isDark, extraParams)
    + basicStyle.newLongPressSymbolsSelectedBackgroundStyle(isDark, extraParams)
    + basicStyle.newButtonAnimation()
    + newKeyLayout(isDark, isPad, isPortrait, extraParams)
    // Notifications
}
