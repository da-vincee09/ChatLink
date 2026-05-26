# ============================================================
#  ChatLink — Authentication Module
#  Version: 10-31-2025
#
#  Description:
#    Handles authentication verification using Supabase.
#    Validates JWT access tokens by querying the Supabase
#    /auth/v1/user endpoint and returning decoded user claims.
# ============================================================

defmodule ChatLink.Auth do
  @moduledoc """
  Verify Supabase JWT by calling Supabase /auth/v1/user endpoint.
  """

  # Compile-time fetch of Supabase URL from the application environment.
  @supabase_url Application.compile_env(:chat_link, :supabase_url)

  # Public function to verify a JWT token.
  # Only accepts binary tokens (strings).
  def verify_token(token) when is_binary(token) do
    # Construct the full URL for Supabase's user endpoint.
    url = Path.join(@supabase_url, "/auth/v1/user")

    # Prepare HTTP headers:
    # - Authorization header with the Bearer token
    # - Supabase anon key (from env, fallback placeholder)
    # - Accept JSON response
    headers = [
      {"Authorization", "Bearer #{token}"},
      {"apikey", System.get_env("SUPABASE_ANON_KEY") || "anon_key_placeholder"},
      {"Accept", "application/json"}
    ]

    # Make a GET request to Supabase user endpoint with a 5-second timeout.
    case HTTPoison.get(url, headers, recv_timeout: 5_000) do
      # If the response is 200, decode JSON body.
      {:ok, %HTTPoison.Response{status_code: 200, body: body}} ->
        case Jason.decode(body) do
          # Successfully decoded JSON, return claims (user info like id, email, metadata)
          {:ok, claims} -> {:ok, claims}
          _ ->
            # Failed to decode JSON
            {:error, :invalid_json}
        end

      # If the response is 401 or 403, token is invalid/unauthorized.
      {:ok, %HTTPoison.Response{status_code: code}} when code in [401, 403] ->
        {:error, :unauthorized}

      # Any other HTTP response code is returned as an error tuple.
      {:ok, %HTTPoison.Response{} = resp} ->
        {:error, {:http_error, resp.status_code}}

      # HTTPoison request failed (network error, timeout, etc.)
      {:error, reason} ->
        {:error, reason}
    end
  end

  # Catch-all clause for non-binary tokens (or nil).
  def verify_token(_), do: {:error, :no_token}
end
