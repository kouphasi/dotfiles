-- Rex の設定。キーバインドは Ghostty に合わせる。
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

-- ctrl+tab で直前に使っていたタブに戻る。shift+ctrl+tab はその逆順。
-- 続けて押すと（前回から LAST_TAB_REPEAT_SEC 秒以内）、使った順に履歴をさかのぼってタブを回る。
-- 全部のタブを回ったら、押し始めたタブに戻って同じ順番でローテーションする。
-- shift+ctrl+tab は同じ順番を逆向きに回る（押し始めなら、いちばん長く使っていないタブへ行く）。
-- 時間が空いてから押すと、また押し始めのタブから数え直す。
-- 押したときに前回の時刻と比べるだけで、裏で時間を監視する処理はない。
-- サーバー側のフォーカスを動かすだけでは画面が変わらないので、最後にアプリの表示も切り替える。
local LAST_TAB_REPEAT_SEC = 0.5
local last_tab_state = { at = -math.huge }

-- 履歴をさかのぼって、まだ順番に入っていないタブを 1 つ足す。見つからなければ false。
local function last_tab_collect_one(st, sid, current)
  if st.exhausted then return false end
  for _ = 1, 200 do
    local r = rex.call("focus_history.reverse", {
      session_id    = sid,
      not_window_id = current,
      cursor        = st.cursor,
    })
    if not r or not r.reversed then break end  -- 履歴の終わり
    st.cursor = r.cursor
    if not st.visited[r.window_id] then
      st.visited[r.window_id] = true
      st.order[#st.order + 1] = r.window_id
      return true
    end
  end
  -- 履歴を使い切った。一度も使っていないタブがあれば、タブの並び順で後ろに足す。
  st.exhausted = true
  local view = rex.call("session.view", { session_id = sid })
  for _, w in ipairs(view and view.windows or {}) do
    if not st.visited[w.window_id] then
      st.visited[w.window_id] = true
      st.order[#st.order + 1] = w.window_id
    end
  end
  return false
end

local function last_tab_step(ctx, direction)
  local now = os.clock()  -- この環境では実時間で進む
  local st = last_tab_state
  local sid = ctx.session_id
  local info, err = rex.call("session.describe_block", { session_id = sid, block_id = ctx.block_id })
  if not info then return nil, err end
  local current = info.block.window_id

  -- 間が空いていたら数え直す。order は使った順のタブ（先頭が押し始めのタブ）。
  if now - st.at > LAST_TAB_REPEAT_SEC or st.order == nil then
    st.order     = { current }
    st.visited   = { [current] = true }
    st.pos       = 1
    st.cursor    = nil
    st.exhausted = false
  end
  st.at = now

  if direction > 0 then
    -- 次のタブがまだ順番に入っていなければ、履歴から 1 つだけ探す（全部は調べない）
    if st.pos == #st.order then last_tab_collect_one(st, sid, current) end
  else
    -- 逆向きは順番の最後が要るので、残りを全部集める
    while last_tab_collect_one(st, sid, current) do end
  end

  local n = #st.order
  if n < 2 then return end
  st.pos = (st.pos - 1 + direction) % n + 1
  rex.client.queue("session.select", { session_id = sid, window_id = st.order[st.pos] })
end

rex.action{
  name  = "last_tab",
  title = "Go to Last Used Tab",
  run   = function(ctx) return last_tab_step(ctx, 1) end,
}
rex.action{
  name  = "last_tab_reverse",
  title = "Go to Last Used Tab (Reverse)",
  run   = function(ctx) return last_tab_step(ctx, -1) end,
}
rex.bind("ctrl+tab", "last_tab")
rex.bind("ctrl+shift+tab", "last_tab_reverse")



-- cmd+0 で最後のタブへ移動する（Rex の既定では cmd+9 が最後のタブ、cmd+0 がフォントサイズのリセット）。
-- cmd+9 は 9 番目のタブにする。フォントサイズのリセットはコマンドパレットから使う。
rex.bind("cmd+[Digit0]", "client.tab.goto", { index = -1 })
rex.bind("cmd+[Digit9]", "client.tab.goto", { index = 9 })
