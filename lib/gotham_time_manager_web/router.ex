defmodule GothamTimeManagerWeb.Router do
  use GothamTimeManagerWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {GothamTimeManagerWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
    plug CORSPlug, origin: "*", headers: ["content-type", "x-csrf-token", "authorization"]
  end

  pipeline :authenticated do
    plug GothamTimeManager.Auth.Pipeline
  end

  pipeline :admin_only do
    plug GothamTimeManager.Auth.Authorize, ["admin"]
  end

  pipeline :manager_or_admin do
    plug GothamTimeManager.Auth.Authorize, ["manager", "admin"]
  end

  scope "/", GothamTimeManagerWeb do
    pipe_through :browser

    get "/", PageController, :home
  end

  # Public API routes (no authentication required)
  scope "/api/auth", GothamTimeManagerWeb do
    pipe_through :api

    post "/register", AuthController, :register
    post "/login", AuthController, :login
    post "/logout", AuthController, :logout
  end

  # Protected API routes (authentication required)
  scope "/api", GothamTimeManagerWeb do
    pipe_through [:api, :authenticated]

    # User profile management
    get "/me", AuthController, :me
    put "/profile", AuthController, :update_profile
    post "/change-password", AuthController, :change_password

    # Users (with role-based access)
    resources "/users", UserController, except: [:create]
    put "/users/:id/role", UserController, :update_role

    # Tasks
    resources "/tasks", TaskController
    get "/tasks/users/:user_id", TaskController, :by_user

    # Teams
    resources "/teams", TeamController
    post "/teams/:id/users", TeamController, :add_users
    delete "/teams/:id/users", TeamController, :remove_users
  end

  # Admin-only routes
  scope "/api/admin", GothamTimeManagerWeb do
    pipe_through [:api, :authenticated, :admin_only]

    # Admin user management
    post "/users", UserController, :create
    delete "/users/:id", UserController, :delete
  end
end
