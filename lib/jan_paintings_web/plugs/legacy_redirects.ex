defmodule JanPaintingsWeb.Plugs.LegacyRedirects do
  @moduledoc """
  Permanently redirects URLs from Jan's old static site to the new pages, such
  as `/BLEKER%20Gerrit%20Cowherd.html`.

  Runs before `JanPaintingsWeb.Plugs.CanonicalHost` in the endpoint and sends
  visitors straight to the canonical host when one is configured, so an old
  link on another hostname takes one redirect, not two.

  Old URLs with no equivalent fall through to the normal 404 page.
  """
  @behaviour Plug

  import Plug.Conn

  # Keys are lowercase, decoded and have no leading slash or extension.
  @pages %{
    "index" => "/",
    "about us2" => "/about",
    "contactus" => "/contact",

    # Old masters
    "vanni giovanni wedding feast at cana" =>
      "/prints/old-masters/vanni-the-wedding-feast-at-cana-after-paolo-veronese",
    "huquier gabriel second livre de vases" =>
      "/prints/old-masters/huquier-second-livre-de-vases-inventes-par-edme-bouchardon-sculpteur-du-roy-the",
    "pencz georg triumph of love" =>
      "/prints/old-masters/pencz-the-triumph-of-love-from-the-six-triumphs-of-petrarch",
    "rosa salvator glaucus and scylla" => "/prints/old-masters/rosa-glaucus-and-scylla",
    "ghisi giorgio allegory on fertility" =>
      "/prints/old-masters/ghisi-jupiter-and-antiope-or-allegory-on-the-fertility-of-the-earth-after-france",
    "bonnet louis marin pemiere feuilles" =>
      "/prints/old-masters/bonnet-premiere-feuille-darabesques-after-carle-first-name-unknown",
    "demarteau gilles portrait of jean baptiste huet" =>
      "/prints/old-masters/demarteau-portrait-of-the-artist-jean-baptiste-huet-after-huet-and-leveille-plat",
    "saint-non jean-claude-richard vue de tivoli" =>
      "/prints/old-masters/saint-non-vue-de-lentree-de-tivoli-et-des-murs-de-la-villa-dest-sic-from-a-set-o",
    "pether william farrier's shop" =>
      "/prints/old-masters/pether-a-farriers-shop-after-joseph-wright-of-derby",
    "weirotter franz nella venuta in roma di mme le comte" =>
      "/prints/old-masters/weirotter-nella-venuta-in-roma-di-madama-le-comte-e-dei-signori-watelet-e-copett",
    "bleker gerrit cowherd" => "/prints/old-masters/bleker-a-cowherd-playing-his-horn",
    "stoop dirk youth leading horse" =>
      "/prints/old-masters/stoop-a-youth-leading-a-reluctant-horse-from-a-set-of-12-horse-subjects",
    "kolbe carl wilhelm recolte des pommes" =>
      "/prints/old-masters/kolbe-la-recolte-des-pommes-an-arcadian-scene-with-figures-picking-apples-after",
    "tiepolo giandomenico head of an old man with book" =>
      "/prints/old-masters/tiepolo-head-of-an-old-man-with-open-book-from-raccolta-de-teste-first-series-of",
    "lebas fireworks and illuminaitions" =>
      "/prints/old-masters/lebas-two-festival-prints-of-the-illuminations-and-fireworks-in-the-city-of-stra",
    "grozer joseph lady seaforth" =>
      "/prints/old-masters/grozer-mrs-h-mackenzie-lady-seaforth-and-child-after-sir-joshua-reynolds",
    "goltzius hendrik apostle james lesser" =>
      "/prints/old-masters/goltzius-the-apostle-james-the-lesser-from-christ-the-twelve-apostles-and-paul-a",
    "heyden remains of a distillery" =>
      "/prints/old-masters/heyden-remains-of-a-turpentine-distillery-from-beschryving-der-nieuwlijks-uitgev",
    "selected old master stock vredeman de vries" =>
      "/prints/old-masters/vredeman-de-vries-by-michael-bir-n-baum-birds-eye-views-of-labyrinths-and-orname",

    # Modern
    "strang william thomas hardy" => "/prints/modern/strang-portrait-of-thomas-hardy",
    "laage wilhelm sur la plage" => "/prints/modern/laage-sur-la-plage-on-the-beach",
    "jeanniot pierre charles monte carlo" =>
      "/prints/modern/jeanniot-scene-in-a-casino-a-monte-carlo",
    "tissot james the return" =>
      "/prints/modern/tissot-the-return-from-the-parable-of-the-prodigal-son-a-set-of-four-plus-title",
    "chahine edgar bois de boulogne" => "/prints/modern/chahine-le-bois-de-boulogne",
    "jongkind jean-barthold view of maaslins" =>
      "/prints/modern/jongkind-view-of-the-town-of-maaslins",
    "bresdin rodolphe armee romaine" => "/prints/modern/bresdin-larmee-romaine",
    "delatenay gaston passerelle" => "/prints/modern/de-latenay-la-passerelle-escaut",
    "villon jacques la pedicure" => "/prints/modern/villon-la-pedicure-from-le-bain-de-minne",
    "baertsoen albert linderlei vu de ma fenetre" =>
      "/prints/modern/baertsoen-linderlei-ghent-vu-de-ma-fenetre",

    # Canadian
    "raine herbert old buildings st paul st montreal" =>
      "/prints/canadian/raine-old-buildings-st-paul-st-montreal-p-q",
    "watson homer horseman on a road" => "/prints/canadian/watson-horseman-on-a-road",
    "martin john road mender" => "/prints/canadian/martin-the-road-mender",
    "neilson henry french canadian village" =>
      "/prints/canadian/neilson-a-french-canadian-village-st-roch-des-aulnaies-from-lislet",
    "greene t g log shack" => "/prints/canadian/greene-the-log-shack",
    "greene shack xl" => "/prints/canadian/greene-the-log-shack",
    "caron paul rooftops and harbour" => "/prints/canadian/caron-rooftops-and-harbour"
  }

  # Old listing pages, e.g. "selected canadian2 A-D" and
  # "Selected Modern Print Stock Eugene Isabey".
  @listings [
    {"selected old master", "/prints/old-masters"},
    {"selected modern", "/prints/modern"},
    {"selected canadian", "/prints/canadian"}
  ]

  @impl true
  def init(opts), do: opts

  @impl true
  def call(%Plug.Conn{method: method} = conn, _opts) when method in ["GET", "HEAD"] do
    case target(conn.request_path) do
      nil ->
        conn

      path ->
        conn
        |> put_resp_header("location", base_url() <> path)
        |> send_resp(:moved_permanently, "")
        |> halt()
    end
  end

  def call(conn, _opts), do: conn

  @doc "Returns the new path for an old request path, or nil."
  def target(request_path) do
    with true <- String.match?(request_path, ~r/\.html?$/i),
         {:ok, decoded} <- decode(request_path) do
      key =
        decoded
        |> String.trim_leading("/")
        |> String.replace(~r/\.html?$/i, "")
        |> String.replace(~r/\s+/u, " ")
        |> String.trim()
        |> String.downcase()

      Map.get(@pages, key) || listing(key)
    else
      _ -> nil
    end
  end

  @doc false
  def pages, do: @pages

  defp listing(key) do
    Enum.find_value(@listings, fn {prefix, path} ->
      if String.starts_with?(key, prefix), do: path
    end)
  end

  # Without a canonical host (development), stay on the current one.
  defp base_url do
    case Application.get_env(:jan_paintings, :canonical_host) do
      host when is_binary(host) and host != "" -> "https://" <> host
      _ -> ""
    end
  end

  # Bots send malformed escapes; those should 404, not raise.
  defp decode(path) do
    decoded = URI.decode(path)
    if String.valid?(decoded), do: {:ok, decoded}, else: :error
  rescue
    ArgumentError -> :error
  end
end
