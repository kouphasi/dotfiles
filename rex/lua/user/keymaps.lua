-- キーバインド。Ghostty に合わせる。
-- Rex の既定ショートカットは Ghostty の既定とほぼ同じなので、
-- ここには Ghostty と違うもの、Rex にないものだけを書く。
-- 参照元: ~/Library/Application Support/com.mitchellh.ghostty/config.ghostty

-- cmd+k は端末クリア（Ghostty と同じ）。Rex 既定のセッションピッカーは shift+cmd+k に移す。
rex.bind("cmd+k", "com.superlogical.terminal.clear")
rex.bind("shift+cmd+k", "session.switch")

-- Ghostty: super+ctrl+矢印 = resize_split
rex.bind("ctrl+cmd+left", "pane.resize", { direction = "left" })
rex.bind("ctrl+cmd+right", "pane.resize", { direction = "right" })
rex.bind("ctrl+cmd+up", "pane.resize", { direction = "up" })
rex.bind("ctrl+cmd+down", "pane.resize", { direction = "down" })

-- Ghostty: super+ctrl+= = equalize_splits
rex.bind("ctrl+cmd+=", "pane.balance")

-- Ghostty の独自設定: keybind = shift+enter=text:\x1b\r
-- （Claude Code などで改行を入れるため。ESC + CR は alt+enter と同じ）
rex.bind("shift+enter", "pane.send_key", { key = "alt+enter" })

-- Rex 既定の cmd+enter（pane.split.auto）は使わない。分割は cmd+d / shift+cmd+d で行う。
-- unbind だけだとキーが端末に送られ、シェルに「;9;13~」が入るので、何もしないキーとして握りつぶす。
rex.bind("cmd+enter", function() return true end)

-- cmd+0 で最後のタブへ移動する（Rex の既定では cmd+9 が最後のタブ、cmd+0 がフォントサイズのリセット）。
-- cmd+9 は 9 番目のタブにする。フォントサイズのリセットはコマンドパレットから使う。
rex.bind("cmd+[Digit0]", "client.tab.goto", { index = -1 })
rex.bind("cmd+[Digit9]", "client.tab.goto", { index = 9 })
