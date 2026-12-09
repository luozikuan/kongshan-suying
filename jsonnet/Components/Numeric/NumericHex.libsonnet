local keyboardLayoutBuilder = import '../../Styles/KeyboardLayout.libsonnet';
local numericButtons = import '../../Buttons/LayoutNumeric.libsonnet';
local commonButtons = import '../../Buttons/Common.libsonnet';
local fonts = import '../../Constants/Fonts.libsonnet';
local basicStyle = import '../../Styles/BasicStyle.libsonnet';
local preedit = import '../Preedit.libsonnet';
local toolbar = import '../Toolbar.libsonnet';
local utils = import '../../Utils/Utils.libsonnet';
local settings = import '../../Settings.libsonnet';

local numberCell(button) = {
  Cell: button {
    params: { fontSize: fonts.numericButtonTextFontSize } + button.params + basicStyle.hintStyleSize
      + (if utils.numericActionNeedSymbol(settings.keyboardLayout) then {
        action: utils.replaceCharacterToSymbolRecursive(button.params.action),
        preediting: { action: button.params.action },
      } else {}),
  },
  style: basicStyle.alphabeticStyle,
  extraParam: { needHint: false },
};

local portraitNormalButtonSize = {
  size: { width: '112.5/1125' },
};

local keyboardLayout = {
  keyboardLayout: [
    {
      VStack: {
        subviews: [
          { Cell: numericButtons.numericSymbolsCollection.name, },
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
          numberCell(numericButtons.oneButton),
          numberCell(numericButtons.fourButton),
          numberCell(numericButtons.sevenButton),
          { Cell: numericButtons.numericSpaceButton, style: basicStyle.systemStyle },
        ],
      },
    },
    {
      VStack: {
        subviews: [
          numberCell(numericButtons.twoButton),
          numberCell(numericButtons.fiveButton),
          numberCell(numericButtons.eightButton),
          numberCell(numericButtons.zeroButton),
        ],
      },
    },
    {
      VStack: {
        subviews: [
          numberCell(numericButtons.threeButton),
          numberCell(numericButtons.sixButton),
          numberCell(numericButtons.nineButton),
          { Cell: numericButtons.dotButton, style: basicStyle.systemStyle },
        ],
      },
    },
    {
      VStack: {
        subviews: [
          numberCell(numericButtons.aHexButton),
          numberCell(numericButtons.cHexButton),
          numberCell(numericButtons.eHexButton),
          { Cell: numericButtons.backSlashHexButton, style: basicStyle.systemStyle },
        ],
      },
    },
    {
      VStack: {
        subviews: [
          numberCell(numericButtons.bHexButton),
          numberCell(numericButtons.dHexButton),
          numberCell(numericButtons.fHexButton),
          { Cell: numericButtons.xHexButton, style: basicStyle.systemStyle },
        ],
      },
    },
    {
      VStack: {
        subviews: [
          { Cell: commonButtons.backspaceButton, style: basicStyle.systemStyle },
          { Cell: numericButtons.numericEqualButton, style: basicStyle.systemStyle },
          { Cell: numericButtons.numericColonButton, style: basicStyle.systemStyle },
          { Cell: commonButtons.enterButton, style: basicStyle.systemStyle },
        ],
      },
    },
  ],
};

local newKeyLayout(isDark=false, isPad=false, isPortrait=false, extraParams={}) =
  {
    local keyboardHeightVar = commonButtons.keyboardHeight(isPad),

    keyboardHeight: if isPortrait then keyboardHeightVar.portrait else keyboardHeightVar.landscape,
    keyboardStyle: utils.newBackgroundStyle(style=basicStyle.keyboardBackgroundStyleName),
  }

  + {
    [numericButtons.numericSymbolsCollection.name]:
      utils.newBackgroundStyle(style=basicStyle.systemButtonBackgroundStyleName)
      + numericButtons.numericSymbolsCollection.params + extraParams,
  }
  + keyboardLayoutBuilder.newStackedLayout(keyboardLayout.keyboardLayout, isDark);

local backgroundInsets(isPad=false) = if !isPad then
{
  portrait: { top: 3, left: 3, bottom: 3, right: 3 },
  landscape: { top: 2, left: 3, bottom: 2, right: 3 },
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
