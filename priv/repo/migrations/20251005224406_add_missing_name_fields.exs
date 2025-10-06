defmodule GothamTimeManager.Repo.Migrations.AddMissingNameFields do
  use Ecto.Migration

  def change do
    alter table(:users) do
      add_if_not_exists :first_name, :string
      add_if_not_exists :last_name, :string
    end
  end
end
