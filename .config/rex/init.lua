-- Reopen nvim after a restart. pgml/session.lua restores the cwd's session
-- when nvim starts with no arguments or a single directory.
rex.set("resume.trust.nvim", {
  command = { "nvim" },
  detect = true,
})

rex.set("resume.trust.nvim-arg", {
  command = { "nvim", rex.match.any },
  detect = true,
})

rex.set("resume.trust.bbnotes", {
  command = { "bbnotes" },
  detect = true,
})
