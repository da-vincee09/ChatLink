# ============================================================
#  ChatLink — Chat Socket
#  Version: 10-31-2025
#
#  Description:
#    Manages real-time WebSocket connections for ChatLink.
#    Authenticates clients via Supabase JWTs, relays messages
#    to the ChatServer, and broadcasts updates through PubSub.
# ============================================================

defmodule ChatLink.ChatSocket do
  @behaviour :cowboy_websocket
  require Logger

  # ------------------------------------------------------------
  # Cowboy WebSocket initialization
  # ------------------------------------------------------------
  def init(req, _state) do
    # Upgrade the connection to WebSocket, start with empty state
    {:cowboy_websocket, req, %{}}
  end

  # ------------------------------------------------------------
  # Called when WebSocket connection is established
  # ------------------------------------------------------------
  def websocket_init(state) do
    # Subscribe this socket to PubSub broadcasts
    ChatLink.PubSub.subscribe()
    Logger.info("🌐 WebSocket connected — sending chat history")

    # Fetch existing chat messages from Supabase
    messages = ChatLink.ChatServer.get_messages()

    # Send chat history to client as JSON
    {:reply, {:text, Jason.encode!(%{type: "history", messages: messages})}, state}
  end

  # ------------------------------------------------------------
  # Handle incoming messages from the WebSocket client
  # ------------------------------------------------------------
  def websocket_handle({:text, json}, state) do
    case Jason.decode(json) do
      # Case 1: Client sends Supabase token for authentication
      {:ok, %{"token" => token}} ->
        case ChatLink.Auth.verify_token(token) do
          {:ok, claims} ->
            # Extract user info from JWT claims
            user = Map.get(claims, "email") || Map.get(claims, "id") || "Anon"

            # Respond to client confirming authentication, update socket state
            {:reply, {:text, Jason.encode!(%{type: "auth_ok", user: user})}, Map.put(state, :user, user)}

          {:error, _} ->
            # Token invalid, notify client
            {:reply, {:text, Jason.encode!(%{type: "auth_failed"})}, state}
        end

      # Case 2: Normal chat message
      {:ok, %{"user" => user, "text" => text}} when is_binary(user) and is_binary(text) ->
        # Add message to Supabase and broadcast to other clients
        ChatLink.ChatServer.add_message(user, text)
        {:ok, state}

      # Case 3: Invalid payload
      _ ->
        {:reply, {:text, Jason.encode!(%{type: "error", msg: "invalid payload"})}, state}
    end
  end

  # ------------------------------------------------------------
  # Handle messages broadcasted from ChatServer via PubSub
  # ------------------------------------------------------------
  def websocket_info({:new_message, msg}, state) do
    # Send the new message to the WebSocket client
    {:reply, {:text, Jason.encode!(%{type: "message", message: msg})}, state}
  end

  # Catch-all for other messages
  def websocket_info(_info, state), do: {:ok, state}

  # ------------------------------------------------------------
  # Called when WebSocket connection terminates
  # ------------------------------------------------------------
  def terminate(_reason, _req, _state) do
    Logger.info("❌ WebSocket disconnected")
    :ok
  end
end
