# ============================================================
#  ChatLink — HTTP & WebSocket Router
#  Version: 10-31-2025
#
#  Description:
#    Defines all HTTP and WebSocket routes for the ChatLink application.
#    Handles static assets, REST API endpoints, and WebSocket upgrades
#    for real-time chat messaging.
# ============================================================

defmodule ChatLink.Router do
  use Plug.Router
  require Logger

  # ------------------------------------------------------------
  # Plugs for request processing
  # ------------------------------------------------------------

  plug Plug.Logger

  # Serve static files from priv/static (e.g., index.html, JS, CSS)
  plug Plug.Static, at: "/", from: {:chat_link, "priv/static"}, gzip: false
  plug :match

  # Parse JSON and URL-encoded request bodies
  plug Plug.Parsers, parsers: [:json, :urlencoded], json_decoder: Jason
  plug :dispatch

  # ------------------------------------------------------------
  # Routes
  # ------------------------------------------------------------

  # Serve the main HTML page
  get "/" do
    index_path = Path.join(:code.priv_dir(:chat_link), "static/index.html")
    {:ok, html} = File.read(index_path)

    conn
    |> put_resp_content_type("text/html")
    |> send_resp(200, html)
  end

  # WebSocket upgrade route
  match "/ws" do
    # Extract the raw Cowboy request from the Plug connection
    %{adapter: {Plug.Cowboy.Conn, req}} = conn

    # Upgrade the HTTP connection to WebSocket using ChatSocket
    :cowboy_websocket.upgrade(req, %{}, ChatLink.ChatSocket, %{})

    # Return the Plug connection (Cowboy now controls the socket)
    conn
  end

  # JSON API to fetch all chat messages
  get "/api/messages" do
    msgs = ChatLink.ChatServer.get_messages()
    send_resp(conn, 200, Jason.encode!(%{messages: msgs}))
  end

  # JSON API to post a new chat message
  post "/api/messages" do
    %{"user" => user, "text" => text} = conn.body_params
    # Add message asynchronously
    ChatLink.ChatServer.add_message(user, text)
    send_resp(conn, 201, "ok")
  end

  # Catch-all route for 404s
  match _ do
    send_resp(conn, 404, "Not Found")
  end
end
