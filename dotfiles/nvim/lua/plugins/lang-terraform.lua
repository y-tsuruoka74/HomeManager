-- LazyVim の terraform extra は terraform コマンドで整形・検証するが、
-- 環境には OpenTofu（tofu）だけを入れているため tofu 版に差し替える。
-- 言語サーバー（terraformls）は terraform コマンド無しで動くのでそのまま使う。
return {
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = function(_, opts)
      opts.formatters_by_ft = opts.formatters_by_ft or {}
      for _, ft in ipairs({ "terraform", "tf", "terraform-vars" }) do
        opts.formatters_by_ft[ft] = { "tofu_fmt" }
      end
    end,
  },
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = function(_, opts)
      opts.linters_by_ft = opts.linters_by_ft or {}
      for _, ft in ipairs({ "terraform", "tf" }) do
        opts.linters_by_ft[ft] = { "tofu" }
      end
    end,
  },
}
