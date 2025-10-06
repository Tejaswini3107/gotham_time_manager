defmodule GothamTimeManager.Accounts.User do
  use Ecto.Schema
  import Ecto.Changeset

  alias GothamTimeManager.Tasks.Task
  alias GothamTimeManager.Teams.Team

  @roles ~w(employee manager admin)

  schema "users" do
    field :first_name, :string
    field :last_name, :string
    field :email, :string
    field :role, :string
    field :password, :string, virtual: true
    field :hashed_password, :string
    field :username, :string

    many_to_many :tasks, Task,
                 join_through: "tasks_users"

    many_to_many :teams, Team,
                 join_through: "users_teams",
                 on_replace: :delete

    timestamps(type: :utc_datetime)
  end

  def changeset(user, attrs) do
    user
    |> cast(attrs, [:first_name, :last_name, :email, :username, :role, :password])
    |> validate_required([:first_name, :last_name, :email, :username])
    |> validate_format(:email, ~r/^[^\s]+@[^\s]+\.[^\s]+$/)
    |> validate_inclusion(:role, @roles)
    |> unique_constraint(:email)
    |> unique_constraint(:username)
    |> put_hashed_password()
  end

  def update_changeset(user, attrs) do
    user
    |> cast(attrs, [:first_name, :last_name, :email, :username, :role])
    |> validate_required([:first_name, :last_name, :email, :username])
    |> validate_format(:email, ~r/^[^\s]+@[^\s]+\.[^\s]+$/)
    |> validate_inclusion(:role, @roles)
    |> unique_constraint(:email)
    |> unique_constraint(:username)
  end

  def password_changeset(user, attrs) do
    user
    |> cast(attrs, [:password])
    |> validate_required([:password])
    |> validate_length(:password, min: 6)
    |> put_hashed_password()
  end

  defp put_hashed_password(changeset) do
    case get_change(changeset, :password) do
      nil -> changeset
      password ->
        put_change(changeset, :hashed_password, Bcrypt.hash_pwd_salt(password))
    end
  end

  def valid_roles, do: @roles
end
