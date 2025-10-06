defmodule GothamTimeManagerWeb.TeamController do
  use GothamTimeManagerWeb, :controller

  alias GothamTimeManager.Teams
  alias GothamTimeManager.Teams.Team
  alias GothamTimeManager.Auth.Authorize

  action_fallback GothamTimeManagerWeb.FallbackController

  # Only managers and admins can create teams
  plug Authorize, ["manager", "admin"] when action in [:create, :update, :delete, :add_users, :remove_users]

  def index(conn, _params) do
    current_user = conn.assigns.current_user
    
    teams = if current_user.role in ["manager", "admin"] do
      Teams.list_teams()
    else
      Teams.list_teams_for_user(current_user.id)
    end
    
    json(conn, %{data: Enum.map(teams, &team_to_map/1)})
  end

  def show(conn, %{"id" => id}) do
    team = Teams.get_team!(id)
    current_user = conn.assigns.current_user
    
    # Users can only see teams they belong to, unless they're manager/admin
    if current_user.role in ["manager", "admin"] or 
       Enum.any?(team.users, &(&1.id == current_user.id)) do
      json(conn, %{data: team_to_map(team)})
    else
      conn
      |> put_status(:forbidden)
      |> json(%{error: "Access denied"})
    end
  end

  def create(conn, %{"team" => team_params}) do
    with {:ok, %Team{} = team} <- Teams.create_team(team_params) do
      conn
      |> put_status(:created)
      |> json(%{data: team_to_map(team)})
    end
  end

  def update(conn, %{"id" => id, "team" => team_params}) do
    team = Teams.get_team!(id)
    
    with {:ok, %Team{} = team} <- Teams.update_team(team, team_params) do
      json(conn, %{data: team_to_map(team)})
    end
  end

  def delete(conn, %{"id" => id}) do
    team = Teams.get_team!(id)
    
    with {:ok, %Team{}} <- Teams.delete_team(team) do
      send_resp(conn, :no_content, "")
    end
  end

  def add_users(conn, %{"id" => id, "user_ids" => user_ids}) do
    team = Teams.get_team!(id)
    
    with {:ok, %Team{} = updated_team} <- Teams.add_users_to_team(team, user_ids) do
      json(conn, %{data: team_to_map(updated_team)})
    end
  end

  def remove_users(conn, %{"id" => id, "user_ids" => user_ids}) do
    team = Teams.get_team!(id)
    
    with {:ok, %Team{} = updated_team} <- Teams.remove_users_from_team(team, user_ids) do
      json(conn, %{data: team_to_map(updated_team)})
    end
  end

  defp team_to_map(team) do
    %{
      id: team.id,
      name: team.name,
      description: team.description,
      users: Enum.map(team.users, fn user ->
        %{
          id: user.id,
          username: user.username,
          email: user.email,
          first_name: user.first_name,
          last_name: user.last_name,
          role: user.role
        }
      end),
      inserted_at: team.inserted_at,
      updated_at: team.updated_at
    }
  end
end
