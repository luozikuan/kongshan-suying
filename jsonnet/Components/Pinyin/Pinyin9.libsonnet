local keyboardLayoutBuilder = import '../../Styles/KeyboardLayout.libsonnet';
local fonts = import '../../Constants/Fonts.libsonnet';
local pinyin9Buttons = import '../../Buttons/Layout9.libsonnet';
local commonButtons = import '../../Buttons/Common.libsonnet';
local settings = import '../../Settings.libsonnet';
local basicStyle = import '../../Styles/BasicStyle.libsonnet';
local preedit = import '../Preedit.libsonnet';
local toolbar = import '../Toolbar.libsonnet';
local utils = import '../../Utils/Utils.libsonnet';


local cursorOrGlobeButton =
  if settings.showGlobeButton then
    commonButtons.iOSNextKeyboardButton
  else
    pinyin9Buttons.cursorRightButton;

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

// 半宽 VStack 宽度样式，横屏时一半显示拼音输入，一半显示候选字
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

local t9Cell(button) = {
  Cell: button {
    params: basicStyle.textCenterWhenShowSwipeText + {
      fontSize: fonts.t9ButtonTextFontSize,
    } + button.params + (if settings.uppercaseForChinese then {
      text: std.asciiUpper(button.params.text),
    } else {}),
  },
  style: basicStyle.alphabeticStyle,
  extraParam: { needHint: false },
};

// 9 键布局
local t9KeyboardLayout(isDark) = {
  keyboardLayout: [
    {
      VStack: {
        style: narrowVStackStyle.name,
        subviews: [
          { Cell: pinyin9Buttons.t9SymbolsCollection.name, },
          {
            Cell: commonButtons.numericButton {
              params: { size: { height: '1/4' } } + super.params,
            },
            style: basicStyle.systemStyle,
          },
        ],
      },
    },
    {
      VStack: {
        subviews: [
          {
            HStack: {
              subviews: [
                t9Cell(pinyin9Buttons.t9OneButton),
                t9Cell(pinyin9Buttons.t9TwoButton),
                t9Cell(pinyin9Buttons.t9ThreeButton),
              ],
            },
          },
          {
            HStack: {
              subviews: [
                t9Cell(pinyin9Buttons.t9FourButton),
                t9Cell(pinyin9Buttons.t9FiveButton),
                t9Cell(pinyin9Buttons.t9SixButton),
              ],
            },
          },
          {
            HStack: {
              subviews: [
                t9Cell(pinyin9Buttons.t9SevenButton),
                t9Cell(pinyin9Buttons.t9EightButton),
                t9Cell(pinyin9Buttons.t9NineButton),
              ],
            },
          },
          {
            HStack: {
              subviews: [
                {
                  Cell: cursorOrGlobeButton { params+: { size: { width: { percentage: 0.2 } } } },
                  style: basicStyle.systemStyle,
                },
                {
                  Cell: pinyin9Buttons.spaceButton {
                    params: basicStyle.newSpaceButtonForegroundStyle(super.params, '$rimeSchemaName', isDark),
                  },
                  style: basicStyle.alphabeticStyle,
                  extraParam: { needHint: false },
                },
                {
                  Cell: commonButtons.alphabeticButton { params+: { size: { width: { percentage: 0.2 } } } },
                  style: basicStyle.systemStyle,
                },
              ],
            },
          },
        ],
      },
    },
    {
      VStack: {
        style: narrowVStackStyle.name,
        subviews: [
          { Cell: commonButtons.backspaceButton, style: basicStyle.systemStyle },
          { Cell: commonButtons.clearPreeditButton, style: basicStyle.systemStyle },
          {
            Cell: commonButtons.enterButton {
              params: { size: { height: '2/4' } } + super.params,
            },
            style: basicStyle.colorStyle,
          },
        ],
      },
    },
  ],
};

local totalKeyboardLayout(isDark, isPortrait) =
  local layout = t9KeyboardLayout(isDark);
  if isPortrait then
    layout
  else {
    keyboardLayout: [
      // 候选字区
      {
        VStack: {
          style: halfVStackStyle.name,
          subviews: [
            {
              VStack: {
                style: narrowVStackStyle.name,
                subviews: [
                  {
                    Cell: pinyin9Buttons.t9SymbolsCollection.name,
                  },
                ],
              },
            },
            {
              VStack: {
                subviews: [
                  {
                    Cell: pinyin9Buttons.t9CandidatesCollection.name,
                  },
                ],
              },
            },
          ],
        }
      },

      // 中间留白
      {
        VStack: {},
      },

      {
        VStack: {
          style: halfVStackStyle.name,
          subviews: layout.keyboardLayout,
        }
      },
    ]
  };


local newKeyLayout(isDark=false, isPad=false, isPortrait=false, extraParams={}) =
  local keyboardHeightVar = commonButtons.keyboardHeight(isPad);
  {
    keyboardHeight: if isPortrait then keyboardHeightVar.portrait else keyboardHeightVar.landscape,
    keyboardStyle: utils.newBackgroundStyle(style=basicStyle.keyboardBackgroundStyleName),
  }

  + {
    [pinyin9Buttons.t9SymbolsCollection.name]:
      utils.newBackgroundStyle(style=basicStyle.systemButtonBackgroundStyleName)
      + pinyin9Buttons.t9SymbolsCollection.params + extraParams,

    [if !isPortrait then pinyin9Buttons.t9CandidatesCollection.name]:
      utils.newBackgroundStyle(style=basicStyle.systemButtonBackgroundStyleName)
      + pinyin9Buttons.t9CandidatesCollection.params + extraParams,
  }

  + keyboardLayoutBuilder.newStackedLayout(totalKeyboardLayout(isDark, isPortrait).keyboardLayout, isDark);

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
    + toolbar.new(isDark, isPad, isPortrait, 'pinyin')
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
