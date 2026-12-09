kugutsu.opt.background_opacity = 0.7
kugutsu.opt.background_blur = true

kugutsu.plugins.setup({
  "myuron/catppuccin.kugutsu",
  {
    "myuron/ccusage.kugutsu",
    opts = {
      cmd = { "bunx", "ccusage" },
      interval = 5 * 60 * 1000,
    },
  },
  "myuron/claude-code.kugutsu",
})

kugutsu.opt.theme = "catppuccin-mocha"

kugutsu.keymap.set("alt-/", "split_horizontal")
kugutsu.keymap.set("alt--", "split_vertical")
kugutsu.keymap.set("alt-h", "focus_left")
kugutsu.keymap.set("alt-j", "focus_down")
kugutsu.keymap.set("alt-k", "focus_up")
kugutsu.keymap.set("alt-l", "focus_right")
kugutsu.keymap.set("alt-x", "close_pane")
kugutsu.keymap.set("alt-s", "toggle_sidebar")
kugutsu.keymap.set("alt-t", "new_tab")
kugutsu.keymap.set("alt-tab", "next_tab")
kugutsu.keymap.set("alt-shift-tab", "prev_tab")
kugutsu.keymap.set("alt-w", "new_workspace")

kugutsu.keymap.set("<prefix>u", function()
  require("ccusage").toggle()
end, { desc = "Toggle ccusage" })

kugutsu.keymap.set("<prefix>a", function()
  require("claude-code").new_tab()
end, { desc = "New Claude Code tab" })
