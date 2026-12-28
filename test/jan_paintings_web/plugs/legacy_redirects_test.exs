defmodule JanPaintingsWeb.Plugs.LegacyRedirectsTest do
  # Not async: some tests set the global :canonical_host.
  use JanPaintingsWeb.ConnCase

  alias JanPaintingsWeb.Plugs.LegacyRedirects

  # Old URLs Google requested in December 2026, spelled exactly as it does
  # (typos included), and where each must go.
  @requested """
  /LEPERE Auguste Embarcadere sur la Garonne.html => /prints/modern/lepere-embarcadere-sur-la-garonne-bordeaux
  /DORE Gustav A cleric attached by three men.html => /prints/modern/dore-a-cleric-attacked-by-three-men-and-a-dog
  /CHAHINE Edgar Mademoiselle Souty.html => /prints/modern/chahine-mademoiselle-souty
  /selected moderns2 G-N.html => /prints/modern
  /KOLBE Promenade sur l'eau1000.html => /prints/old-masters/kolbe-la-promenade-sur-leau-garden-with-a-canalboat-after-s-gessner
  /Terms of sale.html => /terms-of-sale
  /selected moderns2 O-Z.html => /prints/modern
  /PIERRE Gustave Self Portrait with pipe.html => /prints/modern/pierre-self-portrait-standing-with-a-pipe
  /ALEXANDER William Ramparts Quebec.html => /prints/canadian/alexander-ramparts-quebec
  /COENTGEN H Liber Artificiosus.html => /prints/old-masters/coentgen-liber-artificiosus-seven-plates-from-part-2-a-series-of-28-prints-depic
  /DODD Francis Garden Door.html => /prints/modern/dodd-the-garden-door-portrait-of-isabel-dacre-in-mourning-dress
  /DIETTERLIN Wendel the elder Ornate Fireplace.html => /prints/old-masters/dietterlin-an-ornate-fireplace-plate-106-from-architectura-von-ausztheilung-symm
  /BIELER Andre Notre Dame des Victoires.html => /prints/canadian/bieler-notre-dame-des-victoires
  /TAYLOR Frederick Chamelion.html => /prints/canadian/taylor-the-chamelion-a-garage-in-ottawa
  /MULLER Jan Flight into Egypt.html => /prints/old-masters/muller-jan-harmensz-the-rest-on-the-flight-into-egypt
  /LORRAIN Louis-Joseph Judgement of Solomon.html => /prints/old-masters/lorrain-the-judgement-of-solomon-after-jean-francois-de-troy
  /BULLER Cecil Lovers.html => /prints/canadian/buller-lovers
  /NEILSON Henry Dredging the St Charles.html => /prints/canadian/neilson-dredging-the-st-charles-river
  /PISSARRO Camille Porteuses de fagots.html => /prints/modern/pissarro-porteuses-de-fagots
  /Selected Old Master Stock McArdell.html => /prints/old-masters
  /DOLLENDO Zacharias St Simon.html => /prints/old-masters/dolendo-st-simon-from-a-series-of-christ-st-paul-and-the-twelve-apostles-after-j
  /GORANSON Paul S curve on the El.html => /prints/canadian/goranson-s-curve-on-the-el
  /DUGUAY Rodolphe Le Queteur.html => /prints/canadian/duguay-le-queteur
  /LASINIO Carlo Portraits of artisits.html => /prints/old-masters/lasinio-portraits-of-artists-mattia-preti-orazio-riminaldi-carlo-maratta-marco-b
  /MIGNON, Jean Cassandra 1000.html => /prints/old-masters/mignon-cassandra-stopping-deiphobus-from-killing-their-brother-paris-from-a-set
  /ABEL Josef Portrait of Melchior.html => /prints/old-masters/abel-portrait-of-the-artists-father-melchior-or-self-portrait
  /Selected Modern Print Stock Honore Daumier.html => /prints/modern
  /Selected Modern Print Stock James Tissot.html => /prints/modern/tissot-the-return-from-the-parable-of-the-prodigal-son-a-set-of-four-plus-title
  /LEGEAY Jean-Laurent Ornate Vase with serpentine forms.html => /prints/old-masters/legeay-an-ornate-vase-with-serpentine-forms-in-an-antique-setting-fountains-and
  /ISABEY Eugene Eglise de Saint Nectaire.html => /prints/modern/isabey-eglise-de-saint-nectaire-from-voyages-pittoresques-auvergne-volume
  /Selected Modern Print Stock Jacques Villon.html => /prints/modern
  /CHAHINE Edgar Invitation.html => /prints/modern/chahine-invitation-apres-la-parade-grande-planche
  /GOYA Francisco Muchachos al avio.html => /prints/modern/goya-muchachos-al-avio-plate-11-from-los-caprichos-a-set-of-80-plates
  /RICCI Marco Ruins with a Sphinx.html => /prints/old-masters/ricci-classical-ruins-with-a-sphinx-a-temple-and-a-gothic-churcht
  /DAVID Giovanni Death of Cleopatra.html => /prints/old-masters/david-the-death-of-cleopatra
  /Selected Old Master Stock Sadeler.html => /prints/old-masters
  /BLOOTELING Abraham St Paul as an old man.html => /prints/old-masters/blooteling-st-paul-as-an-old-man-after-anthonie-van-dyck
  /Selected Modern Print Stock Albert Besnard.html => /prints/modern
  /DE JODE Pieter Petrus Francavilla.html => /prints/old-masters/de-jode-petrus-francavilla-or-pierre-francheville-architect-and-sculptor-after-j
  /DUSART Cornelis Fiddler at an Inn.html => /prints/old-masters/dusart-fiddler-in-an-inn
  /DAVID Giovanni Le Perruquier fatigue.html => /prints/old-masters/david-le-perruquier-fatigue-from-the-series-of-12-costumed-figures-divers-portra
  /RASSENFOSSE Armand Le Nouveau Chapeau.html => /prints/modern/rassenfosse-le-nouveau-chapeau
  /STRADA Vespasiano Mystic Marriage of St Catherine.html => /prints/old-masters/strada-the-mystic-marriage-of-st-catherine
  /SADELER AegidiusPortrait of Maerten deVos.html => /prints/old-masters/sadeler-portrait-of-maerten-de-vos-after-joseph-heinz
  /ARMINGTON Frank Sentier a Morpoue.html => /prints/canadian/armington-un-sentier-a-morpoue
  /DELLA BELLA Stefano Scarron.html => /prints/old-masters/della-bella-frontispiece-for-les-uvres-de-scarron
  /Selected Modern Stock Vallotton.html => /prints/modern
  /DELLA BELLA Stefano Nouvelles inventions.html => /prints/old-masters/della-bella-nouvelles-inventions-de-cartouches-a-complete-set-of-12
  /BISCAINO Bartolomeo The Adoration at the Manger with two Angels.html => /prints/old-masters/biscaino-the-adoration-at-the-manger-with-two-angels-and-five-cherubs
  /Selected Old Master Stock S Della Bella.html => /prints/old-masters
  /CHAHINE Edgar Distribution de soupe.html => /prints/modern/chahine-distribution-de-soupe-le-vendredi-3rd-plate
  /Selected Modern Print Stock Edgar Chahine.html => /prints/modern
  /VICO Roman women.html => /prints/old-masters/vico-two-roman-female-statues-one-a-priestess-from-a-series-of-three-plates-of-t
  /RICCI Marco Landscape with equestrian monument.html => /prints/old-masters/ricci-landscape-with-equestrian-monument
  /DOETECUM Piazza with Equestrian Monument.html => /prints/old-masters/doetecum-a-piazza-with-an-equestrian-monument-from-the-small-book-of-roman-ruins
  /Selected Canadian Print Stock L L Fitzgerald.html => /prints/canadian
  /RAINE Herbert Cote St and the Bank of Montreal.html => /prints/canadian/raine-cote-st-and-the-bank-of-montreal-p-q
  /COCHIN Charles-Nicolas pere le garcon cabartier.html => /prints/old-masters/cochin-le-garcon-cabartier-after-j-b-s-chardin
  /RAINE Herbert Place Jacques Cartier.html => /prints/canadian/raine-place-jacques-cartier-montreal-p-q-looking-east
  /STEINLEN Theophile Association de malfaiteurs.html => /prints/modern/steinlen-association-de-malfaiteurs
  /Selected Old Master Stock Giovanni David.html => /prints/old-masters
  /GAGNON Clarence Old Windmill St Briac.html => /prints/canadian/gagnon-old-windmill-st-briac
  /DUGUAY Rodolphe Le Raqueteur.html => /prints/canadian/duguay-le-raquetteur
  /KOLBE Carl Wilhelm Promenade sur l'eau.html => /prints/old-masters/kolbe-la-promenade-sur-leau-garden-with-a-canalboat-after-s-gessner
  /MAURIN Charles Young Woman.html => /prints/modern/maurin-young-woman-in-profile-with-a-striped-dress
  /Selected Old Master Stock Bonnet.html => /prints/old-masters
  /Tiepolo Venice1000.html => /prints/old-masters/tiepolo-venice-receiving-neptunes-homage-after-g-b-tiepolo
  /RAINE Herbert Chateau de Ramezay Rear View Montreal.html => /prints/canadian/raine-chateau-de-ramezay-rear-view-montreal-p-q
  /Selected Old Master Stock Carl Wilhelm Kolbe.html => /prints/old-masters
  /KNIGHT Laura Stella.html => /prints/modern/knight-stella
  /TAYLOR Frederick Ghitta Caiserman Pinsky.html => /prints/canadian/taylor-ghitta-caiserman-pinsky
  /selected old master2 C-D.html => /prints/old-masters
  /PILLEMENT Jean-Baptiste Cahier de six baraques Chinoises.html => /prints/old-masters/pillement-cahier-de-six-baraques-chinoises
  /selected canadian2 E-L.html => /prints/canadian
  /GHISI Giorgio Visitation 1000.html => /prints/old-masters/ghisi-the-visitation-after-francesco-salviati
  /CHAHINE Edgar La Promenade.html => /prints/modern/chahine-la-promenade
  /Selected Old Master Stock Rene Boyvin.html => /prints/old-masters/boyvin-queen-ino-addressing-the-farmers-from-a-set-of-26-plates-after-leonard-th
  /old masters prints we carry.html => /prints/old-masters
  """

  # Old URLs with no equivalent print. They must stay 404.
  @no_equivalent """
  /BEATRIZET Nicolas The Death of Meleager.html
  /Cort Horattii 1000 XL.html
  /Fragonard Armoire 1000 XL.html
  /MONOGRAMMIST MG Potiphars Wife.html
  /BRANDTNER Fritz Crowd rejoicing in light.html
  /MARIESCHI Michele Il Bacino.html
  /GAGNON Clarence Vue de Rouen.html
  /SADELER Aegidius Tyrolean Landscape with Hunter.html
  /TISSOT Jacques A la Fenetre.html
  /CORT Cornelis Fight between Horatii and the Curatii.html
  /BEDER Jack Streetcar.html
  """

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

  test "every old URL Google requests takes one redirect, on www and without", %{conn: conn} do
    Application.put_env(:jan_paintings, :canonical_host, "janjohnsonprints.com")
    rows = String.split(@requested, "\n", trim: true)
    assert length(rows) == 78

    for row <- rows, host <- ["janjohnsonprints.com", "www.janjohnsonprints.com"] do
      [old, new] = String.split(row, " => ")
      redirected = conn |> Map.put(:host, host) |> get(URI.encode(old))

      assert redirected.status == 301, "#{old} was not redirected on #{host}"
      assert location(redirected) == ["https://janjohnsonprints.com" <> new]
      # The new page answers directly, so there is no redirect chain.
      final = conn |> Map.put(:host, "janjohnsonprints.com") |> get(new)
      assert final.status == 200, "#{new} does not exist"
    end
  end

  test "old URLs with no equivalent stay 404", %{conn: conn} do
    paths = String.split(@no_equivalent, "\n", trim: true)
    assert length(paths) == 11

    for path <- paths do
      assert conn |> get(URI.encode(path)) |> html_response(404) =~ "Website being updated"
    end
  end

  test "a malformed escape gets the normal 404 page", %{conn: conn} do
    for path <- ["/%ZZ.html", "/%ff.html"] do
      assert conn |> get(path) |> html_response(404) =~ "Website being updated"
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
