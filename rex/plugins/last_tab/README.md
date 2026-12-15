# last_tab

直前に使っていたタブに戻る。続けて押すと、使った順に履歴をさかのぼってタブを回る。

## Usage

```lua
require("rex_pack").setup({
  {
    dir = "~/.config/rex/plugins/last_tab",
    main = "last_tab",
    opts = { next_key = "ctrl+tab", prev_key = "ctrl+shift+tab" },
  },
})
```

`opts`:

- `next_key`: 直前のタブへ戻るキー（`last_tab` アクション）
- `prev_key`: 逆向きに回るキー（`last_tab_reverse` アクション）
- `repeat_sec`: この秒数以内に続けて押すと、履歴をさらにさかのぼる。既定は `0.5`
