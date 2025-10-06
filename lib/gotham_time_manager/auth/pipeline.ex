defmodule GothamTimeManager.Auth.Pipeline do
  @moduledoc """
  Authentication pipeline for protecting routes
  """
  
  import Plug.Conn
  alias GothamTimeManager.Auth.Guardian
  alias GothamTimeManager.Accounts

  def init(opts), do: opts

  def call(conn, _opts) do
    case get_req_header(conn, "authorization") do
      ["Bearer " <> token] ->
        verify_token_and_csrf(conn, token)
      _ ->
        case conn.cookies["auth_token"] do
          nil -> unauthorized(conn)
          token -> verify_token_and_csrf(conn, token)
        end
    end
  end

  defp verify_token_and_csrf(conn, token) do
    case Guardian.verify_token(token) do
      {:ok, claims} ->
        csrf_token = get_req_header(conn, "x-csrf-token") |> List.first()
        
        case Guardian.validate_csrf_token(claims, csrf_token) do
          :ok ->
            user = Accounts.get_user!(claims["user_id"])
            conn
            |> assign(:current_user, user)
            |> assign(:jwt_claims, claims)
          {:error, :invalid_csrf_token} ->
            unauthorized(conn)
        end
      _ ->
        unauthorized(conn)
    end
  end

  defp unauthorized(conn) do
    conn
    |> put_status(:unauthorized)
    |> Phoenix.Controller.json(%{error: "Unauthorized"})
    |> halt()
  end
end
