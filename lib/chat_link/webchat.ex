# ============================================================
#  ChatLink — WebChat Launcher
#  Version: 10-31-2025
#
#  Description:
#    Provides a convenience entry point for running the ChatLink
#    application directly from IEx during development.
# ============================================================

defmodule ChatLink.WebChat do
    @moduledoc """
    Helper module to start the ChatLink application easily in IEx.
    Provides a convenience function for interactive development.
    """

  # ------------------------------------------------------------
  # Start the ChatLink application from IEx
  # ------------------------------------------------------------
  def start do
    case Application.ensure_all_started(:chat_link) do
      {:ok, _} ->
        # Application started successfully
        IO.puts("🚀 ChatLink running at http://localhost:4000")

      {:error, {:already_started, _}} ->
        # Application was already running
        IO.puts("⚠️ ChatLink already started")
    end
  end
end
