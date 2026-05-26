# ============================================================
#  ChatLink — Application Entry Point
#  Version: 10-31-2025
#
#  Description:
#    Defines the supervision tree and startup processes for
#    the ChatLink system. Initializes PubSub, ChatServer, and
#    the Plug.Cowboy HTTP endpoint.
# ============================================================

defmodule ChatLink.Application do
  use Application
  # This module defines the application entry point and supervision tree
  # for the ChatLink app. It starts all necessary processes when the app boots.

  def start(_type, _args) do
    # Define the child processes to be supervised
    children = [
      # Registry for PubSub, allows multiple processes to subscribe to the same topic
      %{
        id: ChatLink.PubSub,
        start: {Registry, :start_link, [[keys: :duplicate, name: ChatLink.PubSub]]}
      },

      # Start the ChatServer process which likely handles chat state and messaging
      ChatLink.ChatServer,

      # Start the Plug.Cowboy HTTP server, binding it to port 4000
      # and using ChatLink.Router to handle HTTP requests
      {Plug.Cowboy, scheme: :http, plug: ChatLink.Router, options: [port: 4000]}
    ]

    # Supervision options:
    # :one_for_one – if a child process crashes, only that process is restarted
    # Name the supervisor ChatLink.Supervisor for identification
    opts = [strategy: :one_for_one, name: ChatLink.Supervisor]

    # Start the supervisor with the defined children and options
    Supervisor.start_link(children, opts)
  end
end
