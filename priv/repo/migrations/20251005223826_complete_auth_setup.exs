defmodule GothamTimeManager.Repo.Migrations.CompleteAuthSetup do
  use Ecto.Migration

  def change do
    # Add missing fields to users table
    alter table(:users) do
      add_if_not_exists :username, :string
      add_if_not_exists :email, :string
      add_if_not_exists :role, :string, default: "employee"
      add_if_not_exists :hashed_password, :string
    end

    # Add indexes
    create_if_not_exists unique_index(:users, [:email])
    create_if_not_exists unique_index(:users, [:username])

    # Create teams table
    create_if_not_exists table(:teams) do
      add :name, :string, null: false
      add :description, :text

      timestamps(type: :utc_datetime)
    end

    create_if_not_exists unique_index(:teams, [:name])

    # Create users_teams join table
    create_if_not_exists table(:users_teams, primary_key: false) do
      add :user_id, references(:users, on_delete: :delete_all), null: false
      add :team_id, references(:teams, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create_if_not_exists unique_index(:users_teams, [:user_id, :team_id])
    create_if_not_exists index(:users_teams, [:user_id])
    create_if_not_exists index(:users_teams, [:team_id])
  end
end
