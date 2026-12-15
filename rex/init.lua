-- Rex の設定。中身は lua/user/ 以下に分けている。
--   lua/user/keymaps.lua  キーバインド（Ghostty に合わせる）
--   lua/user/plugins.lua  プラグイン一覧（rex_pack で管理）
--   plugins/<name>/       自作プラグイン。lua/<name>/init.lua に setup(opts) を持つモジュールを置き、
--                         lua/user/plugins.lua に { dir = ..., main = ..., opts = ... } を足す。

local HOME = os.getenv("HOME")
local config_dir = debug.getinfo(1, "S").source:match("^@?(.*)/") or (HOME .. "/.config/rex")
package.path = config_dir .. "/lua/?.lua;" .. config_dir .. "/lua/?/init.lua;" .. package.path

-- rex_pack のブートストラップ（https://github.com/rin2yh/rex-plugins#installation）。
-- 手元に開発用の clone があればそれを使い、なければ ~/.local/share/rex/plugins に clone する。
local dev = HOME .. "/workspace/rex-plugins"
local root = HOME .. "/.local/share/rex/plugins/rex-plugins"
local rex_plugins = io.open(dev) and dev or root
if not io.open(rex_plugins) then
  rex.exec({ "git", "clone", "--filter=blob:none", "https://github.com/rin2yh/rex-plugins.git", root })
end
package.path = rex_plugins .. "/lua/?/init.lua;" .. package.path

-- 1 つが壊れても残りは読み込む。失敗はログに出す。
for _, name in ipairs({
  "user.keymaps",
  "user.plugins",
}) do
  local ok, err = pcall(require, name)
  if not ok then
    rex.log("warn", "init.lua: " .. name .. ": " .. tostring(err))
  end
end
