Code.require_file("build_support/workspace_contract.exs", __DIR__)
if bootstrap = System.get_env("MIX_WORKSPACE_OPS_BOOTSTRAP"), do: Code.require_file(bootstrap)

defmodule GEPAFramework.MixProject do
  use Mix.Project

  @version "0.1.0"
  @source_url "https://github.com/nshkrdotcom/gepa_framework"

  def project do
    [
      app: :gepa_framework,
      version: @version,
      elixir: "~> 1.18",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      aliases: aliases(),
      docs: docs(),
      dialyzer: [plt_add_deps: :apps_direct, plt_add_apps: [:outer_brain_context_abi]],
      name: "GEPA Framework",
      description: "Reusable GEPA optimizer framework",
      source_url: @source_url,
      homepage_url: @source_url,
      package: package(),
      package_paths: GEPAFramework.Build.WorkspaceContract.package_paths()
    ]
  end

  def application do
    [extra_applications: [:crypto, :logger, :outer_brain_context_abi]]
  end

  def cli do
    [
      preferred_envs: [
        ci: :test,
        credo: :test,
        dialyzer: :test,
        docs: :dev
      ]
    ]
  end

  defp deps do
    [
      workspace_dep({:mezzanine_ai_execution_engine, "~> 0.1.0"}),
      workspace_dep({:outer_brain_context_abi, "~> 0.1.0"}),
      {:credo, "~> 1.7.19", only: [:dev, :test], runtime: false},
      {:dialyxir, "~> 1.4.7", only: [:dev, :test], runtime: false},
      {:ex_doc, "~> 0.40.3", only: [:dev, :test], runtime: false}
    ]
  end

  defp workspace_dep(committed) do
    if function_exported?(MixWorkspaceOpsBootstrap, :dep, 2),
      do: apply(MixWorkspaceOpsBootstrap, :dep, [committed, __DIR__]),
      else: committed
  end

  defp package do
    [
      licenses: ["MIT"],
      links: %{"GitHub" => @source_url},
      files: ~w(lib assets guides mix.exs README.md LICENSE AGENTS.md .formatter.exs)
    ]
  end

  defp aliases do
    [
      ci: [
        "deps.get",
        "format --check-formatted",
        "compile --warnings-as-errors",
        "test",
        "credo --strict",
        "dialyzer --format short",
        "docs"
      ]
    ]
  end

  defp docs do
    [
      main: "readme",
      extras: [
        "README.md",
        {"guides/index.md", filename: "guides_index"},
        "guides/generalized_stack.md",
        "guides/eval_and_promotion.md",
        "guides/stacklab_acceptance.md",
        "guides/qc_and_operations.md"
      ],
      groups_for_extras: [
        Overview: ["README.md", "guides/index.md"],
        Architecture: ["guides/generalized_stack.md", "guides/eval_and_promotion.md"],
        Operations: ["guides/stacklab_acceptance.md", "guides/qc_and_operations.md"]
      ],
      source_ref: "main",
      source_url: @source_url,
      homepage_url: @source_url
    ]
  end
end
