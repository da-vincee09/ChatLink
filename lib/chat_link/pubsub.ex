# ============================================================
#  ChatLink — Publish–Subscribe System
#  Version: 10-31-2025
#
#  Description:
#    Implements a lightweight PubSub mechanism using Elixir's Registry.
#    Enables processes to subscribe to chat topics and receive
#    real-time message broadcasts across WebSocket connections.
# ============================================================

defmodule ChatLink.PubSub do
  @moduledoc """
  Simple PubSub implementation using Elixir's Registry.
  Allows processes to subscribe to topics and receive broadcasted messages.
  """

  # ------------------------------------------------------------
  # Subscribe to the default chat topic
  # ------------------------------------------------------------
  def subscribe do
    # Registers the calling process to the :chat_topic
    # The empty list `[]` is initial metadata (unused here)
    Registry.register(__MODULE__, :chat_topic, [])
  end

  # ------------------------------------------------------------
  # Subscribe to a specific topic (string or atom)
  # ------------------------------------------------------------
  def subscribe_to(topic) when is_binary(topic) or is_atom(topic) do
    Registry.register(__MODULE__, topic, [])
  end

  # ------------------------------------------------------------
  # Broadcast a message to all subscribers of the default chat topic
  # ------------------------------------------------------------
  def broadcast(msg) do
    Registry.dispatch(__MODULE__, :chat_topic, fn entries ->
      # entries is a list of {pid, metadata} tuples
      for {pid, _} <- entries, do: send(pid, {:new_message, msg})
    end)
  end

  # ------------------------------------------------------------
  # Broadcast a message to subscribers of a specific topic
  # ------------------------------------------------------------
  def broadcast_to(topic, msg) do
    Registry.dispatch(__MODULE__, topic, fn entries ->
      for {pid, _} <- entries, do: send(pid, {:new_message, msg})
    end)
  end
end
