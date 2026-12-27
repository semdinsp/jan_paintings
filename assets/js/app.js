// If you want to use Phoenix channels, run `mix help phx.gen.channel`
// to get started and then uncomment the line below.
// import "./user_socket.js"

// You can include dependencies in two ways.
//
// The simplest option is to put them in assets/vendor and
// import them using relative paths:
//
//     import "../vendor/some-package.js"
//
// Alternatively, you can `npm install some-package --prefix assets` and import
// them using a path starting with the package name:
//
//     import "some-package"
//
// If you have dependencies that try to import CSS, esbuild will generate a separate `app.css` file.
// To load it, simply add a second `<link>` to your `root.html.heex` file.

// Include phoenix_html to handle method=PUT/DELETE in forms and buttons.
import "phoenix_html"
// Establish Phoenix Socket and LiveView configuration.
import {Socket} from "phoenix"
import {LiveSocket} from "phoenix_live_view"
import {hooks as colocatedHooks} from "phoenix-colocated/jan_paintings"
import topbar from "../vendor/topbar"

const csrfToken = document.querySelector("meta[name='csrf-token']").getAttribute("content")
const liveSocket = new LiveSocket("/live", Socket, {
  longPollFallbackMs: 2500,
  params: {_csrf_token: csrfToken},
  hooks: {...colocatedHooks},
})

// Show progress bar on live navigation and form submits
topbar.config({barColors: {0: "#29d"}, shadowColor: "rgba(0, 0, 0, .3)"})
window.addEventListener("phx:page-loading-start", _info => topbar.show(300))
window.addEventListener("phx:page-loading-stop", _info => topbar.hide())

// connect if there are any LiveViews on the page
liveSocket.connect()

// Print detail gallery: clicking a thumbnail shows it as the main image and
// points "View larger" and the main image's link at it. Without JS, thumbnails link to the image itself.
document.addEventListener("click", event => {
  const thumb = event.target.closest("[data-gallery-src]")
  if (!thumb) return
  event.preventDefault()

  document.getElementById("print-main-image").src = thumb.dataset.gallerySrc
  const larger = document.getElementById("print-view-larger")
  if (larger) larger.href = thumb.dataset.galleryLarge
  const mainLink = document.getElementById("print-main-link")
  if (mainLink) mainLink.href = thumb.dataset.galleryLarge

  document.querySelectorAll("[data-gallery-src]").forEach(t => {
    t.setAttribute("aria-current", t === thumb ? "true" : "false")
  })
})

// Print detail "View larger" (the button or the main image): shows the larger
// image in a full-screen dialog, closed with its Close button, Esc, or a tap
// on or beside the image. Without JS the links open the image itself.
document.addEventListener("click", event => {
  const dialog = document.getElementById("print-lightbox")
  if (!dialog) return

  const opener = event.target.closest("[data-lightbox]")
  if (opener) {
    event.preventDefault()
    const image = document.getElementById("print-lightbox-image")
    if (image.getAttribute("src") !== opener.href) {
      document.getElementById("print-lightbox-watermark")?.removeAttribute("data-placed")
      image.src = opener.href
    }
    dialog.showModal()
    placeLightboxWatermark()
  } else if (event.target === dialog || event.target.matches(".print-lightbox-stage, .print-lightbox-image")) {
    dialog.close()
  }
})

// Puts the watermark just inside the right edge of the larger image as drawn, a
// fifth of the image's height up from its bottom edge. The image fills the
// stage with object-fit: contain, so its visible edges are worked out from its
// natural size.
function placeLightboxWatermark() {
  const image = document.getElementById("print-lightbox-image")
  const mark = document.getElementById("print-lightbox-watermark")
  if (!image || !mark || !image.complete || !image.naturalWidth || !image.clientWidth) return

  const scale = Math.min(image.clientWidth / image.naturalWidth, image.clientHeight / image.naturalHeight)
  const drawnRight = image.offsetLeft + (image.clientWidth + image.naturalWidth * scale) / 2
  const drawnHeight = image.naturalHeight * scale
  const drawnBottom = image.offsetTop + (image.clientHeight + drawnHeight) / 2
  const inset = 12

  mark.style.right = `${image.offsetParent.clientWidth - drawnRight + inset}px`
  mark.style.bottom = `${image.offsetParent.clientHeight - drawnBottom + drawnHeight / 5}px`
  mark.setAttribute("data-placed", "")
}

// Image load events don't bubble, so listen in the capture phase.
document.addEventListener("load", event => {
  if (event.target.id === "print-lightbox-image") placeLightboxWatermark()
}, true)
window.addEventListener("resize", placeLightboxWatermark)

// About page museum clients: the button shows the rest of the list, or only
// the first three again.
document.addEventListener("click", event => {
  const toggle = event.target.closest("#about-clients-toggle")
  if (!toggle) return

  const list = document.getElementById("about-clients-list")
  const expand = list.hasAttribute("data-collapsed")
  list.toggleAttribute("data-collapsed", !expand)
  toggle.setAttribute("aria-expanded", String(expand))
})

// expose liveSocket on window for web console debug logs and latency simulation:
// >> liveSocket.enableDebug()
// >> liveSocket.enableLatencySim(1000)  // enabled for duration of browser session
// >> liveSocket.disableLatencySim()
window.liveSocket = liveSocket

// The lines below enable quality of life phoenix_live_reload
// development features:
//
//     1. stream server logs to the browser console
//     2. click on elements to jump to their definitions in your code editor
//
if (process.env.NODE_ENV === "development") {
  window.addEventListener("phx:live_reload:attached", ({detail: reloader}) => {
    // Enable server log streaming to client.
    // Disable with reloader.disableServerLogs()
    reloader.enableServerLogs()

    // Open configured PLUG_EDITOR at file:line of the clicked element's HEEx component
    //
    //   * click with "c" key pressed to open at caller location
    //   * click with "d" key pressed to open at function component definition location
    let keyDown
    window.addEventListener("keydown", e => keyDown = e.key)
    window.addEventListener("keyup", _e => keyDown = null)
    window.addEventListener("click", e => {
      if(keyDown === "c"){
        e.preventDefault()
        e.stopImmediatePropagation()
        reloader.openEditorAtCaller(e.target)
      } else if(keyDown === "d"){
        e.preventDefault()
        e.stopImmediatePropagation()
        reloader.openEditorAtDef(e.target)
      }
    }, true)

    window.liveReloader = reloader
  })
}

