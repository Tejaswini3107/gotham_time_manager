defmodule GothamTimeManager.Auth.Guardian do
  @moduledoc """
  JWT token management using Joken
  """

  use Joken.Config

  alias GothamTimeManager.Accounts.User

  @secret_key "zEtZBYFKaJi/Mpy7ogLnus8aRunG+wBdVktoAnt/VCYnz+l/nMlx1dfciPqxgNplmjY/Rh93XmQI5f+2bgwhzg=="

  @impl Joken.Config
  def token_config do
    default_claims(skip: [:aud])
    |> add_claim("user_id", nil, &is_integer/1)
    |> add_claim("role", nil, &is_binary/1)
    |> add_claim("csrf_token", nil, &is_binary/1)
  end

  @doc """
  Generates a JWT token for a user with CSRF protection
  """
  def generate_token(%User{} = user) do
    csrf_token = generate_csrf_token()

    claims = %{
      "user_id" => user.id,
      "role" => user.role,
      "csrf_token" => csrf_token,
      "exp" => Joken.current_time() + (24 * 60 * 60) # 24 hours
    }

    case generate_and_sign(claims, signer()) do
      {:ok, token, _claims} -> {:ok, token, csrf_token}
      error -> error
    end
  end

  @doc """
  Verifies a JWT token and returns user claims
  """
  def verify_token(token) do
    case verify_and_validate(token, signer()) do
      {:ok, claims} -> {:ok, claims}
      error -> error
    end
  end

  @doc """
  Validates CSRF token against the one in JWT
  """
  def validate_csrf_token(jwt_claims, csrf_token) do
    case Map.get(jwt_claims, "csrf_token") do
      ^csrf_token -> :ok
      _ -> {:error, :invalid_csrf_token}
    end
  end

  @doc """
  Generates a random CSRF token
  """
  def generate_csrf_token do
    :crypto.strong_rand_bytes(32) |> Base.encode64()
  end

  @doc """
  Gets the secret key (in production, use environment variables)
  """
  def signer do
    Joken.Signer.create("HS256", @secret_key)
  end
end
