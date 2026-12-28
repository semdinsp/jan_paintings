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
  #
  # Five old pages are left out because their prints were not on the live site
  # in December 2026 (Beder Streetcar, Brandtner A Crowd of People, Schaefer
  # Wheat Sheaves, Strang Rudyard Kipling no. 2, Tissot A la fenêtre). They get
  # the 404 page, which suggests related prints.
  @pages %{
    "index" => "/",
    "about us2" => "/about",
    "contactus" => "/contact",
    "terms of sale" => "/terms-of-sale",

    # Old masters
    "old masters prints we carry" => "/prints/old-masters",
    "selected old master stock rene boyvin" =>
      "/prints/old-masters/boyvin-queen-ino-addressing-the-farmers-from-a-set-of-26-plates-after-leonard-th",
    "kolbe promenade sur l'eau1000" =>
      "/prints/old-masters/kolbe-la-promenade-sur-leau-garden-with-a-canalboat-after-s-gessner",
    "mignon, jean cassandra 1000" =>
      "/prints/old-masters/mignon-cassandra-stopping-deiphobus-from-killing-their-brother-paris-from-a-set",
    "tiepolo venice1000" =>
      "/prints/old-masters/tiepolo-venice-receiving-neptunes-homage-after-g-b-tiepolo",
    "ghisi giorgio visitation 1000" =>
      "/prints/old-masters/ghisi-the-visitation-after-francesco-salviati",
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
    "abel josef portrait of melchior" =>
      "/prints/old-masters/abel-portrait-of-the-artists-father-melchior-or-self-portrait",
    "beham hans leda and the swan" => "/prints/old-masters/beham-leda-and-the-swan",
    "beham hans sebald the penance of st john chrysostom" =>
      "/prints/old-masters/beham-the-penance-of-st-john-chrysostom",
    "berchem nicolaes shepherd playing a flute" =>
      "/prints/old-masters/berchem-shepherd-playing-a-flute",
    "biscaino bartolomeo the adoration at the manger with two angels" =>
      "/prints/old-masters/biscaino-the-adoration-at-the-manger-with-two-angels-and-five-cherubs",
    "blooteling abraham st paul as an old man" =>
      "/prints/old-masters/blooteling-st-paul-as-an-old-man-after-anthonie-van-dyck",
    "bolswert schelte a wild landscape by moonlight with a hunter" =>
      "/prints/old-masters/bolswert-wild-landscape-by-moonlight-with-a-hunter-and-his-quarry-from-a-set-of",
    "bonnet louis marin map" =>
      "/prints/old-masters/bonnet-a-map-with-battle-positions-in-the-vicinity-of-lille-plate-viii-from-la-d",
    "boyvin rene queen ino addressing the farmers" =>
      "/prints/old-masters/boyvin-queen-ino-addressing-the-farmers-from-a-set-of-26-plates-after-leonard-th",
    "cochin charles-nicolas pere le garcon cabartier" =>
      "/prints/old-masters/cochin-le-garcon-cabartier-after-j-b-s-chardin",
    "coentgen h liber artificiosus" =>
      "/prints/old-masters/coentgen-liber-artificiosus-seven-plates-from-part-2-a-series-of-28-prints-depic",
    "david giovanni death of cleopatra" => "/prints/old-masters/david-the-death-of-cleopatra",
    "david giovanni femme de palestrina" =>
      "/prints/old-masters/david-femme-de-palestrina-from-the-series-of-12-costumed-figures-divers-portrait",
    "david giovanni le perruquier fatigue" =>
      "/prints/old-masters/david-le-perruquier-fatigue-from-the-series-of-12-costumed-figures-divers-portra",
    "de jode pieter petrus francavilla" =>
      "/prints/old-masters/de-jode-petrus-francavilla-or-pierre-francheville-architect-and-sculptor-after-j",
    "delff william jacobsz duke of buckingham" =>
      "/prints/old-masters/delff-george-villiers-first-duke-of-buckingham-statesman-of-charles-i-1592-1628",
    "della bella stefano diverses exercises" =>
      "/prints/old-masters/della-bella-diverses-exercices-de-cavalerie-the-set-of-19-plates-including-title",
    "della bella stefano nouvelles inventions" =>
      "/prints/old-masters/della-bella-nouvelles-inventions-de-cartouches-a-complete-set-of-12",
    "della bella stefano scarron" =>
      "/prints/old-masters/della-bella-frontispiece-for-les-uvres-de-scarron",
    "dietterlin wendel the elder monumental portal" =>
      "/prints/old-masters/dietterlin-monumental-portal-plate-27-from-architectura-von-ausztheilung-symmetr",
    "dietterlin wendel the elder ornate fireplace" =>
      "/prints/old-masters/dietterlin-an-ornate-fireplace-plate-106-from-architectura-von-ausztheilung-symm",
    "dietterlin wendel the elder ornate portal" =>
      "/prints/old-masters/dietterlin-an-ornate-portal-plate-158-from-architectura-von-ausztheilung-symmetr",
    "doetecum piazza with equestrian monument" =>
      "/prints/old-masters/doetecum-a-piazza-with-an-equestrian-monument-from-the-small-book-of-roman-ruins",
    "dollendo zacharias st simon" =>
      "/prints/old-masters/dolendo-st-simon-from-a-series-of-christ-st-paul-and-the-twelve-apostles-after-j",
    "durer albrecht st george slaying the dragon" =>
      "/prints/old-masters/durer-st-george-slaying-the-dragon",
    "dusart cornelis fiddler at an inn" => "/prints/old-masters/dusart-fiddler-in-an-inn",
    "everdingen allaert van story of raynard the fox" =>
      "/prints/old-masters/everdingen-the-story-of-reynard-the-fox-illustrations-to-an-ancient-poem-55-of-a",
    "fontebasso francesco sacrifice of iphigeneia" =>
      "/prints/old-masters/fontebasso-the-sacrifice-of-iphigeneia-from-varii-baccanali-et-istorie-a-set-of",
    "ghisi giorgio visitation" =>
      "/prints/old-masters/ghisi-the-visitation-after-francesco-salviati",
    "hollar wenzel waterhouse by islington" =>
      "/prints/old-masters/hollar-waterhouse-by-islington",
    "kolbe carl wilhelm promenade sur l'eau" =>
      "/prints/old-masters/kolbe-la-promenade-sur-leau-garden-with-a-canalboat-after-s-gessner",
    "lasinio carlo portraits of artisits" =>
      "/prints/old-masters/lasinio-portraits-of-artists-mattia-preti-orazio-riminaldi-carlo-maratta-marco-b",
    "legeay jean-laurent ornate vase with serpentine forms" =>
      "/prints/old-masters/legeay-an-ornate-vase-with-serpentine-forms-in-an-antique-setting-fountains-and",
    "lenotre parterres de broderie" =>
      "/prints/old-masters/le-notre-parterres-de-broderie-a-set-of-ten-etchings-reverse-copies-of-anonymous",
    "lorrain louis-joseph judgement of solomon" =>
      "/prints/old-masters/lorrain-the-judgement-of-solomon-after-jean-francois-de-troy",
    "matham jacob mercury and pallas athena" =>
      "/prints/old-masters/matham-jacob-mercury-and-pallas-athena-from-a-set-of-eight-after-hendrik-goltziu",
    "mauperche henri parable of the prodigal son" =>
      "/prints/old-masters/mauperche-the-parable-of-the-prodigal-son-set-in-landscapes-with-renaissance-arc",
    "mcardell james george duke of buckingham" =>
      "/prints/old-masters/mcardell-george-duke-of-buckingham-and-his-brother-francis-after-anthonie-van-dy",
    "mcardell james rubens and family" =>
      "/prints/old-masters/mcardell-rubens-with-his-wife-and-child-after-a-painting-by-rubens",
    "mignon jean ornamental term" =>
      "/prints/old-masters/mignon-an-ornamental-term-in-the-form-of-a-sphinx-with-a-crescent-moon-on-her-he",
    "mignon, jean cassandra" =>
      "/prints/old-masters/mignon-cassandra-stopping-deiphobus-from-killing-their-brother-paris-from-a-set",
    "muller jan flight into egypt" =>
      "/prints/old-masters/muller-jan-harmensz-the-rest-on-the-flight-into-egypt",
    "ostade adriaen van the concert" => "/prints/old-masters/ostade-the-concert",
    "ostade adriaen van the family" => "/prints/old-masters/ostade-the-family",
    "pencz georg tactus" => "/prints/old-masters/pencz-tactus-touch-from-the-five-senses",
    "pencz georg triumph of death" =>
      "/prints/old-masters/pencz-the-triumph-of-death-from-the-six-triumphs-of-petrarch",
    "pillement jean-baptiste cahier de six baraques chinoises" =>
      "/prints/old-masters/pillement-cahier-de-six-baraques-chinoises",
    "piranesi g b forum romanum" =>
      "/prints/old-masters/piranesi-a-corner-of-the-forum-romanum-with-the-temple-of-castor-and-pollux-and",
    "piranesi g b tombs piso licinianus" =>
      "/prints/old-masters/piranesi-the-tombs-attributed-to-piso-licinianus-and-the-cornelii-on-the-appian",
    "potter paulus shepherd" => "/prints/old-masters/potter-the-shepherd",
    "preissler valentin daniel portrait of johann preissler" =>
      "/prints/old-masters/preissler-portrait-of-the-painter-johann-justin-preissler-1698-1771-after-a-self",
    "ricci marco landscape with equestrian monument" =>
      "/prints/old-masters/ricci-landscape-with-equestrian-monument",
    "ricci marco ruins with a sphinx" =>
      "/prints/old-masters/ricci-classical-ruins-with-a-sphinx-a-temple-and-a-gothic-churcht",
    "sadeler aegidiusportrait of maerten devos" =>
      "/prints/old-masters/sadeler-portrait-of-maerten-de-vos-after-joseph-heinz",
    "sadeler aegidus tower and mill" =>
      "/prints/old-masters/sadeler-landscape-with-a-round-tower-and-a-mill-from-a-set-of-four-after-rolant",
    "saenredam jan adam and eve" =>
      "/prints/old-masters/saenredam-adam-and-eve-forced-to-labour-plate-5-from-the-six-plate-series-histor",
    "saenredam jan four seasons" =>
      "/prints/old-masters/saenredam-the-four-seasons-a-set-of-four-after-hendrik-goltzius",
    "saenredam portrait of hogerbeets" =>
      "/prints/old-masters/saenredam-portrait-of-pieter-ho-o-gerbeets-1542-99-a-dutch-scholar-poet-and-phys",
    "sirani giovanni judith with head of holofernes" =>
      "/prints/old-masters/sirani-judith-with-the-head-of-holofernes-after-guido-reni",
    "smith john self portrait" =>
      "/prints/old-masters/smith-self-portrait-after-a-portrait-painting-by-g-kneller",
    "stock andries adoration of the shepherds" =>
      "/prints/old-masters/stock-the-adoration-of-the-shepherds-after-abraham-bloemaert",
    "strada vespasiano mystic marriage of st catherine" =>
      "/prints/old-masters/strada-the-mystic-marriage-of-st-catherine",
    "tiepolo giandomenico oriental head in profile" =>
      "/prints/old-masters/tiepolo-oriental-head-in-profile-to-the-right-from-the-second-series-of-thirty-h",
    "tiepolo giandomenico venice receiving neptune" =>
      "/prints/old-masters/tiepolo-venice-receiving-neptunes-homage-after-g-b-tiepolo",
    "van vliet amorous couples" => "/prints/old-masters/van-vliet-two-amorous-couples-at-an-inn",
    "velde jan van de ii ruins of a roman amphitheatre" =>
      "/prints/old-masters/velde-ruins-of-a-roman-amphitheatre-from-a-set-of-sixteen-landscapes",
    "velde jan van de ii winter landscape with tower" =>
      "/prints/old-masters/velde-a-winter-landscape-with-a-square-tower-used-as-an-inn",
    "verboom adriaen house among trees" =>
      "/prints/old-masters/verboom-a-house-among-trees-or-the-hamlet",
    "vico roman women" =>
      "/prints/old-masters/vico-two-roman-female-statues-one-a-priestess-from-a-series-of-three-plates-of-t",
    "vredeman de vries hans labyrinths" =>
      "/prints/old-masters/vredeman-de-vries-by-michael-bir-n-baum-birds-eye-views-of-labyrinths-and-orname",
    "waterloo, anthonie two men seated on road" =>
      "/prints/old-masters/waterloo-two-men-seated-on-a-road-from-a-set-of-six-large-landscapes",

    # Modern
    "selected modern print stock james tissot" =>
      "/prints/modern/tissot-the-return-from-the-parable-of-the-prodigal-son-a-set-of-four-plus-title",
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
    "barth friedrich head of a young man" => "/prints/modern/barth-head-of-a-young-man",
    "besnard albert la robe de soie" => "/prints/modern/besnard-la-robe-de-soie",
    "besnard albert study of a blond girl" => "/prints/modern/besnard-study-of-a-blond-girl",
    "bone muirhead windy night stockholm" => "/prints/modern/bone-windy-night-stockholm",
    "chahine edgar distribution de soupe" =>
      "/prints/modern/chahine-distribution-de-soupe-le-vendredi-3rd-plate",
    "chahine edgar invitation" =>
      "/prints/modern/chahine-invitation-apres-la-parade-grande-planche",
    "chahine edgar la promenade" => "/prints/modern/chahine-la-promenade",
    "chahine edgar mademoiselle souty" => "/prints/modern/chahine-mademoiselle-souty",
    "daubigny charles-francois vendanges" =>
      "/prints/modern/daubigny-les-vendages-souvenir-de-morvan",
    "daumier honore le gout" =>
      "/prints/modern/daumier-le-gout-louie-and-le-toucher-from-les-cinq-sens-three-out-of-the-set-of",
    "daumier honore monseigneur s'ils persistent" =>
      "/prints/modern/daumier-monseigneur-sils-persistent-nous-mettrons-paris-en-etat-de-siege",
    "delcourt maurice place st-georges" => "/prints/modern/delcourt-place-st-georges",
    "desboutin marcellin madame bouquet" =>
      "/prints/modern/desboutin-madame-bouquet-de-la-grye-de-profil-a-droite",
    "deveria achille on entre pas" =>
      "/prints/modern/deveria-on-nentre-pas-an-insert-over-another-scene-fermez-donc-la-porte-justine",
    "dodd francis garden door" =>
      "/prints/modern/dodd-the-garden-door-portrait-of-isabel-dacre-in-mourning-dress",
    "dore gustav a cleric attached by three men" =>
      "/prints/modern/dore-a-cleric-attacked-by-three-men-and-a-dog",
    "gavarni lanterne magique" => "/prints/modern/gavarni-la-lanterne-magique",
    "goeneutte norbert femme a la lanterne" =>
      "/prints/modern/goeneutte-la-femme-a-la-lanterne-marguerite-gachet-daughter-of-dr-paul-ferdinand",
    "goya francisco muchachos al avio" =>
      "/prints/modern/goya-muchachos-al-avio-plate-11-from-los-caprichos-a-set-of-80-plates",
    "griggs frederick syde" => "/prints/modern/griggs-syde",
    "heyman charles cour du vieil hotel dieu paris" =>
      "/prints/modern/heyman-cour-du-vieil-hotel-dieu-paris",
    "isabey eugene donjon de polignac" =>
      "/prints/modern/isabey-donjon-de-polignac-from-voyages-pittoresques-auvergne-volume",
    "isabey eugene eglise de saint nectaire" =>
      "/prints/modern/isabey-eglise-de-saint-nectaire-from-voyages-pittoresques-auvergne-volume",
    "isabey eugene souvenir de bretagne" =>
      "/prints/modern/isabey-souvenir-de-bretagne-plate-4-from-souvenirs",
    "klinger max secession" =>
      "/prints/modern/klinger-secession-cover-plate-for-the-luxury-edition-of-a-portfolio-of-photograv",
    "klinger mother cat" =>
      "/prints/modern/klinger-katze-und-saugende-jungen-mother-cat-with-nursing-kittens",
    "knight laura stella" => "/prints/modern/knight-stella",
    "lepere auguste embarcadere sur la garonne" =>
      "/prints/modern/lepere-embarcadere-sur-la-garonne-bordeaux",
    "maurin charles young woman" =>
      "/prints/modern/maurin-young-woman-in-profile-with-a-striped-dress",
    "muller alfredo devant la rampe" => "/prints/modern/muller-devant-la-rampe",
    "pierre gustave self portrait with pipe" =>
      "/prints/modern/pierre-self-portrait-standing-with-a-pipe",
    "pissarro camille porteuses de fagots" => "/prints/modern/pissarro-porteuses-de-fagots",
    "pissarro camille quai de paris" => "/prints/modern/pissarro-quai-de-paris-a-rouen",
    "rassenfosse armand le nouveau chapeau" => "/prints/modern/rassenfosse-le-nouveau-chapeau",
    "roux marcel death and the maiden" =>
      "/prints/modern/roux-the-child-those-who-ignore-death-or-death-and-the-maiden-from-danse-macabre",
    "schmutzer joachim and keudell" =>
      "/prints/modern/schmutzer-ferdinand-joachim-und-excellenz-v-keudell-musizierend-the-violinist-jo",
    "steinlen theophile association de malfaiteurs" =>
      "/prints/modern/steinlen-association-de-malfaiteurs",
    "strang william george bernard shaw" =>
      "/prints/modern/strang-portrait-of-george-bernard-shaw",
    "vallotton felix derniere nouveaute" => "/prints/modern/vallotton-derniere-nouveaute",
    "vallotton felix theswans" => "/prints/modern/vallotton-les-cignes-the-swans",
    "villon jacques parisienne vue du dos" =>
      "/prints/modern/villon-la-parisienne-vue-du-dos-yvonne-duchamp-seen-from-the-back",
    "vuillard edouard a travers champ" =>
      "/prints/modern/vuillard-a-travers-champ-across-the-fields-from-the-portfolio-paysages-et-interi",

    # Canadian
    "raine herbert old buildings st paul st montreal" =>
      "/prints/canadian/raine-old-buildings-st-paul-st-montreal-p-q",
    "watson homer horseman on a road" => "/prints/canadian/watson-horseman-on-a-road",
    "martin john road mender" => "/prints/canadian/martin-the-road-mender",
    "neilson henry french canadian village" =>
      "/prints/canadian/neilson-a-french-canadian-village-st-roch-des-aulnaies-from-lislet",
    "greene t g log shack" => "/prints/canadian/greene-the-log-shack",
    "greene shack xl" => "/prints/canadian/greene-the-log-shack",
    "caron paul rooftops and harbour" => "/prints/canadian/caron-rooftops-and-harbour",
    "alexander william ramparts quebec" => "/prints/canadian/alexander-ramparts-quebec",
    "armington caroline mosque on the mount of olive" =>
      "/prints/canadian/armington-the-mosque-on-the-mount-of-olives",
    "armington frank sentier a morpoue" => "/prints/canadian/armington-un-sentier-a-morpoue",
    "bieler andre notre dame des victoires" => "/prints/canadian/bieler-notre-dame-des-victoires",
    "buller cecil lovers" => "/prints/canadian/buller-lovers",
    "duguay rodolphe le queteur" => "/prints/canadian/duguay-le-queteur",
    "duguay rodolphe le raqueteur" => "/prints/canadian/duguay-le-raquetteur",
    "fitzgerald lionel arts building" =>
      "/prints/canadian/fitzgerald-arts-building-university-of-manitoba",
    "fitzgerald lionel view of city through window" =>
      "/prints/canadian/fitzgerald-view-of-city-through-a-window",
    "gagnon clarence old windmill st briac" => "/prints/canadian/gagnon-old-windmill-st-briac",
    "gagnon clarence porte de bourgogne" =>
      "/prints/canadian/gagnon-porte-de-bourgogne-moret-sur-loing",
    "goldhamer charles lithographs of ontario" =>
      "/prints/canadian/goldhamer-lithographs-of-ontario-georgian-bay-and-haliburton-a-portfolio-contain",
    "goranson paul s curve on the el" => "/prints/canadian/goranson-s-curve-on-the-el",
    "hornyansky nicholas anxiety" =>
      "/prints/canadian/hornyansky-anxiety-people-on-the-shore-newfoundland",
    "maw samuel santa agnese verona" => "/prints/canadian/maw-santa-agnese-verona",
    "neilson henry dredging the st charles" =>
      "/prints/canadian/neilson-dredging-the-st-charles-river",
    "neilson henry in harbour quebec" => "/prints/canadian/neilson-in-harbour-quebec",
    "neilson henry timber ship quebec" => "/prints/canadian/neilson-timber-ship-quebec",
    "raine herbert chateau de ramezay rear view montreal" =>
      "/prints/canadian/raine-chateau-de-ramezay-rear-view-montreal-p-q",
    "raine herbert cote st and the bank of montreal" =>
      "/prints/canadian/raine-cote-st-and-the-bank-of-montreal-p-q",
    "raine herbert house in a courtyard st vincent" =>
      "/prints/canadian/raine-house-in-a-courtyard-st-vincent-st-montreal-p-q",
    "raine herbert old courtyard montreal" =>
      "/prints/canadian/raine-old-courtyard-st-vincent-st-montreal-p-q-no-2",
    "raine herbert place jacques cartier" =>
      "/prints/canadian/raine-place-jacques-cartier-montreal-p-q-looking-east",
    "raine herbert st paul st looking west" =>
      "/prints/canadian/raine-st-paul-st-looking-west-montreal-p-q",
    "reinblatt moe acrobats" => "/prints/canadian/reinblatt-acrobats",
    "roberts tom st laurence market toronto" =>
      "/prints/canadian/roberts-st-laurence-market-toronto",
    "taylor frederick chamelion" => "/prints/canadian/taylor-the-chamelion-a-garage-in-ottawa",
    "taylor frederick ghitta caiserman pinsky" =>
      "/prints/canadian/taylor-ghitta-caiserman-pinsky"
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
