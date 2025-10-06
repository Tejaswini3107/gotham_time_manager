# Script for populating the database. You can run it as:
#
#     mix run priv/repo/seeds.exs
#
# Inside the script, you can read and write to any of your
# repositories directly:
#
#     GothamTimeManager.Repo.insert!(%GothamTimeManager.SomeSchema{})
#
# We recommend using the bang functions (`insert!`, `update!`
# and so on) as they will fail if something goes wrong.

alias GothamTimeManager.Repo
alias GothamTimeManager.Accounts.User
alias GothamTimeManager.Teams.Team

# Create admin user if it doesn't exist
admin_email = "admin@gotham.com"

case Repo.get_by(User, email: admin_email) do
  nil ->
    admin_user = %User{
      first_name: "Bruce",
      last_name: "Wayne",
      email: admin_email,
      username: "batman",
      role: "admin",
      hashed_password: Bcrypt.hash_pwd_salt("admin123")
    }

    {:ok, _admin} = Repo.insert(admin_user)
    IO.puts("✅ Admin user created: #{admin_email}")

  _user ->
    IO.puts("ℹ️  Admin user already exists: #{admin_email}")
end

# Create manager user if it doesn't exist
manager_email = "manager@gotham.com"

case Repo.get_by(User, email: manager_email) do
  nil ->
    manager_user = %User{
      first_name: "Alfred",
      last_name: "Pennyworth",
      email: manager_email,
      username: "alfred",
      role: "manager",
      hashed_password: Bcrypt.hash_pwd_salt("manager123")
    }

    {:ok, _manager} = Repo.insert(manager_user)
    IO.puts("✅ Manager user created: #{manager_email}")

  _user ->
    IO.puts("ℹ️  Manager user already exists: #{manager_email}")
end

# Create sample employee user if it doesn't exist
employee_email = "employee@gotham.com"

case Repo.get_by(User, email: employee_email) do
  nil ->
    employee_user = %User{
      first_name: "Dick",
      last_name: "Grayson",
      email: employee_email,
      username: "robin",
      role: "employee",
      hashed_password: Bcrypt.hash_pwd_salt("employee123")
    }

    {:ok, _employee} = Repo.insert(employee_user)
    IO.puts("✅ Employee user created: #{employee_email}")

  _user ->
    IO.puts("ℹ️  Employee user already exists: #{employee_email}")
end

# Create sample teams
["Engineering", "Marketing", "HR", "Finance"]
|> Enum.each(fn team_name ->
  case Repo.get_by(Team, name: team_name) do
    nil ->
      team = %Team{
        name: team_name,
        description: "#{team_name} department"
      }

      {:ok, _team} = Repo.insert(team)
      IO.puts("✅ Team created: #{team_name}")

    _team ->
      IO.puts("ℹ️  Team already exists: #{team_name}")
  end
end)

IO.puts("\n🎉 Database seeded successfully!")
IO.puts("\nDefault users created:")
IO.puts("- Admin: admin@gotham.com / admin123")
IO.puts("- Manager: manager@gotham.com / manager123")
IO.puts("- Employee: employee@gotham.com / employee123")
