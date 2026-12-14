// Priority navigation: keep the site title visible and move trailing links into a disclosure.
(() => {
  const nav = document.getElementById("site-nav");
  if (!nav) return;

  const links = nav.querySelector(".visible-links");
  const button = nav.querySelector(".greedy-nav__toggle");
  const menu = nav.querySelector(".hidden-links");

  function setExpanded(open) {
    button.setAttribute("aria-expanded", String(open));
    menu.classList.toggle("hidden", !open);
  }

  function updateNav() {
    const focused = document.activeElement;

    // Measure fresh at each breakpoint. Flex layout reserves the button's actual width.
    links.append(...menu.children);
    button.classList.add("hidden");
    if (links.scrollWidth > links.clientWidth) {
      button.classList.remove("hidden");
      while (links.childElementCount > 1 && links.scrollWidth > links.clientWidth) {
        menu.prepend(links.lastElementChild);
      }
    }

    if (!menu.childElementCount) {
      button.classList.add("hidden");
      setExpanded(false);
    }

    // Moving a focused link between lists can drop keyboard focus.
    if (focused === button && button.classList.contains("hidden")) {
      links.lastElementChild.querySelector("a").focus();
    } else if (menu.contains(focused) && menu.classList.contains("hidden")) {
      button.focus();
    } else if (nav.contains(focused) && focused !== document.activeElement) {
      focused.focus();
    }
  }

  button.addEventListener("click", () => setExpanded(menu.classList.contains("hidden")));
  nav.addEventListener("keydown", event => {
    if (event.key === "Escape" && !menu.classList.contains("hidden")) {
      setExpanded(false);
      button.focus();
    }
  });

  function dismiss(event) {
    if (!button.contains(event.target) && !menu.contains(event.target)) setExpanded(false);
  }
  document.addEventListener("click", dismiss);
  document.addEventListener("focusin", dismiss);

  nav.classList.add("is-ready");
  updateNav();
  if (window.ResizeObserver) {
    new ResizeObserver(updateNav).observe(nav);
  } else {
    window.addEventListener("resize", updateNav);
  }
  if (document.fonts) document.fonts.ready.then(updateNav);
})();
