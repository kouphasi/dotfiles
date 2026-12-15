-- プラグイン。rex_pack で読み込む。外部のものは clone し、自作のもの（~/.config/rex/plugins/）は dir で読み込む。
-- https://github.com/rin2yh/rex-plugins
-- clone 先: ~/.local/share/rex/plugins/<name>

local HOME = os.getenv("HOME")

-- pane_picker は Rex サーバーの環境（PATH=/usr/bin:/bin:/usr/sbin:/sbin）で bash を直接起動するので、
-- ~/.zshrc や ~/.zprofile の mise activate が効かず fzf が見つからない。
-- ピッカーのブロック（ラベル "Panes"）の env にだけ PATH を足す。
-- fzf は 0.73 以上が要る（0.72 は bg-transform の reload を捨てて固まる。rin2yh/rex-plugins#17）。
local picker_path = table.concat({
  HOME .. "/.local/share/mise/shims", -- fzf
  HOME .. "/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS", -- rex
  "/usr/bin", "/bin", "/usr/sbin", "/sbin",
}, ":")
local new_layer = rex.session.new_layer
rex.session.new_layer = function(params, ...)
  local block = params and params.layout and params.layout.block
  if block and block.label == "Panes" and block.options and block.options.env then
    block.options.env.PATH = picker_path
  end
  return new_layer(params, ...)
end

local specs = {
  -- rex_pack 自身と pane_picker は同じリポジトリなので、1 つの clone を共有する。
  -- rev でバージョンを固定する。上げるときは rev を書き換えて設定を再読み込みし、動いたらコミットする。
  -- 7465fd1 = v0.2.2 + #20, #24（fzf 0.75 で動作確認済み）。次のタグが出たらタグに切り替える。
  {
    "rin2yh/rex-plugins",
    rev = "7465fd1",
    main = "pane_picker",
    opts = { open_key = "cmd+p" },
  },

  -- 自作プラグイン（~/.config/rex/plugins/）。dir を指定すると clone せずそのまま読み込む。
  {
    dir = "~/.config/rex/plugins/last_tab",
    main = "last_tab",
    opts = { next_key = "ctrl+tab", prev_key = "ctrl+shift+tab" },
  },
}

require("rex_pack").setup(specs)
