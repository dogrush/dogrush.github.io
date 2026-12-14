// Keep all contact links available until this module has loaded.
const contactToggle = document.querySelector(".author__toggle");
if (contactToggle) {
  contactToggle.hidden = false;
  contactToggle.addEventListener("click", () => {
    const expanded = contactToggle.getAttribute("aria-expanded") === "true";
    contactToggle.setAttribute("aria-expanded", String(!expanded));
  });
  contactToggle.closest(".author").addEventListener("keydown", event => {
    if (event.key === "Escape" && contactToggle.offsetWidth &&
        contactToggle.getAttribute("aria-expanded") === "true") {
      contactToggle.setAttribute("aria-expanded", "false");
      contactToggle.focus();
    }
  });
}

document.querySelectorAll('.page__content a[href^="http"], .sidebar a[href^="http"]').forEach(link => {
  if (link.hostname !== location.hostname) {
    link.target = "_blank";
    link.rel = "noopener noreferrer";
  }
});
