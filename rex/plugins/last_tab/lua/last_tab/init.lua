-- last_tab: 直前に使っていたタブに戻る。逆向きのアクションもある。
-- 続けて押すと（前回から repeat_sec 秒以内）、使った順に履歴をさかのぼってタブを回る。
-- 全部のタブを回ったら、押し始めたタブに戻って同じ順番でローテーションする。
-- 逆向きは同じ順番を逆に回る（押し始めなら、いちばん長く使っていないタブへ行く）。
-- 時間が空いてから押すと、また押し始めのタブから数え直す。
-- 押したときに前回の時刻と比べるだけで、裏で時間を監視する処理はない。
-- サーバー側のフォーカスを動かすだけでは画面が変わらないので、最後にアプリの表示も切り替える。

local config = {
  repeat_sec = 0.5,
}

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
  if now - st.at > config.repeat_sec or st.order == nil then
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

rex.action({
  name = "last_tab",
  title = "Go to Last Used Tab",
  keywords = "tab recent previous history",
  run = function(ctx) return last_tab_step(ctx, 1) end,
})
rex.action({
  name = "last_tab_reverse",
  title = "Go to Last Used Tab (Reverse)",
  keywords = "tab recent previous history",
  run = function(ctx) return last_tab_step(ctx, -1) end,
})

local M = {}

-- opts:
--   next_key   直前のタブへ（履歴を新しい順に回る）キー。省略するとバインドしない。
--   prev_key   逆向きに回るキー。省略するとバインドしない。
--   repeat_sec 続けて押したとみなす間隔（秒）。既定は 0.5。
function M.setup(opts)
  opts = opts or {}
  config.repeat_sec = opts.repeat_sec or config.repeat_sec
  if opts.next_key then
    rex.bind(opts.next_key, "last_tab")
  end
  if opts.prev_key then
    rex.bind(opts.prev_key, "last_tab_reverse")
  end
end

return M
