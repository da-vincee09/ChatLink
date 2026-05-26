# ============================================================
#  ChatLink — Chat Server
#  Version: 10-31-2025
#
#  Description:
#    Handles message persistence and retrieval for ChatLink.
#    Communicates with Supabase REST API and broadcasts updates
#    via the PubSub system for real-time message delivery.
# ============================================================

defmodule ChatLink.ChatServer do
  use GenServer
  require Logger

  # ------------------------------------------------------------
  # Client API
  # ------------------------------------------------------------

  # Starts the GenServer and registers it under its module name
  def start_link(_opts), do: GenServer.start_link(__MODULE__, %{}, name: __MODULE__)

  # Cast a message to the GenServer for asynchronous insertion
  def add_message(user, text), do: GenServer.cast(__MODULE__, {:add_message, user, text})

  # Call the GenServer synchronously to fetch all messages
  def get_messages(), do: GenServer.call(__MODULE__, :get_messages)


  # ------------------------------------------------------------
  # Server Callbacks
  # ------------------------------------------------------------
  def init(_) do
    supabase_url = Application.get_env(:chat_link, :supabase_url)
    supabase_key = System.get_env("SUPABASE_SERVICE_KEY")

    state = %{
      supabase_url: supabase_url,
      supabase_key: supabase_key
    }

    {:ok, state}
  end

  # ------------------------------------------------------------
  # Handle adding a message asynchronously
  # ------------------------------------------------------------
  def handle_cast({:add_message, user, text}, state) do
    url = "#{state.supabase_url}/rest/v1/messages"

    # Prepare the JSON body
    body = Jason.encode!(%{
      user_name: user,
      text: text
    })

    # Prepare headers for Supabase REST API
    headers = [
      {"apikey", state.supabase_key},
      {"Authorization", "Bearer #{state.supabase_key}"},
      {"Content-Type", "application/json"},
      {"Prefer", "return=representation"}
    ]

    # Make HTTP POST request
    case HTTPoison.post(url, body, headers) do
      # Success: status code 2xx
      {:ok, %HTTPoison.Response{status_code: code, body: resp_body}} when code in 200..299 ->
        case Jason.decode(resp_body) do
          {:ok, [msg]} ->
            # Broadcast the new message to all subscribers via PubSub
            ChatLink.PubSub.broadcast(msg)
            Logger.info("✅ Saved message to Supabase: #{text}")
          _ ->
            Logger.error("❌ Message saved but response parsing failed")
        end

      # Non-2xx HTTP response
      {:ok, %HTTPoison.Response{status_code: code, body: resp_body}} ->
        Logger.error("❌ Failed to save message (#{code}): #{resp_body}")

      # HTTP request failed
      {:error, reason} ->
        Logger.error("❌ HTTP error: #{inspect(reason)}")
    end

    {:noreply, state}
  end

  # ------------------------------------------------------------
  # Handle fetching messages synchronously
  # ------------------------------------------------------------
  def handle_call(:get_messages, _from, state) do
    url = "#{state.supabase_url}/rest/v1/messages?select=*&order=created_at.asc"

    headers = [
      {"apikey", state.supabase_key},
      {"Authorization", "Bearer #{state.supabase_key}"},
      {"Content-Type", "application/json"}
    ]

    messages =
      case HTTPoison.get(url, headers) do
        {:ok, %HTTPoison.Response{status_code: 200, body: body}} ->
          case Jason.decode(body) do
            {:ok, msgs} -> msgs
            _ -> [] # Return empty list if decoding fails
          end

        {:ok, %HTTPoison.Response{status_code: code, body: body}} ->
          Logger.error("❌ Failed to fetch messages (#{code}): #{body}")
          []

        {:error, reason} ->
          Logger.error("❌ HTTP fetch error: #{inspect(reason)}")
          []
      end

    {:reply, messages, state}
  end
end
