defmodule GothamTimeManager.Teams.Team do
  use Ecto.Schema
  import Ecto.Changeset

  alias GothamTimeManager.Accounts.User

  schema "teams" do
    field :name, :string
    field :description, :string

    many_to_many :users, User,
                 join_through: "users_teams"

    timestamps(type: :utc_datetime)
  end

  def changeset(team, attrs) do
    team
    |> cast(attrs, [:name, :description])
    |> validate_required([:name])
    |> unique_constraint(:name)
  end
end
