defmodule JanPaintingsWeb.Plugs.LegacyRedirectsTest do
  # Not async: some tests set the global :canonical_host.
  use JanPaintingsWeb.ConnCase

  alias JanPaintingsWeb.Plugs.LegacyRedirects

  setup do
    previous = Application.get_env(:jan_paintings, :canonical_host)
    Application.delete_env(:jan_paintings, :canonical_host)

    on_exit(fn ->
      if previous,
        do: Application.put_env(:jan_paintings, :canonical_host, previous),
        else: Application.delete_env(:jan_paintings, :canonical_host)
    end)
  end

  defp location(conn), do: get_resp_header(conn, "location")

  test "every old page leads to a page that exists", %{conn: conn} do
    for {old, new} <- LegacyRedirects.pages() do
      redirected = get(conn, "/" <> URI.encode(old) <> ".html")
      assert redirected.status == 301, "#{old} was not redirected"
      assert location(redirected) == [new]
      assert conn |> get(new) |> Map.fetch!(:status) == 200, "#{new} does not exist"
    end
  end

  test "ignores case, extra spaces and the .htm spelling" do
    bleker = "/prints/old-masters/bleker-a-cowherd-playing-his-horn"

    assert LegacyRedirects.target("/BLEKER%20Gerrit%20Cowherd.html") == bleker
    assert LegacyRedirects.target("/BLEKER%20%20Gerrit%20Cowherd%20.HTM") == bleker
    assert LegacyRedirects.target("/PETHER%20William%20Farrier%27s%20Shop.html") =~ "pether-a-far"
  end

  test "sends old listing pages to their category" do
    assert LegacyRedirects.target("/selected%20canadian2%20A-D.html") == "/prints/canadian"

    assert LegacyRedirects.target("/Selected%20Modern%20Print%20Stock%20Eugene%20Isabey.html") ==
             "/prints/modern"

    assert LegacyRedirects.target("/Selected%20Old%20Master%20Stock.html") ==
             "/prints/old-masters"
  end

  test "goes straight to the canonical host from any hostname", %{conn: conn} do
    Application.put_env(:jan_paintings, :canonical_host, "janjohnsonprints.com")
    conn = conn |> Map.put(:host, "www.janjohnsonprints.com") |> get("/ContactUs.html")

    assert conn.status == 301
    assert location(conn) == ["https://janjohnsonprints.com/contact"]
  end

  test "redirects HEAD but not POST", %{conn: conn} do
    assert conn |> head("/ContactUs.html") |> location() == ["/contact"]
    assert conn |> post("/ContactUs.html") |> Map.fetch!(:status) == 404
  end

  test "leaves unknown, malformed and current paths alone", %{conn: conn} do
    assert conn |> get("/No%20Such%20Print.html") |> Map.fetch!(:status) == 404

    for path <- ["/bad%zz.html", "/%ff.html", "/about", "/", "/prints/modern", "/index"] do
      assert LegacyRedirects.target(path) == nil
    end
  end
end
