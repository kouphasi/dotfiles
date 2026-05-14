---@type vim.lsp.Config
return {
  cmd = { vim.fn.expand("~/.local/share/mise/installs/go-github-com-sqls-server-sqls/latest/bin/sqls") },
  filetypes = { "sql", "mysql" },
}
