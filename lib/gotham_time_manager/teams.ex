defmodule GothamTimeManager.Teams do
  @moduledoc """
  The Teams context.
  """

  import Ecto.Query, warn: false
  alias GothamTimeManager.Repo
  alias GothamTimeManager.Teams.Team
  alias GothamTimeManager.Accounts.User

  @doc """
  Returns the list of teams.
  """
  def list_teams do
    Repo.all(Team) |> Repo.preload(:users)
  end

  @doc """
  Gets a single team.
  """
  def get_team!(id), do: Repo.get!(Team, id) |> Repo.preload(:users)

  @doc """
  Creates a team.
  """
  def create_team(attrs \\ %{}) do
    %Team{}
    |> Team.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a team.
  """
  def update_team(%Team{} = team, attrs) do
    team
    |> Team.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a team.
  """
  def delete_team(%Team{} = team) do
    Repo.delete(team)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking team changes.
  """
  def change_team(%Team{} = team, attrs \\ %{}) do
    Team.changeset(team, attrs)
  end

  @doc """
  Adds users to a team.
  """
  def add_users_to_team(%Team{} = team, user_ids) when is_list(user_ids) do
    users = Repo.all(from u in User, where: u.id in ^user_ids)
    team = Repo.preload(team, :users)
    
    team
    |> Ecto.Changeset.change()
    |> Ecto.Changeset.put_assoc(:users, team.users ++ users)
    |> Repo.update()
  end

  @doc """
  Removes users from a team.
  """
  def remove_users_from_team(%Team{} = team, user_ids) when is_list(user_ids) do
    team = Repo.preload(team, :users)
    remaining_users = Enum.reject(team.users, fn user -> user.id in user_ids end)
    
    team
    |> Ecto.Changeset.change()
    |> Ecto.Changeset.put_assoc(:users, remaining_users)
    |> Repo.update()
  end

  @doc """
  Gets teams for a specific user.
  """
  def list_teams_for_user(user_id) do
    query = from t in Team,
            join: ut in "users_teams", on: t.id == ut.team_id,
            where: ut.user_id == ^user_id,
            preload: [:users]
    
    Repo.all(query)
  end
end
