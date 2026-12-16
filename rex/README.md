# Rex config

[Rex](https://www.superlogical.com/rex) の設定です。キーバインドは Ghostty に合わせています。

dotfiles の `rex/` を `~/.config/rex` にシンボリックリンクして使います。dotfiles を clone したディレクトリで次のコマンドを実行します。

```sh
ln -s "$PWD/rex" ~/.config/rex
```

プラグインは [rin2yh/rex-plugins](https://github.com/rin2yh/rex-plugins) と統合していて、同じリポジトリのローダー **rex_pack** で管理しています。外部のプラグインも自作のプラグインも、rex_pack を通して読み込みます。

## 構成

```
~/.config/rex/
├── init.lua               # 読み込みの起点: package.path の設定、rex_pack の準備、lua/user/ の読み込み
├── lua/user/
│   ├── keymaps.lua        # キーバインド（Ghostty と違うもの、Rex にないものだけ）
│   └── plugins.lua        # rex_pack に渡すプラグイン一覧
└── plugins/               # 自作プラグイン（rex_pack の dir 指定で読み込む）
    └── last_tab/
```

## rex-plugins との統合

### 準備（`init.lua`）

rex-plugins の README にある方法で rex_pack を読み込めるようにしています。

- `~/workspace/rex-plugins` に開発用の clone があれば、それを使います。
- なければ `~/.local/share/rex/plugins/rex-plugins` に clone します（初回だけ）。

### プラグイン一覧（`lua/user/plugins.lua`）

`require("rex_pack").setup(specs)` で読み込みます。

| プラグイン | 出どころ | 内容 | キー |
| --- | --- | --- | --- |
| [rex_pack](https://github.com/rin2yh/rex-plugins/tree/main/lua/rex_pack) | rex-plugins | プラグインのローダー | - |
| [pane_picker](https://github.com/rin2yh/rex-plugins/tree/main/lua/pane_picker) | rex-plugins | 全セッション・タブのペインを fzf で選んで移動する | `cmd+p` |
| [last_tab](plugins/last_tab) | 自作 | 直前に使ったタブへ戻る。続けて押すと履歴をさかのぼる | `ctrl+tab` / `ctrl+shift+tab` |

rex_pack と pane_picker は同じリポジトリなので、1 つの clone を共有しています。

### バージョン固定と更新

rex-plugins は spec の `rev` でバージョンを固定しています。使っているバージョンはこのリポジトリの履歴に残り、どのマシンでも同じバージョンが clone されます。

更新するときは次の手順です。

1. [rex-plugins のリリース](https://github.com/rin2yh/rex-plugins/releases)を確認し、`lua/user/plugins.lua` の `rev` を書き換えます（タグかコミット SHA）。
2. `rex config reload` で設定を再読み込みします。rex_pack が必要に応じて fetch し、そのバージョンに切り替えます。
3. 動作を確認できたらコミットします。問題があれば `rev` を戻します。

`dir` で読み込む自作プラグインは、このリポジトリの中にあるので固定は不要です。

### pane_picker の注意点

- **fzf 0.73 以上が必要**: 0.72 では `r` や `space` を押すと固まります（[rin2yh/rex-plugins#17](https://github.com/rin2yh/rex-plugins/issues/17)）。
- **PATH の補正**: ピッカーは Rex サーバーの環境（`PATH=/usr/bin:/bin:/usr/sbin:/sbin`）でシェルを通さずに起動するので、mise で入れた fzf が見つかりません。`plugins.lua` で `rex.session.new_layer` を包み、ピッカーのブロック（ラベル `Panes`）にだけ mise の shims と `rex` のパスを足しています。
- **Remote Control**: 選んだペインへ移動するには、Rex の **Settings → General → Client Info** で Remote Control を有効にします。

## 自作プラグインの追加

pane_picker と同じ形で作ります。

1. `plugins/<name>/lua/<name>/init.lua` に、`setup(opts)` を持つモジュールを置きます。
2. `lua/user/plugins.lua` の `specs` に追加します。

   ```lua
   {
     dir = "~/.config/rex/plugins/<name>",
     main = "<name>",
     opts = { ... },
   },
   ```

GitHub に置いた場合は、`dir` を `"owner/repo"` に変えるだけで rex_pack が clone して読み込みます。
