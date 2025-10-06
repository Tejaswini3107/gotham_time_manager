defmodule GothamTimeManager.Auth.Authorize do
  @moduledoc """
  Authorization plug for role-based access control
  """
  
  import Plug.Conn
  import Phoenix.Controller

  def init(opts), do: opts

  def call(conn, roles) when is_list(roles) do
    user = conn.assigns[:current_user]
    
    if user && user.role in roles do
      conn
    else
      conn
      |> put_status(:forbidden)
      |> json(%{error: "Access denied. Required roles: #{Enum.join(roles, ", ")}"})
      |> halt()
    end
  end

  def call(conn, role) when is_binary(role) do
    call(conn, [role])
  end

  @doc """
  Checks if user is admin
  """
  def require_admin(conn, _opts) do
    call(conn, ["admin"])
  end

  @doc """
  Checks if user is manager or admin
  """
  def require_manager(conn, _opts) do
    call(conn, ["manager", "admin"])
  end

  @doc """
  Checks if user owns the resource or is admin/manager
  """
  def require_owner_or_admin(conn, resource_user_id) do
    current_user = conn.assigns[:current_user]
    
    cond do
      current_user.role in ["admin", "manager"] -> conn
      current_user.id == resource_user_id -> conn
      true ->
        conn
        |> put_status(:forbidden)
        |> json(%{error: "Access denied. You can only access your own resources."})
        |> halt()
    end
  end
end
