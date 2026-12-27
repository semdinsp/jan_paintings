defmodule JanPaintingsWeb.ErrorHTMLTest do
  use JanPaintingsWeb.ConnCase, async: true

  # Bring render_to_string/4 for testing custom views
  import Phoenix.Template, only: [render_to_string: 4]

  test "renders a branded 404 page with links back into the site" do
    html = render_to_string(JanPaintingsWeb.ErrorHTML, "404", "html", [])
    assert html =~ ~r/<h1[^>]*>Website being updated<\/h1>/
    refute html =~ "Page not found"
    assert html =~ ~s(href="/prints")
    assert html =~ ~s(href="/contact")
  end

  test "without suggestions the 404 page asks visitors to browse or contact us" do
    html = render_to_string(JanPaintingsWeb.ErrorHTML, "404", "html", [])
    assert html =~ "browse the website"
    refute html =~ "Click on an image"
  end

  test "the 404 page has a search box that searches the print list" do
    html = render_to_string(JanPaintingsWeb.ErrorHTML, "404", "html", [])
    assert html =~ ~r{<form[^>]*id="not-found-search"[^>]*action="/prints"[^>]*method="get"}
    assert html =~ ~s(name="q")
  end

  test "renders a branded 500 page" do
    html = render_to_string(JanPaintingsWeb.ErrorHTML, "500", "html", [])
    assert html =~ ~r/<h1[^>]*>Something went wrong<\/h1>/
    assert html =~ "mailto:jan@janjohnsonprints.com"
  end

  test "other statuses fall back to the plain status message" do
    assert render_to_string(JanPaintingsWeb.ErrorHTML, "403", "html", []) == "Forbidden"
  end

  test "an unknown URL gets the 404 page inside the full site layout", %{conn: conn} do
    body = conn |> get("/no-such-page") |> html_response(404)

    assert body =~ "<!DOCTYPE html>"
    assert body =~ ~s(/assets/css/app.css)
    assert body =~ ~r/<nav[^>]*aria-label="Main"/
    assert body =~ "Website being updated"
  end

  describe "related prints on the 404 page" do
    # Exact old URLs are redirected (see LegacyRedirects); this one is cut short.
    test "an old site URL that isn't redirected suggests the print it named", %{conn: conn} do
      body =
        conn
        |> get("/BOYVIN%20Rene%20Queen%20Ino.html")
        |> html_response(404)

      assert body =~ ~s(id="related-prints")
      assert body =~ "Click on an image for the full description"
      assert body =~ ~s(href="/prints/old-masters/boyvin-queen-ino-addressing)
    end

    # PrintController raises its 404, which the test adapter re-raises, so the
    # rendered page comes from assert_error_sent.
    test "a stale print link suggests related prints", %{conn: conn} do
      {404, _headers, body} =
        assert_error_sent 404, fn ->
          get(conn, "/prints/old-masters/dusart-fiddler-in-an-old-inn")
        end

      assert body =~ ~s(href="/prints/old-masters/dusart-fiddler-in-an-inn")
    end

    test "no related prints leaves the section out", %{conn: conn} do
      for path <- ["/no-such-page-xyzzy", "/.html", "/wp-login.php"] do
        body = conn |> get(path) |> html_response(404)
        assert body =~ "Website being updated"
        refute body =~ "related-prints"
      end

      {404, _headers, body} =
        assert_error_sent 404, fn -> get(conn, "/prints/old-masters/zzqx") end

      refute body =~ "related-prints"
    end

    test "adversarial URLs still get a plain 404 page" do
      for path <- [
            "/%",
            "/%zz%E0%A4%A",
            "/%FF%FE%C3",
            "/%3Cscript%3Ealert(1)%3C%2Fscript%3E",
            "/'%20OR%201=1;--",
            "/%2e%2e/%2e%2e/etc/passwd",
            "/%00",
            "/" <> String.duplicate("a", 5_000)
          ] do
        body = build_conn() |> get(path) |> html_response(404)
        assert body =~ "Website being updated", "no 404 page for #{inspect(path)}"
        refute body =~ "related-prints", "unexpected suggestions for #{inspect(path)}"
        refute body =~ "<script>alert"
      end
    end

    test "matched words from the URL are never echoed into the page", %{conn: conn} do
      body = conn |> get("/BOYVIN%3Cscript%3Ealert(1)%3C%2Fscript%3E") |> html_response(404)
      assert body =~ ~s(id="related-prints")
      refute body =~ "<script>alert"
    end

    test "a failing lookup logs a warning and gives no suggestions" do
      assigns = %{conn: %Plug.Conn{method: "GET", request_path: "/boyvin"}}
      parent = self()

      # A bare spawn has no $callers, so the Ecto sandbox refuses it a
      # connection and the lookup raises, as it would with the database down.
      log =
        ExUnit.CaptureLog.capture_log(fn ->
          spawn(fn ->
            send(parent, {:related, JanPaintingsWeb.ErrorHTML.related_prints(assigns)})
          end)

          assert_receive {:related, []}, 5_000
        end)

      assert log =~ "404 suggestions failed"
    end

    test "only GET requests get suggestions" do
      assert JanPaintingsWeb.ErrorHTML.related_prints(%{
               conn: %Plug.Conn{method: "POST", request_path: "/boyvin"}
             }) == []

      assert JanPaintingsWeb.ErrorHTML.related_prints(%{}) == []
    end
  end
end
