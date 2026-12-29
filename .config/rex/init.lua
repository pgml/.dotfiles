-- Neovim with no arguments, or with -S <session file>
rex.set("resume.trust.nvim", {
  command = { "nvim" },
  flags = { ["-S"] = "keep" },
  detect = true,
})

-- Neovim opened on one file or folder: `nvim notes.md`
rex.set("resume.trust.nvim_file", {
  command = { "nvim", rex.match.any },
  detect = true,
})

-- bbnotes with no arguments
rex.set("resume.trust.bbnotes", {
  command = { "bbnotes" },
  detect = true,
})

rex.action{name="file_browser", title="Open file browser", run=function(ctx)
  local p = rex.call("com.superlogical.terminal.process",
    {session_id=ctx.session_id, block_id=ctx.block_id})
  local dir = p and ((p.foreground and p.foreground.cwd) or (p.child and p.child.cwd))
  local _, err = rex.call("session.new_split", {session_id=ctx.session_id,
    anchor_id=ctx.block_id, direction="horizontal", side="after", focus=true,
    layout={block={flavor="com.superlogical.fs.browser",
      options=dir and {working_dir=dir} or nil}}})
  if err then error(tostring(err.message or err)) end
end}
rex.bind("ctrl+a>b", "file_browser")
