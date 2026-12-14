defmodule JanPaintingsWeb.ErrorHTML do
  @moduledoc """
  Error pages for HTML requests (see `render_errors` in config/config.exs).

  404 and 500 have branded pages in error_html/, inside the site layout;
  any other status falls back to its plain status message.
  """
  use JanPaintingsWeb, :html

  require Logger

  import JanPaintingsWeb.PageHTML, only: [print_card: 1, search_form: 1]

  embed_templates "error_html/*"

  def render(template, _assigns) do
    Phoenix.Controller.status_message_from_template(template)
  end

  @doc """
  Prints related to the URL that was not found, for the 404 page (see
  `JanPaintings.Catalog.related_to_path/2`). Only GET requests get them.

  The error page must always render, so a failure here (the database being
  down, say) is logged and gives no suggestions instead of a 500.
  """
  def related_prints(%{conn: %Plug.Conn{method: "GET", request_path: path}}) do
    JanPaintings.Catalog.related_to_path(path)
  rescue
    error ->
      Logger.warning("404 suggestions failed: " <> Exception.message(error))
      []
  catch
    :exit, reason ->
      Logger.warning("404 suggestions failed: " <> inspect(reason))
      []
  end

  def related_prints(_assigns), do: []
end
