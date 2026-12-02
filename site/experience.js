(() => {
  "use strict";
  const root = document.documentElement;
  const chapters = [...document.querySelectorAll(".chapter")];
  const house = document.querySelector(".house-plane");
  const houseMap = document.querySelector(".house-map");
  const shelter = document.querySelector("#abrigo");
  const radio = document.querySelector("#radio");
  const reduced = matchMedia("(prefers-reduced-motion: reduce)");
  const finePointer = matchMedia("(hover: hover) and (pointer: fine)");
  const soundButton = document.querySelector(".sound-toggle");
  const sound = window.ShelterSound ? new window.ShelterSound() : null;
  const objects = {
    mesa: [
      "Mesa de trabalho",
      "Organizar pistas e preparar a próxima expedição.",
      "wood",
    ],
    cama: [
      "Cama",
      "Descansar entre as expedições e retomar a rotina do abrigo.",
      "fabric",
    ],
    estoque: ["Estoque", "Guardar os recursos que ficam no abrigo.", "wood"],
    inventario: [
      "Inventário",
      "Escolher o que levar para a próxima saída.",
      "fabric",
    ],
    cozinha: ["Cozinha", "Preparar alimentos e manter a rotina.", "metal"],
  };
  const entries = [...document.querySelectorAll(".journal-transcript h3")].map(
    (title) => ({
      title: title.textContent,
      text: title.nextElementSibling.textContent,
    }),
  );
  const stations = [
    [
      "88.3",
      "Expedições",
      "A campanha é contínua. Cada saída busca recursos e pistas; o retorno ao abrigo faz parte da progressão.",
    ],
    [
      "94.6",
      "Abrigo",
      "Mesa, cama, estoque, inventário e cozinha são ideias de interação em avaliação para o jogo.",
    ],
    [
      "101.7",
      "Projeto",
      "STILL HUMAN é um projeto acadêmico individual de Guilherme Amaral, estudante de Sistemas de Informação da UEA.",
    ],
  ];
  let pageIndex = 0;
  let stationIndex = 0;
  let frame = 0;
  let geometry = [];
  let scrollDirty = true;
  let activeSection = "";
  let houseRect;
  let panX = 0,
    panY = 0,
    targetX = 0,
    targetY = 0;
  const clamp = (value, min, max) => Math.max(min, Math.min(max, value));
  const play = (kind) => sound?.play(kind);
  const popover = document.querySelector("#object-popover");
  let activeObject = null;
  function closePopover() {
    popover.hidden = true;
    if (activeObject) activeObject.setAttribute("aria-pressed", "false");
    activeObject = null;
  }
  popover
    .querySelector(".popover-close")
    .addEventListener("click", closePopover);
  document.addEventListener("keydown", (event) => {
    if (event.key === "Escape" && activeObject) {
      const previous = activeObject;
      closePopover();
      previous.focus();
    }
  });
  document.addEventListener("click", (event) => {
    if (
      activeObject &&
      !popover.contains(event.target) &&
      !event.target.closest("[data-object]")
    )
      closePopover();
  });

  function animate(element, name) {
    element.classList.remove(name);
    if (!reduced.matches)
      requestAnimationFrame(() => element.classList.add(name));
  }

  document.querySelectorAll("[data-object]").forEach((button) => {
    button.addEventListener("click", () => {
      const [title, description, effect] = objects[button.dataset.object];
      document
        .querySelectorAll("[data-object]")
        .forEach((other) =>
          other.setAttribute("aria-pressed", String(other === button)),
        );
      if (activeObject === button) {
        closePopover();
        return;
      }
      activeObject = button;
      button.setAttribute("aria-pressed", "true");
      document.querySelector("#popover-title").textContent = title;
      document.querySelector("#popover-description").textContent = description;
      popover.hidden = false;
      const mapRect = houseMap.getBoundingClientRect();
      const buttonRect = button.getBoundingClientRect();
      const left = Math.max(
        8,
        Math.min(
          mapRect.width - popover.offsetWidth - 8,
          buttonRect.right - mapRect.left + 8,
        ),
      );
      const top = Math.max(
        8,
        Math.min(
          mapRect.height - popover.offsetHeight - 8,
          buttonRect.top - mapRect.top,
        ),
      );
      popover.style.left = `${left}px`;
      popover.style.top = `${top}px`;
      house.style.setProperty(
        "--object-x",
        button.style.getPropertyValue("--x"),
      );
      house.style.setProperty(
        "--object-y",
        button.style.getPropertyValue("--y"),
      );
      play(effect);
    });
  });

  const entry = document.querySelector("#journal-entry");
  const leafLayer = document.querySelector(".page-turn-layer");
  const leaf = document.querySelector(".turning-leaf");
  let pageAnimation = null;

  function setPage(index) {
    document.querySelector("#entry-title").textContent = entries[index].title;
    document.querySelector("#entry-text").textContent = entries[index].text;
  }

  function finishPage(index) {
    pageIndex = index;
    setPage(index);
    leafLayer.hidden = true;
    pageAnimation?.cancel();
    entry.removeAttribute("aria-busy");
    document.querySelector("#page-count").value =
      `${String(index + 1).padStart(2, "0")} / ${String(entries.length).padStart(2, "0")}`;
    document.querySelector('[data-page-step="-1"]').disabled = index === 0;
    document.querySelector('[data-page-step="1"]').disabled =
      index === entries.length - 1;
    pageAnimation = null;
  }

  function turnPage(index) {
    play("paper");
    if (reduced.matches || !leaf.animate) {
      finishPage(index);
      return;
    }
    const forward = index > pageIndex;
    const plane = document
      .querySelector(".journal picture")
      .getBoundingClientRect();
    const rect = entry.getBoundingClientRect();
    const text = entry.cloneNode(true);
    text.removeAttribute("id");
    text.removeAttribute("aria-live");
    text.querySelectorAll("[id]").forEach((node) => node.removeAttribute("id"));
    const visiblePage = entries[forward ? index : pageIndex];
    text.querySelector("h3").textContent = visiblePage.title;
    text.querySelector("p").textContent = visiblePage.text;
    Object.assign(text.style, {
      left: `${rect.left - (plane.left + plane.width * 0.17)}px`,
      top: `${rect.top - (plane.top + plane.height * 0.17)}px`,
      width: `${rect.width}px`,
    });
    leaf.querySelector(".leaf-back").replaceChildren(text);
    const imprint = document.querySelector(".journal > .journal-imprint");
    const mark = imprint.cloneNode(true);
    const markRect = imprint.getBoundingClientRect();
    Object.assign(mark.style, {
      left: `${markRect.left - (plane.left + plane.width * 0.5)}px`,
      top: `${markRect.top - (plane.top + plane.height * 0.17)}px`,
      width: `${markRect.width}px`,
    });
    leaf.querySelector(".leaf-front").replaceChildren(mark);
    entry.setAttribute("aria-busy", "true");
    if (!forward) setPage(index);
    leafLayer.hidden = false;
    pageAnimation = leaf.animate(
      [
        { transform: `rotateY(${forward ? 0 : -180}deg)` },
        { transform: `rotateY(${forward ? -180 : 0}deg)` },
      ],
      { duration: 720, easing: "cubic-bezier(.35,.08,.2,1)", fill: "forwards" },
    );
    pageAnimation.onfinish = () => finishPage(index);
  }

  window.addEventListener("resize", () => pageAnimation?.finish());
  reduced.addEventListener("change", () => pageAnimation?.finish());
  document.querySelectorAll("[data-page-step]").forEach((button) => {
    button.addEventListener("click", () => {
      const nextPage = clamp(
        pageIndex + Number(button.dataset.pageStep),
        0,
        entries.length - 1,
      );
      if (nextPage === pageIndex || pageAnimation) return;
      turnPage(nextPage);
    });
  });

  function tune(index) {
    index = clamp(Number(index), 0, stations.length - 1);
    if (index === stationIndex) return;
    stationIndex = index;
    const [frequency, title, text] = stations[index];
    document.querySelector("#frequency").value = frequency;
    document.querySelector("#station-title").textContent = title;
    document.querySelector("#station-text").textContent = text;
    const slider = document.querySelector("#frequency-slider");
    slider.value = index;
    slider.setAttribute(
      "aria-valuetext",
      `${frequency.replace(".", ",")} FM, ${title}`,
    );
    radio.style.setProperty("--tune", `${index * 50}%`);
    radio.style.setProperty("--dial-angle", `${index * 65 - 65}deg`);
    document
      .querySelectorAll("[data-station]")
      .forEach((button) =>
        button.setAttribute(
          "aria-pressed",
          String(Number(button.dataset.station) === index),
        ),
      );
    animate(radio, "tuning");
    play("tune");
    sound?.retune();
  }
  document
    .querySelector("#frequency-slider")
    .addEventListener("input", (event) => tune(event.target.value));
  document
    .querySelectorAll("[data-station]")
    .forEach((button) =>
      button.addEventListener("click", () => tune(button.dataset.station)),
    );
  document
    .querySelector(".radio-dial")
    .addEventListener("click", () =>
      tune((stationIndex + 1) % stations.length),
    );

  if (sound && (window.AudioContext || window.webkitAudioContext)) {
    let autoPending = true;
    const syncSound = () => {
      const enabled = sound.enabled && sound.context?.state === "running";
      soundButton.setAttribute("aria-pressed", String(enabled));
      soundButton.setAttribute(
        "aria-label",
        enabled ? "Desativar som" : "Ativar som",
      );
    };
    const unlock = () => {
      if (!autoPending || !sound.enabled) return;
      sound.context
        .resume()
        .then(() => {
          if (!autoPending || !sound.enabled) return;
          autoPending = false;
          sound.master.gain.setTargetAtTime(
            0.7,
            sound.context.currentTime,
            0.12,
          );
          syncSound();
          sound.scheduleRadio(500);
        })
        .catch(() => {});
    };
    try {
      sound.enabled = true;
      sound.create();
      sound.context.onstatechange = syncSound;
      unlock();
    } catch {
      sound.enabled = false;
      autoPending = false;
    }
    document.addEventListener("pointerdown", unlock, { capture: true });
    document.addEventListener("keydown", unlock, { capture: true });
    soundButton.addEventListener("click", async () => {
      try {
        if (autoPending) {
          autoPending = false;
          sound.enabled = false;
        }
        const enabled = await sound.toggle();
        soundButton.setAttribute("aria-pressed", String(enabled));
        soundButton.setAttribute(
          "aria-label",
          enabled ? "Desativar som" : "Ativar som",
        );
      } catch {
        soundButton.disabled = true;
        soundButton.setAttribute(
          "aria-label",
          "Som indisponível neste navegador",
        );
        soundButton.title = "Som indisponível neste navegador";
      }
    });
  } else soundButton.hidden = true;

  document
    .querySelectorAll("nav a,.enter-link")
    .forEach((link) => link.addEventListener("click", () => play("switch")));

  function measure() {
    geometry = chapters.map((element) => {
      const rect = element.getBoundingClientRect();
      return {
        element,
        top: rect.top + scrollY,
        bottom: rect.bottom + scrollY,
      };
    });
    houseRect = houseMap.getBoundingClientRect();
    scrollDirty = true;
    schedule();
  }

  function schedule() {
    if (!frame && !document.hidden) frame = requestAnimationFrame(render);
  }

  function render() {
    frame = 0;
    if (document.hidden || !geometry.length) return;
    if (scrollDirty) {
      const middle = scrollY + innerHeight * 0.42;
      const last = geometry[geometry.length - 1];
      const progress = clamp(
        (scrollY + innerHeight * 0.1) /
          (last.top + (last.bottom - last.top) * 0.3),
        0,
        1,
      );
      const shade = (progress * 1).toFixed(3);
      root.style.setProperty("--day-progress", shade);
      let current = geometry[0];
      geometry.forEach((section) => {
        if (middle >= section.top) current = section;
        if (section.bottom > scrollY && section.top < scrollY + innerHeight) {
          section.element.style.setProperty("--shade", shade);
        }
      });
      if (current.element.id !== activeSection) {
        activeSection = current.element.id;
        document.querySelectorAll("nav a").forEach((link) => {
          if (link.hash === `#${activeSection}`)
            link.setAttribute("aria-current", "location");
          else link.removeAttribute("aria-current");
        });
        sound?.setScene(current.element.dataset.soundscape);
      }
      houseRect = houseMap.getBoundingClientRect();
      scrollDirty = false;
    }
    const houseVisible = houseRect.bottom > 0 && houseRect.top < innerHeight;
    if (!houseVisible || reduced.matches) targetX = targetY = 0;
    panX = reduced.matches ? 0 : panX + (targetX - panX) * 0.13;
    panY = reduced.matches ? 0 : panY + (targetY - panY) * 0.13;
    shelter.style.setProperty("--pan-x", `${panX.toFixed(2)}px`);
    shelter.style.setProperty("--pan-y", `${panY.toFixed(2)}px`);
    if (
      houseVisible &&
      !reduced.matches &&
      (Math.abs(targetX - panX) > 0.05 || Math.abs(targetY - panY) > 0.05)
    )
      schedule();
  }

  houseMap.addEventListener(
    "pointermove",
    (event) => {
      if (
        reduced.matches ||
        !finePointer.matches ||
        event.pointerType !== "mouse"
      )
        return;
      if (!houseRect) return;
      targetX = ((event.clientX - houseRect.left) / houseRect.width - 0.5) * 6;
      targetY = ((event.clientY - houseRect.top) / houseRect.height - 0.5) * 6;
      schedule();
    },
    { passive: true },
  );
  houseMap.addEventListener("pointerleave", () => {
    targetX = targetY = 0;
    schedule();
  });
  addEventListener(
    "scroll",
    () => {
      scrollDirty = true;
      schedule();
    },
    { passive: true },
  );
  addEventListener("resize", measure, { passive: true });
  document
    .querySelectorAll("details")
    .forEach((details) => details.addEventListener("toggle", measure));
  reduced.addEventListener("change", () => {
    targetX = targetY = 0;
    schedule();
  });
  document.addEventListener("visibilitychange", () => {
    sound?.visibility();
    if (document.hidden) {
      cancelAnimationFrame(frame);
      frame = 0;
    } else measure();
  });
  if ("IntersectionObserver" in window) {
    const observer = new IntersectionObserver(
      (entries) => {
        entries.forEach((entry) => {
          if (entry.isIntersecting) {
            entry.target.classList.add("is-entered");
            observer.unobserve(entry.target);
          }
        });
      },
      { threshold: 0.15 },
    );
    chapters.forEach((section) => observer.observe(section));
  }
  root.classList.add("enhanced");
  measure();
  if (document.fonts) document.fonts.ready.then(measure);
})();
