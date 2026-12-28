# =========================================================================
# 03_GERAR_HTML.R — Dashboard estático bilíngue (PT/EN):
# - Categoria "focus" renomeada para "Expectativas" / "Expectations"
#   e exibida em uma única tabela selecionável com gráfico e CSV.
# - Itens percentuais mantêm "%" ao lado (taxa_pp, taxa_anual, var_mensal, etc.).
# - Níveis sem "%" (nivel sem decimais; nivel_dec com 2 decimais).
# =========================================================================

gerar_html_dashboard <- function(payload, caminho_saida = "docs/index.html") {
  dir_out <- dirname(caminho_saida)
  if (!dir.exists(dir_out)) dir.create(dir_out, recursive = TRUE)

  json_data <- jsonlite::toJSON(payload, auto_unbox = TRUE, na = "null")

  html <- paste0('<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>', payload$meta$nome_pt, ' — ', payload$meta$autor, '</title>
  <meta name="description" content="Dashboard macroeconômico aberto e bilíngue (PT/EN) da conjuntura brasileira com dados oficiais de BCB/SGS, IBGE, Ipeadata e FRED." />
  <meta property="og:title" content="', payload$meta$nome_pt, ' / ', payload$meta$nome_en, '" />
  <meta property="og:description" content="Monitor macroeconômico estático, aberto e atualizado automaticamente." />
  <meta property="og:type" content="website" />
  <script src="https://cdn.tailwindcss.com"></script>
  <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
  <style>
    body { font-family: "Inter", system-ui, -apple-system, sans-serif; background-color: #0f172a; color: #f8fafc; }
    .sidebar-item.active { background-color: #1e293b; color: #38bdf8; border-left: 3px solid #38bdf8; }
    .transform-btn.active, .win-btn.active, .lang-btn.active { background-color: #0284c7; color: #ffffff; border-color: #38bdf8; }
    .matrix-row { cursor: pointer; }
    .matrix-row.active-row { background-color: rgba(56, 189, 248, 0.12); border-left: 3px solid #38bdf8; }
    .pos { color: #34d399; } .neg { color: #fb7185; } .neu { color: #94a3b8; }
  </style>
</head>
<body class="min-h-screen flex flex-col lg:flex-row bg-slate-950">

  <aside class="w-full lg:w-72 bg-slate-900 border-b lg:border-b-0 lg:border-r border-slate-800 flex flex-col justify-between shrink-0">
    <div>
      <div class="p-4 border-b border-slate-800">
        <div class="flex items-center gap-2.5">
          <div class="w-9 h-9 rounded-lg bg-sky-500 flex items-center justify-center font-bold text-slate-950 text-base shrink-0">', payload$meta$id_pais, '</div>
          <h1 id="brand-title" class="font-extrabold text-base tracking-tight text-slate-100 leading-tight"></h1>
        </div>
        <div class="mt-2 pt-2 border-t border-slate-800/80">
          <p class="text-[11px] font-medium text-slate-300 leading-snug" id="author-line"></p>
          <p id="author-role" class="text-[10px] text-sky-400 font-semibold mt-0.5"></p>
        </div>
      </div>
      <nav id="sidebar-nav" class="p-2 lg:p-0 lg:mt-2 flex lg:flex-col gap-1 lg:gap-0 overflow-x-auto text-xs lg:text-sm"></nav>
    </div>
    <div class="hidden lg:block p-4 border-t border-slate-800 text-[11px] text-slate-500 space-y-1">
      <p id="sidebar-gen"></p>
      <a href="', payload$meta$repo_url, '" target="_blank" class="text-sky-400 hover:underline">GitHub (MIT)</a>
    </div>
  </aside>

  <main class="flex-1 flex flex-col min-w-0">
    <header class="bg-slate-900/90 border-b border-slate-800 px-4 lg:px-6 py-3 flex flex-wrap items-center justify-between gap-3">
      <div>
        <h2 id="page-title" class="text-base lg:text-lg font-bold text-slate-100"></h2>
        <p id="page-subtitle" class="text-xs text-slate-400"></p>
      </div>
      <div class="flex flex-wrap items-center gap-2">
        <div class="flex flex-wrap items-center gap-1 bg-slate-950 p-1 rounded-lg border border-slate-800" id="transform-bar"></div>
        <div class="flex items-center bg-slate-950 p-1 rounded-lg border border-slate-800">
          <button onclick="setLang(\'pt\')" id="lang-pt" class="lang-btn px-2 py-1 rounded text-xs font-semibold border border-transparent text-slate-300">PT</button>
          <button onclick="setLang(\'en\')" id="lang-en" class="lang-btn px-2 py-1 rounded text-xs font-semibold border border-transparent text-slate-300">EN</button>
        </div>
      </div>
    </header>

    <div class="flex-1 p-4 lg:p-6 space-y-5 overflow-y-auto">
      <div id="kpi-row" class="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-3"></div>

      <div id="focus-panel" class="hidden bg-slate-900 border border-slate-800 rounded-xl overflow-hidden">
        <div class="px-4 py-3 border-b border-slate-800">
          <h3 id="focus-title" class="text-sm font-semibold text-slate-100"></h3>
          <p id="focus-sub" class="text-xs text-slate-400"></p>
        </div>
        <div class="overflow-x-auto">
          <table class="w-full text-xs text-left">
            <thead class="bg-slate-950 text-slate-400 uppercase text-[10px]">
              <tr id="focus-head"></tr>
            </thead>
            <tbody id="focus-body" class="divide-y divide-slate-800/70"></tbody>
          </table>
        </div>
      </div>

      <div id="chart-grid" class="grid grid-cols-1 lg:grid-cols-3 gap-5">
        <div class="lg:col-span-2 bg-slate-900 border border-slate-800 rounded-xl p-4">
          <div class="flex flex-wrap items-center justify-between gap-2 mb-3">
            <div>
              <div class="flex items-center gap-2 flex-wrap">
                <h3 id="chart-title" class="text-sm font-semibold text-slate-100"></h3>
                <span id="chart-badge-class" class="text-[10px] px-2 py-0.5 rounded bg-slate-800 text-sky-300 font-medium"></span>
              </div>
              <p id="chart-subtitle" class="text-xs text-sky-400 mt-0.5"></p>
            </div>
            <div class="flex items-center gap-1.5 flex-wrap">
              <div class="flex bg-slate-950 p-0.5 rounded border border-slate-800">
                <button onclick="setWindow(12)" id="win-12" class="win-btn px-2 py-1 rounded text-[11px] border border-transparent text-slate-300">1A</button>
                <button onclick="setWindow(36)" id="win-36" class="win-btn px-2 py-1 rounded text-[11px] border border-transparent text-slate-300">3A</button>
                <button onclick="setWindow(60)" id="win-60" class="win-btn active px-2 py-1 rounded text-[11px] border border-sky-400">5A</button>
              </div>
              <button onclick="downloadCSV()" id="btn-csv" class="px-2.5 py-1 rounded text-[11px] bg-slate-800 hover:bg-slate-700 text-slate-200 border border-slate-700">CSV</button>
            </div>
          </div>
          <div class="h-72 relative"><canvas id="mainChart"></canvas></div>
          <p id="chart-source" class="text-[11px] text-slate-500 mt-2"></p>
        </div>

        <div class="bg-slate-900 border border-slate-800 rounded-xl p-4 flex flex-col justify-between space-y-4">
          <div>
            <h3 id="desc-title" class="text-sm font-semibold text-slate-100 mb-2"></h3>
            <p id="indicator-desc" class="text-xs text-slate-300 leading-relaxed"></p>
          </div>
          <div class="pt-3 border-t border-slate-800">
            <h4 id="rules-title" class="text-xs font-semibold text-sky-400 mb-2"></h4>
            <ul id="rules-list" class="text-[11px] text-slate-400 space-y-1.5 list-disc list-inside"></ul>
          </div>
        </div>
      </div>

      <div id="matrix-panel" class="bg-slate-900 border border-slate-800 rounded-xl overflow-hidden">
        <div class="px-4 py-3 border-b border-slate-800">
          <h3 id="matrix-title" class="text-sm font-semibold text-slate-100"></h3>
          <p id="matrix-sub" class="text-xs text-slate-400"></p>
        </div>
        <div class="overflow-x-auto">
          <table class="w-full text-xs text-left">
            <thead class="bg-slate-950 text-slate-400 uppercase text-[10px] tracking-wider">
              <tr id="matrix-head"></tr>
            </thead>
            <tbody id="matrix-body" class="divide-y divide-slate-800/70"></tbody>
          </table>
        </div>
      </div>

      <footer class="pt-4 border-t border-slate-800 text-[11px] text-slate-500 space-y-1">
        <p id="footer-disclaimer"></p>
        <p id="footer-license"></p>
        <p id="footer-gen"></p>
      </footer>
    </div>
  </main>

  <script>
    const PAYLOAD = ', json_data, ';
    const I18N = {
      pt: {
        brand: PAYLOAD.meta.nome_pt,
        author: "Produzido por " + PAYLOAD.meta.autor,
        role: PAYLOAD.meta.registro,
        gen: "Gerado em: " + PAYLOAD.meta.gerado_em,
        tabs: {
          resumo: "Resumo", atividade: "Atividade & Ciclos", trabalho: "Trabalho",
          inflacao: "Inflação", externo: "Externo & Câmbio", monetario: "Monetário & Crédito",
          fiscal: "Fiscal", focus: "Expectativas", internacional: "Internacional"
        },
        transforms: {
          mom: "MoM / Ult",
          qoq: "QoQ / Ant",
          yoy: "YoY",
          ytd: "YTD",
          acc12: "12M / Acum 12M",
          mm3: "MM 3M"
        },
        classBadge: { antecedente: "Antecedente", coincidente: "Coincidente", defasado: "Defasado" },
        trendLabel: { alta: "↗ Alta", queda: "↘ Queda", estavel: "→ Estável" },
        descTitle: "Descrição do Indicador",
        rulesTitle: "Regras de Leitura",
        rules: [
          "Índices (IBC-Br, PIM-PF, PMC, PMS, etc.) são convertidos integralmente em taxas (%).",
          "Taxas (Desocupação, Selic, US10Y, Juros, VIX, etc.) exibem sempre o próprio valor em %.",
          "Fluxos: variações percentuais com 2 casas decimais; YTD e 12M em soma acumulada (em dez, YTD = 12M).",
          "Níveis: todas as colunas em nível, sem % e sem casas decimais (PTAX com 2 casas decimais).",
          "Dados têm defasagem; PIB e outros são revisados."
        ],
        matrixTitle: "Matriz Completa das 6 Comparações",
        matrixSub: "Clique em um indicador para ver a série histórica. (s/ ajuste = sem ajuste sazonal)",
        th: {
          ind: "Indicador",
          ref: "Ref.",
          mom: "MoM / Ult",
          qoq: "QoQ / Ant",
          yoy: "YoY",
          ytd: "YTD",
          acc12: "12M / Acum 12M",
          mm3: "MM 3M",
          trend: "Tendência"
        },
        focusTitle: "Boletim Focus — Expectativas de Mercado (Mediana)",
        focusSub: "Fonte: API OData Banco Central do Brasil",
        focusTh: ["Indicador", "Ano", "Mediana", "Média", "Mín.", "Máx.", "Data Pesquisa"],
        saTag: "Dessaz.", nsaTag: "s/ ajuste",
        sourcePrefix: "Fonte: ",
        csvBtn: "Baixar CSV",
        refPrefix: "Ref.: ",
        disclaimer: "Aviso: conteúdo exclusivamente informativo e educacional. Não constitui recomendação de investimento.",
        license: "Licença MIT para o código. Dados sujeitos às licenças das fontes originais (BCB, IBGE, Ipeadata, FRED)."
      },
      en: {
        brand: PAYLOAD.meta.nome_en,
        author: "Produced by " + PAYLOAD.meta.autor,
        role: PAYLOAD.meta.registro_en,
        gen: "Generated on: " + PAYLOAD.meta.gerado_em,
        tabs: {
          resumo: "Overview", atividade: "Activity & Cycles", trabalho: "Labor Market",
          inflacao: "Inflation", externo: "External & FX", monetario: "Monetary & Credit",
          fiscal: "Fiscal", focus: "Expectations", internacional: "Global"
        },
        transforms: {
          mom: "MoM / Latest",
          qoq: "QoQ / Prev",
          yoy: "YoY",
          ytd: "YTD",
          acc12: "12M / Cumul 12M",
          mm3: "3M MA"
        },
        classBadge: { antecedente: "Leading", coincidente: "Coincident", defasado: "Lagging" },
        trendLabel: { alta: "↗ Up", queda: "↘ Down", estavel: "→ Flat" },
        descTitle: "Indicator Description",
        rulesTitle: "Reading Rules",
        rules: [
          "Index series (IBC-Br, PIM-PF, PMC, PMS, etc.) are converted strictly into growth rates (%).",
          "Rates (Unemployment, Selic, US10Y, Lending, VIX, etc.) always display the actual rate in %.",
          "Flows: percentage changes shown with 2 decimal places; YTD and 12M are cumulative sums (in Dec, YTD = 12M).",
          "Levels: all columns shown in raw levels, no %, no decimal places (PTAX with 2 decimals).",
          "Data are published with a lag; GDP and others are revised."
        ],
        matrixTitle: "Full 6-Metric Comparison Matrix",
        matrixSub: "Click any indicator to plot its historical series. (NSA = not seasonally adjusted)",
        th: {
          ind: "Indicator",
          ref: "Ref.",
          mom: "MoM / Latest",
          qoq: "QoQ / Prev",
          yoy: "YoY",
          ytd: "YTD",
          acc12: "12M / Cumul 12M",
          mm3: "3M MA",
          trend: "Trend"
        },
        focusTitle: "Focus Survey — Market Expectations (Median)",
        focusSub: "Source: Central Bank of Brazil OData API",
        focusTh: ["Indicator", "Year", "Median", "Mean", "Min", "Max", "Survey Date"],
        saTag: "SA", nsaTag: "NSA",
        sourcePrefix: "Source: ",
        csvBtn: "Download CSV",
        refPrefix: "Ref.: ",
        disclaimer: "Disclaimer: for informational and educational purposes only. Not investment advice.",
        license: "MIT License for code. Data subject to original providers\' licenses (BCB, IBGE, Ipeadata, FRED)."
      }
    };

    const focusMapEN = {
      "IPCA": "CPI (IPCA)",
      "PIB Total": "Real GDP",
      "Selic": "Selic Policy Rate",
      "Câmbio": "FX Rate (BRL/USD)",
      "Resultado primário": "Primary Balance (% GDP)",
      "Dívida bruta do governo geral": "Gross Public Debt (% GDP)"
    };

    const navOrder = ["resumo","atividade","trabalho","inflacao","externo","monetario","fiscal","focus","internacional"];
    const monthsPT = ["jan","fev","mar","abr","mai","jun","jul","ago","set","out","nov","dez"];
    const monthsEN = ["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"];

    let lang = localStorage.getItem("dash_lang") || ((navigator.language || "").toLowerCase().startsWith("pt") ? "pt" : "en");
    let currentTab = "resumo", currentTransform = "yoy", currentCode = null, winSize = 60, chartInstance = null;

    function fmtDate(iso) {
      if (!iso) return "—";
      const [y, m] = iso.split("-");
      const idx = parseInt(m, 10) - 1;
      return lang === "pt" ? `${monthsPT[idx]}/${y.slice(2)}` : `${monthsEN[idx]}-${y.slice(2)}`;
    }

    function fmtVal(val, tipo, col) {
      if (val === null || val === undefined || val === "NaN" || Number.isNaN(Number(val))) return "—";
      const locale = lang === "pt" ? "pt-BR" : "en-US";
      const opts2 = { minimumFractionDigits: 2, maximumFractionDigits: 2 };
      const opts0 = { minimumFractionDigits: 0, maximumFractionDigits: 0 };
      const str2 = Number(val).toLocaleString(locale, opts2);
      const str0 = Number(val).toLocaleString(locale, opts0);
      const sign = val > 0 ? "+" : "";

      if (tipo === "nivel") {
        return str0;
      }
      if (tipo === "nivel_dec") {
        return str2;
      }
      if (tipo === "taxa_pp") {
        return `${str2}%`;
      }
      if (tipo === "taxa_anual") {
        if (col === "ytd" || col === "acc12") return "—";
        return `${str2}%`;
      }
      if (tipo === "fluxo") {
        if (col === "mom" || col === "qoq" || col === "yoy") {
          return `${sign}${str2}%`;
        }
        return `${str2}%`;
      }
      if (col === "mom" || col === "qoq" || col === "yoy" || col === "ytd") {
        return `${sign}${str2}%`;
      }
      if (col === "acc12") {
        if (tipo === "var_mensal") return `${str2}%`;
        return `${sign}${str2}%`;
      }
      if (col === "mm3") {
        if (tipo === "indice" || tipo === "indice_sa") return `${sign}${str2}%`;
        if (tipo === "var_mensal") return `${str2}%`;
        return `${str2}%`;
      }
      return `${str2}%`;
    }

    function getSelectedRow() {
      const m = PAYLOAD.tabs[currentTab].matrix || [];
      if (m.length === 0) return null;
      return m.find(r => r.code === currentCode) || m[0];
    }

    function renderStaticUI() {
      const t = I18N[lang];
      document.documentElement.lang = lang === "pt" ? "pt-BR" : "en";
      document.getElementById("brand-title").textContent = t.brand;
      document.getElementById("author-line").textContent = t.author;
      document.getElementById("author-role").textContent = t.role;
      document.getElementById("sidebar-gen").textContent = t.gen;
      document.getElementById("desc-title").textContent = t.descTitle;
      document.getElementById("rules-title").textContent = t.rulesTitle;
      document.getElementById("rules-list").innerHTML = t.rules.map(x => `<li>${x}</li>`).join("");
      document.getElementById("matrix-title").textContent = t.matrixTitle;
      document.getElementById("matrix-sub").textContent = t.matrixSub;
      document.getElementById("btn-csv").textContent = t.csvBtn;
      document.getElementById("footer-disclaimer").textContent = t.disclaimer;
      document.getElementById("footer-license").textContent = t.license;
      document.getElementById("footer-gen").textContent = t.gen;
      document.getElementById("focus-title").textContent = t.focusTitle;
      document.getElementById("focus-sub").textContent = t.focusSub;
      document.getElementById("focus-head").innerHTML = t.focusTh.map(h => `<th class="px-3 py-2">${h}</th>`).join("");
      document.getElementById("lang-pt").classList.toggle("active", lang === "pt");
      document.getElementById("lang-en").classList.toggle("active", lang === "en");

      document.getElementById("sidebar-nav").innerHTML = navOrder.map(k =>
        `<button onclick="switchTab(\'${k}\')" class="sidebar-item whitespace-nowrap px-4 py-2.5 text-left hover:bg-slate-800/60 transition ${k===currentTab ? "active" : "text-slate-300"}">${t.tabs[k]}</button>`
      ).join("");

      document.getElementById("transform-bar").innerHTML = Object.keys(t.transforms).map(k =>
        `<button onclick="setTransform(\'${k}\')" class="transform-btn px-2 py-1 rounded text-[11px] font-medium border border-transparent ${k===currentTransform ? "active" : "text-slate-300 hover:bg-slate-800"}">${t.transforms[k]}</button>`
      ).join("");
    }

    function renderFocusTable() {
      const show = currentTab === "resumo" && Array.isArray(PAYLOAD.focus_anual) && PAYLOAD.focus_anual.length > 0;
      document.getElementById("focus-panel").classList.toggle("hidden", !show);
      if (!show) return;
      document.getElementById("focus-body").innerHTML = PAYLOAD.focus_anual.map(r => {
        const nomeInd = lang === "pt" ? r.indicador : (focusMapEN[r.indicador] || r.indicador);
        const isPct = !/c[âa]mbio/i.test(r.indicador);
        const sfx = isPct ? "%" : "";
        return `
        <tr class="hover:bg-slate-800/40">
          <td class="px-3 py-2 font-medium text-slate-200">${nomeInd}</td>
          <td class="px-3 py-2 text-slate-300">${r.ano_ref}</td>
          <td class="px-3 py-2 font-bold text-sky-300">${Number(r.mediana).toLocaleString(lang==="pt"?"pt-BR":"en-US",{minimumFractionDigits:2})}${sfx}</td>
          <td class="px-3 py-2 text-slate-400">${Number(r.media).toLocaleString(lang==="pt"?"pt-BR":"en-US",{minimumFractionDigits:2})}${sfx}</td>
          <td class="px-3 py-2 text-slate-400">${Number(r.minimo).toLocaleString(lang==="pt"?"pt-BR":"en-US",{minimumFractionDigits:2})}${sfx}</td>
          <td class="px-3 py-2 text-slate-400">${Number(r.maximo).toLocaleString(lang==="pt"?"pt-BR":"en-US",{minimumFractionDigits:2})}${sfx}</td>
          <td class="px-3 py-2 text-slate-500">${r.data_pesquisa}</td>
        </tr>`;
      }).join("");
    }

    function renderChart(row) {
      const t = I18N[lang];
      const ctx = document.getElementById("mainChart").getContext("2d");
      if (chartInstance) chartInstance.destroy();
      const s = row.series;
      const n = s.dates.length;
      const start = Math.max(0, n - winSize);
      const labels = s.dates.slice(start).map(fmtDate);
      const dataVals = s[currentTransform].slice(start);

      const datasets = [{
        label: lang === "pt" ? row.name_pt : row.name_en,
        data: dataVals,
        borderColor: "#38bdf8",
        backgroundColor: "rgba(56, 189, 248, 0.12)",
        borderWidth: 2,
        pointRadius: winSize <= 12 ? 3 : 1.5,
        fill: true,
        tension: 0.25
      }];

      if (row.code === "IPCA_MOM" && currentTransform === "acc12") {
        const c = PAYLOAD.meta.meta_ipca_centro, b = PAYLOAD.meta.meta_ipca_banda;
        datasets.push({ label: lang === "pt" ? "Meta" : "Target", data: labels.map(() => c), borderColor: "#fbbf24", borderDash: [5,5], borderWidth: 1.5, pointRadius: 0, fill: false });
        datasets.push({ label: lang === "pt" ? "Teto" : "Ceiling", data: labels.map(() => c + b), borderColor: "#fb7185", borderDash: [3,3], borderWidth: 1, pointRadius: 0, fill: false });
        datasets.push({ label: lang === "pt" ? "Piso" : "Floor", data: labels.map(() => c - b), borderColor: "#34d399", borderDash: [3,3], borderWidth: 1, pointRadius: 0, fill: false });
      }

      chartInstance = new Chart(ctx, {
        type: "line",
        data: { labels, datasets },
        options: {
          responsive: true, maintainAspectRatio: false,
          plugins: { legend: { display: datasets.length > 1, labels: { color: "#94a3b8", boxWidth: 12, font: { size: 10 } } } },
          scales: {
            x: { grid: { color: "rgba(148,163,184,0.08)" }, ticks: { color: "#94a3b8", maxTicksLimit: 10, font: { size: 10 } } },
            y: { grid: { color: "rgba(148,163,184,0.08)" }, ticks: { color: "#94a3b8", font: { size: 10 } } }
          }
        }
      });

      document.getElementById("chart-title").textContent = lang === "pt" ? row.name_pt : row.name_en;
      document.getElementById("chart-badge-class").textContent = t.classBadge[row.classificacao] || row.classificacao;
      const adj = row.sazonal ? t.saTag : t.nsaTag;
      document.getElementById("chart-subtitle").textContent = `${t.transforms[currentTransform]} (${adj}) • ${t.refPrefix}${fmtDate(row.ref_date)}`;
      document.getElementById("indicator-desc").textContent = lang === "pt" ? row.desc_pt : row.desc_en;
      document.getElementById("chart-source").textContent = t.sourcePrefix + row.fonte;
    }

    function render() {
      renderStaticUI();
      const t = I18N[lang];
      const tab = PAYLOAD.tabs[currentTab];
      document.getElementById("page-title").textContent = lang === "pt" ? tab.title_pt : tab.title_en;
      document.getElementById("page-subtitle").textContent = lang === "pt" ? tab.subtitle_pt : tab.subtitle_en;

      document.getElementById("kpi-row").innerHTML = (tab.kpis || []).map(k => `
        <div class="bg-slate-900 border border-slate-800 rounded-xl p-4">
          <div class="flex justify-between items-start gap-2">
            <p class="text-[11px] text-slate-400 uppercase tracking-wide">${lang==="pt"?k.label_pt:k.label_en}</p>
            <span class="text-[10px] text-slate-500 whitespace-nowrap">${fmtDate(k.ref_date)}</span>
          </div>
          <p class="text-2xl font-bold mt-1 ${k.trend}">${fmtVal(k.val, k.tipo, k.col)}</p>
          <p class="text-[11px] text-slate-500 mt-1">${lang==="pt"?k.sub_pt:k.sub_en}</p>
        </div>`).join("");

      renderFocusTable();

      const hasMatrix = tab.matrix && tab.matrix.length > 0;
      document.getElementById("chart-grid").classList.toggle("hidden", !hasMatrix);
      document.getElementById("matrix-panel").classList.toggle("hidden", !hasMatrix);

      if (hasMatrix) {
        const row = getSelectedRow();
        currentCode = row.code;

        document.getElementById("matrix-head").innerHTML = `
          <th class="px-4 py-3">${t.th.ind}</th>
          <th class="px-2 py-3 text-center">${t.th.ref}</th>
          <th class="px-2 py-3 text-right ${currentTransform==="mom"?"text-sky-400":""}">${t.th.mom}</th>
          <th class="px-2 py-3 text-right ${currentTransform==="qoq"?"text-sky-400":""}">${t.th.qoq}</th>
          <th class="px-2 py-3 text-right ${currentTransform==="yoy"?"text-sky-400":""}">${t.th.yoy}</th>
          <th class="px-2 py-3 text-right ${currentTransform==="ytd"?"text-sky-400":""}">${t.th.ytd}</th>
          <th class="px-2 py-3 text-right ${currentTransform==="acc12"?"text-sky-400":""}">${t.th.acc12}</th>
          <th class="px-2 py-3 text-right ${currentTransform==="mm3"?"text-sky-400":""}">${t.th.mm3}</th>
          <th class="px-3 py-3 text-center">${t.th.trend}</th>`;

        document.getElementById("matrix-body").innerHTML = tab.matrix.map(r => `
          <tr onclick="selectIndicator(\'${r.code}\')" class="matrix-row hover:bg-slate-800/40 ${r.code===currentCode?"active-row":""}">
            <td class="px-4 py-2.5">
              <span class="font-medium ${r.code===currentCode?"text-sky-300":"text-slate-200"}">${lang==="pt"?r.name_pt:r.name_en}</span>
              <span class="ml-1.5 text-[9px] px-1.5 py-0.5 rounded bg-slate-800 text-slate-400">${r.sazonal?t.saTag:t.nsaTag}</span>
            </td>
            <td class="px-2 py-2.5 text-center text-slate-400 whitespace-nowrap">${fmtDate(r.ref_date)}</td>
            <td class="px-2 py-2.5 text-right ${currentTransform==="mom"?"bg-sky-500/10 font-bold text-sky-300":"text-slate-300"}">${fmtVal(r.mom, r.tipo, "mom")}</td>
            <td class="px-2 py-2.5 text-right ${currentTransform==="qoq"?"bg-sky-500/10 font-bold text-sky-300":"text-slate-300"}">${fmtVal(r.qoq, r.tipo, "qoq")}</td>
            <td class="px-2 py-2.5 text-right ${currentTransform==="yoy"?"bg-sky-500/10 font-bold text-sky-300":"text-slate-300"}">${fmtVal(r.yoy, r.tipo, "yoy")}</td>
            <td class="px-2 py-2.5 text-right ${currentTransform==="ytd"?"bg-sky-500/10 font-bold text-sky-300":"text-slate-300"}">${fmtVal(r.ytd, r.tipo, "ytd")}</td>
            <td class="px-2 py-2.5 text-right ${currentTransform==="acc12"?"bg-sky-500/10 font-bold text-sky-300":"text-slate-300"}">${fmtVal(r.acc12, r.tipo, "acc12")}</td>
            <td class="px-2 py-2.5 text-right ${currentTransform==="mm3"?"bg-sky-500/10 font-bold text-sky-300":"text-slate-300"}">${fmtVal(r.mm3, r.tipo, "mm3")}</td>
            <td class="px-3 py-2.5 text-center whitespace-nowrap"><span class="bg-slate-800 px-2 py-0.5 rounded text-[11px] text-slate-200">${t.trendLabel[r.trend_dir]}</span></td>
          </tr>`).join("");

        renderChart(row);
      }
    }

    function switchTab(tab) { currentTab = tab; currentCode = null; render(); }
    function selectIndicator(code) { currentCode = code; render(); }
    function setTransform(tr) { currentTransform = tr; render(); }
    function setWindow(w) {
      winSize = w;
      [12, 36, 60].forEach(x => document.getElementById("win-" + x).classList.toggle("active", x === w));
      const row = getSelectedRow();
      if (row) renderChart(row);
    }
    function setLang(l) { lang = l; localStorage.setItem("dash_lang", l); render(); }
    function downloadCSV() {
      const row = getSelectedRow();
      if (!row) return;
      const s = row.series;
      let csv = "date,level,mom,qoq,yoy,ytd,acc12,mm3\\n";
      for (let i = 0; i < s.dates.length; i++) {
        csv += [s.dates[i], s.level[i]??"", s.mom[i]??"", s.qoq[i]??"", s.yoy[i]??"", s.ytd[i]??"", s.acc12[i]??"", s.mm3[i]??""].join(",") + "\\n";
      }
      const blob = new Blob([csv], { type: "text/csv;charset=utf-8;" });
      const a = document.createElement("a");
      a.href = URL.createObjectURL(blob);
      a.download = `${row.code}.csv`;
      a.click();
    }

    render();
  </script>
</body>
</html>')

  writeLines(html, caminho_saida, useBytes = TRUE)
  message("[OK] Dashboard gerado em: ", caminho_saida)
}