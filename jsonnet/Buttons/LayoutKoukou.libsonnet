# =====================================
# 此文件用于自定义键盘按键功能。
# 可根据需要修改下方内容，调整各类按键的行为
# 修改完成后，保存本文件，然后回到皮肤界面，
# 长按皮肤，选择「运行 main.jsonnet」生效。
#
# 包含口口双拼（格道乱序17键）布局的按键
# =====================================

{
  // 第一行
  zButton: {
    name: 'zButton',
    params: {
      text: 'Zh',
      action: { character: '1' },
      swipeUp: { action: { symbol: '1' } },
    },
  },
  sButton: {
    name: 'sButton',
    params: {
      text: 'Sh',
      action: { character: '2' },
      swipeUp: { action: { symbol: '2' } },
    },
  },
  cButton: {
    name: 'cButton',
    params: {
      text: 'Ch',
      action: { character: '3' },
      swipeUp: { action: { symbol: '3' } },
    },
  },
  fButton: {
    name: 'fButton',
    params: {
      text: 'ZF',
      action: { character: '4' },
      swipeUp: { action: { character: '@' } },
    },
  },
  wButton: {
    name: 'wButton',
    params: {
      text: 'SW',
      action: { character: '5' },
      swipeUp: { action: { character: '^' } },
    },
  },
  mButton: {
    name: 'mButton',
    params: {
      text: 'CM',
      action: { character: '6' },
      swipeUp: { action: { character: '\\' } },
    },
  },

  // 第二行
  lButton: {
    name: 'lButton',
    params: {
      text: 'L',
      action: { character: 'l' },
      swipeUp: { action: { symbol: '4' } },
    },
  },
  dButton: {
    name: 'dButton',
    params: {
      text: 'D',
      action: { character: 'd' },
      swipeUp: { action: { symbol: '5' } },
    },
  },
  yButton: {
    name: 'yButton',
    params: {
      text: 'Y',
      action: { character: 'y' },
      swipeUp: { action: { symbol: '6' } },
    },
  },
  nButton: {
    name: 'nButton',
    params: {
      text: 'NH',
      action: { character: '7' },
      swipeUp: { action: { symbol: '0' } },
    },
  },
  jButton: {
    name: 'jButton',
    params: {
      text: 'J',
      action: { character: 'j' },
      swipeUp: { action: { character: ':' } },
    },
  },
  tButton: {
    name: 'tButton',
    params: {
      text: 'TR',
      action: { character: '8' },
      swipeUp: { action: { character: '"' } },
    },
  },

  // 第三行
  pButton: {
    name: 'pButton',
    params: {
      text: 'PK',
      action: { character: '9' },
      swipeUp: { action: { symbol: '7' } },
    },
  },
  qButton: {
    name: 'qButton',
    params: {
      text: 'Q',
      action: { character: 'q' },
      swipeUp: { action: { symbol: '8' } },
    },
  },
  gButton: {
    name: 'gButton',
    params: {
      text: 'G',
      action: { character: 'g' },
      swipeUp: { action: { symbol: '9' } },
    },
  },
  bButton: {
    name: 'bButton',
    params: {
      text: 'B',
      action: { character: 'b' },
      swipeUp: { action: { character: '!' } },
    },
  },
  xButton: {
    name: 'xButton',
    params: {
      text: 'X',
      action: { character: 'x' },
      swipeUp: { action: { character: '?' } },
    },
  },

  letterButtons: [
    self.zButton, self.sButton, self.cButton, self.fButton, self.wButton, self.mButton,
    self.lButton, self.dButton, self.yButton, self.nButton, self.jButton, self.tButton,
    self.pButton, self.qButton, self.gButton, self.bButton, self.xButton,
  ],
}
