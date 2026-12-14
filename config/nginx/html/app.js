// Services proxied by nginx (see ../default.conf)
const SERVICES = [
  {
    name: "Seerr",
    desc: "Request movies & shows",
    href: "/seerr/",
    icon: "/seerr/favicon.ico",
    health: "/seerr/api/v1/status",
  },
  {
    name: "Radarr",
    desc: "Movie collection manager",
    href: "/radarr/",
    icon: "/radarr/Content/Images/Icons/favicon-32x32.png",
    health: "/radarr/ping",
  },
  {
    name: "Sonarr",
    desc: "TV series collection manager",
    href: "/sonarr/",
    icon: "/sonarr/Content/Images/Icons/favicon-32x32.png",
    health: "/sonarr/ping",
  },
  {
    name: "Prowlarr",
    desc: "Indexer manager",
    href: "/prowlarr/",
    icon: "/prowlarr/Content/Images/Icons/favicon-32x32.png",
    health: "/prowlarr/ping",
  },
  {
    name: "qBittorrent",
    desc: "Torrent client",
    href: "/qbt/",
    icon: "/qbt/images/qbittorrent32.png",
    health: "/qbt/api/v2/app/version",
  },
];

const REFRESH_MS = 30_000;
const TIMEOUT_MS = 5_000;

function el(tag, className, text) {
  const node = document.createElement(tag);
  if (className) node.className = className;
  if (text) node.textContent = text;
  return node;
}

function renderCard(service) {
  const li = el("li");
  const a = el("a", "card");
  a.href = service.href;

  const icon = el("span", "icon");
  const img = el("img");
  img.alt = "";
  img.src = service.icon;
  img.onerror = () => icon.replaceChildren(service.name[0]);
  icon.append(img);

  const body = el("span", "body");
  body.append(el("div", "name", service.name), el("div", "desc", service.desc));

  const dot = el("span", "dot");
  dot.title = "Checking…";

  a.append(icon, body, dot);
  li.append(a);
  return { li, dot };
}

// 2xx/3xx/401/403 = up (auth-gated still means reachable); 5xx/network = down
async function check(service, dot) {
  let up;
  try {
    const res = await fetch(service.health, {
      cache: "no-store",
      redirect: "manual",
      signal: AbortSignal.timeout(TIMEOUT_MS),
    });
    up = res.type === "opaqueredirect" || res.status < 400 || res.status === 401 || res.status === 403;
  } catch {
    up = false;
  }
  dot.dataset.status = up ? "up" : "down";
  dot.title = up ? "Up" : "Down";
}

const list = document.getElementById("services");
const cards = SERVICES.map((service) => ({ service, ...renderCard(service) }));
list.append(...cards.map((c) => c.li));

function checkAll() {
  cards.forEach(({ service, dot }) => check(service, dot));
}

checkAll();
setInterval(checkAll, REFRESH_MS);
