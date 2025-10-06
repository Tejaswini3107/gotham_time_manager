defmodule GothamTimeManagerWeb.AuthController do
  use GothamTimeManagerWeb, :controller

  alias GothamTimeManager.Accounts
  alias GothamTimeManager.Accounts.User
  alias GothamTimeManager.Auth.Guardian

  action_fallback GothamTimeManagerWeb.FallbackController

  @doc """
  User registration
  """
  def register(conn, %{"user" => user_params}) do
    with {:ok, %User{} = user} <- Accounts.create_user(user_params),
         {:ok, token, csrf_token} <- Guardian.generate_token(user) do
      conn
      |> put_resp_cookie("auth_token", token, http_only: true, secure: true, same_site: "Lax")
      |> put_status(:created)
      |> json(%{
        user: %{
          id: user.id,
          email: user.email,
          username: user.username,
          first_name: user.first_name,
          last_name: user.last_name,
          role: user.role
        },
        csrf_token: csrf_token
      })
    end
  end

  @doc """
  User login
  """
  def login(conn, %{"identifier" => identifier, "password" => password}) do
    case Accounts.authenticate_user(identifier, password) do
      {:ok, user} ->
        {:ok, token, csrf_token} = Guardian.generate_token(user)

        conn
        |> put_resp_cookie("auth_token", token, http_only: true, secure: true, same_site: "Lax")
        |> json(%{
          user: %{
            id: user.id,
            email: user.email,
            username: user.username,
            first_name: user.first_name,
            last_name: user.last_name,
            role: user.role
          },
          csrf_token: csrf_token
        })

      {:error, _reason} ->
        conn
        |> put_status(:unauthorized)
        |> json(%{error: "Invalid credentials"})
    end
  end

  # Legacy login endpoint for backward compatibility
  def login(conn, %{"email" => email, "password" => password}) do
    login(conn, %{"identifier" => email, "password" => password})
  end

  # Username login endpoint
  def login(conn, %{"username" => username, "password" => password}) do
    login(conn, %{"identifier" => username, "password" => password})
  end

  @doc """
  User logout
  """
  def logout(conn, _params) do
    conn
    |> delete_resp_cookie("auth_token")
    |> json(%{message: "Logged out successfully"})
  end

  @doc """
  Get current user profile
  """
  def me(conn, _params) do
    user = conn.assigns.current_user
    json(conn, %{
      user: %{
        id: user.id,
        email: user.email,
        username: user.username,
        first_name: user.first_name,
        last_name: user.last_name,
        role: user.role
      }
    })
  end

  @doc """
  Update user profile
  """
  def update_profile(conn, %{"user" => user_params}) do
    user = conn.assigns.current_user

    with {:ok, %User{} = updated_user} <- Accounts.update_user(user, user_params) do
      json(conn, %{
        user: %{
          id: updated_user.id,
          email: updated_user.email,
          username: updated_user.username,
          first_name: updated_user.first_name,
          last_name: updated_user.last_name,
          role: updated_user.role
        }
      })
    end
  end

  @doc """
  Change password
  """
  def change_password(conn, %{"current_password" => current_password, "new_password" => new_password}) do
    user = conn.assigns.current_user

    case Accounts.authenticate_user(user.email, current_password) do
      {:ok, _user} ->
        case Accounts.update_user_password(user, %{"password" => new_password}) do
          {:ok, _updated_user} ->
            json(conn, %{message: "Password updated successfully"})
          {:error, changeset} ->
            conn
            |> put_status(:unprocessable_entity)
            |> json(%{errors: translate_errors(changeset)})
        end

      {:error, _reason} ->
        conn
        |> put_status(:unauthorized)
        |> json(%{error: "Current password is incorrect"})
    end
  end

  defp translate_errors(changeset) do
    Ecto.Changeset.traverse_errors(changeset, fn {msg, opts} ->
      Enum.reduce(opts, msg, fn {key, value}, acc ->
        String.replace(acc, "%{#{key}}", to_string(value))
      end)
    end)
  end
end
