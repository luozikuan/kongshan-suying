local keyboardLayoutBuilder = import '../Styles/KeyboardLayout.libsonnet';
local toolbarParams = import '../Buttons/Toolbar.libsonnet';
local basicStyle = import '../Styles/BasicStyle.libsonnet';
local utils = import '../Utils/Utils.libsonnet';

local keyboardLayout =
  [
    { HStack: {
      subviews: [
        { Cell: toolbarParams.toolbarButton.toolbarHamster3Button, style: basicStyle.floatingStyle },
        { Cell: toolbarParams.toolbarButton.toolbarKeyboardDefinition, style: basicStyle.floatingStyle },
        { Cell: toolbarParams.toolbarButton.toolbarFeedbackButton, style: basicStyle.floatingStyle },
        { Cell: toolbarParams.toolbarButton.toolbarCheckUpdateButton, style: basicStyle.floatingStyle },
      ],
    } },
    { HStack: {
      subviews: [
        { Cell: toolbarParams.toolbarButton.toolbarSkinButton, style: basicStyle.floatingStyle },
        { Cell: toolbarParams.toolbarButton.toolbarSkinPreference, style: basicStyle.floatingStyle },
        { Cell: toolbarParams.toolbarButton.toolbarUploadButton, style: basicStyle.floatingStyle },
        { Cell: toolbarParams.toolbarButton.toolbarToggleEmbeddedButton, style: basicStyle.floatingStyle },
      ],
    } },
  ];

local newKeyLayout(isDark=false, isPortrait=false) =
  local floatTargetScale = if isPortrait then toolbarParams.floatingKeyboard.floatTargetScale.portrait else toolbarParams.floatingKeyboard.floatTargetScale.landscape;
  {
    floatTargetScale: floatTargetScale,
    keyboardStyle: {
        insets: toolbarParams.floatingKeyboard.insets,
      }
      + utils.newBackgroundStyle(style=basicStyle.keyboardBackgroundStyleName),
  }
  + keyboardLayoutBuilder.newRowLayout(keyboardLayout, isDark);

{
  new(isDark=false, isPad=false, isPortrait=false):
    basicStyle.newKeyboardBackgroundStyle(isDark)
    + basicStyle.newFloatingKeyboardButtonBackgroundStyle(isDark, isPad)
    + newKeyLayout(isDark, isPortrait),
}
