return {
  "georgeguimaraes/review.nvim",
  version = "*",
  dependencies = {
    "esmuellert/codediff.nvim",
    "MunifTanjim/nui.nvim",
  },
  event = "VeryLazy",
  keys = {
    { "<leader>rr", "<cmd>Review<cr>", desc = "Review working tree" },
    { "<leader>rc", "<cmd>Review commits<cr>", desc = "Review commits" },
    { "<leader>rb", "<cmd>Review branch<cr>", desc = "Review branch" },
    { "<leader>rn", ":Review note<cr>", mode = { "n", "v" }, desc = "Review: note here" },
    { "<leader>re", "<cmd>Review edit<cr>", desc = "Review: edit comment" },
    { "<leader>rd", "<cmd>Review delete<cr>", desc = "Review: delete comment" },
    { "<leader>rx", "<cmd>Review export<cr>", desc = "Review: export" },
  },
  opts = {
    comment_types = {
      issue = { key = "i", name = "Fix", icon = "🔧", hl = "ReviewIssue" },
      note  = { key = "n", name = "Question", icon = "❓", hl = "ReviewNote" },
    },
    keymaps = {
      add_suggestion = false,
      add_praise = false,
    },
    export = {
      header = table.concat({
        "The following are code review comments.",
        "[ISSUE] is a change request. Fix the code as described.",
        "[NOTE] is a question. Do not change the code; answer only.",
        "A `~` before a line number refers to the old (left) side of the diff.",
      }, "\n"),
    },
  },
  config = function(_, opts)
    require("review").setup(opts)

    -- Limit comment types in the popup to note (Question) and issue (Fix)
    local path = vim.api.nvim_get_runtime_file("lua/review/popup.lua", false)[1]
    local src = table.concat(vim.fn.readfile(path), "\n")
    local patched, n = src:gsub(
      '{ "note", "suggestion", "issue", "praise" }',
      '{ "note", "issue" }',
      1
    )
    if n == 0 then
      vim.notify("review.nvim: comment type patch was not applied", vim.log.levels.WARN)
      return
    end
    require("review.popup").open = assert(loadstring(patched, "@" .. path))().open
  end,
}
