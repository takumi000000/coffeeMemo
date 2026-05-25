const artRoot = "assets/";
const countries = {
  ET: {
    name: "エチオピア",
    title: "コーヒー発祥の森の香り",
    coffee: "ジャスミンのような花香、ベルガモットやベリーを思わせる風味が広がります。",
    travel: "森と高地の空気、豆を囲むコーヒーセレモニーの時間を感じてください。",
    art: `${artRoot}country_ethiopia.svg`,
    pin: ["57%", "43%"]
  },
  CO: {
    name: "コロンビア",
    title: "アンデスの斜面と明るい香り",
    coffee: "キャラメルの甘さと柑橘を思わせる鮮やかさを生む山岳のコーヒーです。",
    travel: "緑濃い山あいの町と、谷を渡る雲を思い浮かべる一杯です。",
    art: `${artRoot}country_colombia.svg`,
    pin: ["40%", "47%"]
  },
  GT: {
    name: "グアテマラ",
    title: "火山の大地が育む深み",
    coffee: "火山性土壌が、カカオの深みとすっきりした果実感をもつ豆を育てます。",
    travel: "火山を望む石畳の町、色鮮やかな市場へ立ち寄るような一杯です。",
    art: `${artRoot}country_guatemala.svg`,
    pin: ["38%", "42%"]
  }
};

const entries = [
  { id: 1, bean: "Yirgacheffe Natural", country: "ET", roast: "中浅煎り", date: "2026年5月24日", store: "Kissa Roastery", photos: 2 },
  { id: 2, bean: "Huila Washed", country: "CO", roast: "中煎り", date: "2026年5月20日", store: "Coffee Stand", photos: 1 },
  { id: 3, bean: "Antigua Bourbon", country: "GT", roast: "中深煎り", date: "2026年5月15日", store: "Home Beans", photos: 2 }
];

let state = { screen: "list", entryID: 1, premium: false, modal: false, focused: false, toast: "" };
const app = document.getElementById("app");

function icon(text) {
  return `<span aria-hidden="true">${text}</span>`;
}

function selectedEntry() {
  return entries.find(entry => entry.id === state.entryID);
}

function renderList() {
  return `
    <header class="topbar">
      <div class="title">Coffee Passport</div>
      <div class="toolbar-actions">
        <button class="premium-pill" data-action="premium">✦ Premium</button>
        <button class="icon-button" data-action="new" aria-label="記録を追加">＋</button>
      </div>
    </header>
    <div class="body">
      <div class="journey">
        <strong>今日の一杯から旅へ</strong>
        <span>豆を選ぶと、その故郷まで地球儀が動きます。</span>
      </div>
      <div class="entry-list">
        ${entries.map(entry => {
          const origin = countries[entry.country];
          return `<button class="entry-card" data-entry="${entry.id}">
            <img class="thumb" src="${origin.art}" alt="">
            <span class="entry-copy">
              <strong>${entry.bean}</strong>
              <span class="country">${origin.name}</span>
              <span class="meta">${entry.roast}　${entry.date}</span>
            </span>
            <span class="chevron">›</span>
          </button>`;
        }).join("")}
      </div>
    </div>`;
}

function renderDetail() {
  const entry = selectedEntry();
  const origin = countries[entry.country];
  const limit = state.premium ? 10 : 2;
  return `
    <header class="topbar">
      <button class="back" data-action="back" aria-label="一覧に戻る">‹</button>
      <div class="small-title">${entry.bean}</div>
      <button class="icon-button" data-action="edit" aria-label="編集">⋯</button>
    </header>
    <div class="body">
      <div class="hero">
        <img src="${origin.art}" alt="${origin.name}">
        <span class="hero-badge">${origin.name}</span>
      </div>
      <div class="fact"><span>飲んだ日</span><b>${entry.date}</b></div>
      <div class="fact"><span>焙煎度</span><b>${entry.roast}</b></div>
      <div class="fact"><span>購入店</span><b>${entry.store}</b></div>
      <section class="panel">
        <div class="panel-head"><strong>写真</strong><span>${entry.photos} / ${limit}</span></div>
        <div class="photos">
          <img class="photo" src="${origin.art}" alt="">
          ${entry.photos > 1 ? `<img class="photo" src="${origin.art}" alt="">` : ""}
          ${entry.photos < limit ? `<button class="add-photo" data-action="photo" aria-label="写真を追加">＋</button>` : ""}
        </div>
        ${!state.premium && entry.photos >= 2 ? `<button class="secondary" data-action="premium">🔒 写真を増やすにはプレミアムへ</button>` : ""}
      </section>
      <button class="primary" data-action="globe">🌐 生産国を地球儀で見る</button>
    </div>`;
}

function renderGlobe() {
  const origin = countries[selectedEntry().country];
  return `
    <header class="topbar">
      <button class="back" data-action="detail" aria-label="記録詳細に戻る">‹</button>
      <div class="small-title">豆の故郷</div>
      <span class="icon-button">🌐</span>
    </header>
    <div class="body">
      <div class="map ${state.focused ? "focused" : ""}" style="--pin-x:${origin.pin[0]};--pin-y:${origin.pin[1]}">
        <span class="map-label">${origin.name}</span>
        <div class="earth"></div>
        <div class="marker"></div>
      </div>
      ${state.premium ? `
        <article class="guide">
          <img src="${origin.art}" alt="">
          <h3>${origin.title}</h3>
          <strong>☕ コーヒーの個性</strong>
          <p>${origin.coffee}</p>
          <strong>⌖ 旅の気分</strong>
          <p>${origin.travel}</p>
        </article>` : `
        <section class="locked">
          <div class="book">▣</div>
          <strong>産地ガイドを読む</strong>
          <p>プレミアムでは産地のコーヒー文化と、土地を感じる短い旅のガイドを読めます。</p>
          <button class="primary" data-action="premium">プレミアムを見る</button>
        </section>`}
    </div>`;
}

function renderModal() {
  if (!state.modal) return "";
  return `<div class="modal-backdrop">
    <section class="modal" aria-label="Premium">
      <div class="grabber"></div>
      <h2>旅をもう一歩深く</h2>
      <p class="modal-copy">コーヒーの故郷を知り、記憶をもっと写真で残せます。</p>
      <div class="feature"><b>▣</b> 10か国の産地ガイドを閲覧</div>
      <div class="feature"><b>▧</b> 一杯の記録に最大10枚の写真</div>
      <div class="feature"><b>↻</b> 四半期ごとに拡充されるガイド</div>
      <button class="primary" data-action="subscribe">プレミアムを始める　¥100 / 月</button>
      <button class="secondary" data-action="close">閉じる</button>
    </section>
  </div>`;
}

function render() {
  let body = state.screen === "list" ? renderList() : state.screen === "detail" ? renderDetail() : renderGlobe();
  app.innerHTML = body + renderModal() + (state.toast ? `<div class="toast">${state.toast}</div>` : "");
}

function toast(message) {
  state.toast = message;
  render();
  window.setTimeout(() => {
    state.toast = "";
    render();
  }, 1600);
}

app.addEventListener("click", event => {
  const entryButton = event.target.closest("[data-entry]");
  const actionButton = event.target.closest("[data-action]");
  if (entryButton) {
    state.entryID = Number(entryButton.dataset.entry);
    state.screen = "detail";
    render();
    return;
  }
  if (!actionButton) return;
  switch (actionButton.dataset.action) {
    case "back":
      state.screen = "list";
      render();
      break;
    case "detail":
      state.screen = "detail";
      render();
      break;
    case "globe":
      state.screen = "globe";
      state.focused = false;
      render();
      window.setTimeout(() => {
        state.focused = true;
        render();
      }, 350);
      break;
    case "premium":
      state.modal = true;
      render();
      break;
    case "close":
      state.modal = false;
      render();
      break;
    case "subscribe":
      state.premium = true;
      state.modal = false;
      toast("Premium が有効になりました");
      break;
    case "photo":
      toast("写真を追加しました");
      break;
    case "edit":
      toast("編集画面を開く操作");
      break;
    case "new":
      toast("新しい記録の入力画面を開く操作");
      break;
  }
});

render();
