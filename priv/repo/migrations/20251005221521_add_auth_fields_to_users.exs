defmodule GothamTimeManager.Repo.Migrations.AddAuthFieldsToUsers do
  use Ecto.Migration

  def change do
    alter table(:users) do
      add_if_not_exists :username, :string
      add_if_not_exists :email, :string
      add_if_not_exists :role, :string, default: "employee"
      add_if_not_exists :hashed_password, :string
    end

    create_if_not_exists unique_index(:users, [:email])
    create_if_not_exists unique_index(:users, [:username])
  end
end
