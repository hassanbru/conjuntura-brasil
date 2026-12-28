# Brazil Economic Monitor

Open-source, bilingual (**PT / EN**) static macroeconomic dashboard built in R using official and market data sources (**BCB/SGS**, **Focus OData API**, **Ipeadata**, **FRED**, and **Yahoo Finance**). No server, no login, no Shiny required.

## Data Sources
* **BCB/SGS** — Central Bank of Brazil time series (Selic, IPCA, IBC-Br, FX, credit, fiscal, and labor market)
* **BCB Focus OData API** — Market consensus expectations (annual medians)
* **Ipeadata** — Fallback and complementary Brazilian macroeconomic series
* **FRED** — US Treasury yields (10Y, 2Y) and VIX
* **Yahoo Finance (`quantmod`)** — Gold (`GC=F`), Brent Crude (`BZ=F`), WTI Crude (`CL=F`), and S&P 500 (`^GSPC`)

## How to Run Locally

1. Install the required R packages:
   ```r
   install.packages(c("tidyverse", "lubridate", "zoo", "jsonlite", "httr", "readr", "ipeadatar", "quantmod"))
   ```

2. Run the main script from the project root:
   ```r
   source("gerar_dashboard.R", encoding = "UTF-8")
   ```

3. Open the generated static dashboard at `docs/index.html`.

> **Tip:** Data collection uses **incremental per-series caching** in `cache/dados_BR.rds`. To force a full refresh of all series, run:
> ```r
> Sys.setenv(FORCAR_ATUALIZACAO = "true")
> source("gerar_dashboard.R", encoding = "UTF-8")
> ```

## Project Structure
```text
conjuntura-brasil/
├── config/
│   └── config_pais_br.R     # Country settings and master series table
├── R/
│   ├── 01_coleta.R          # Incremental data collection & fallback logic
│   ├── 02_transformacoes.R  # Calculations, derived series & JSON payload
│   └── 03_gerar_html.R      # Static bilingual HTML/JS dashboard generator
├── cache/                   # Local RDS cache (incremental updates)
├── docs/
│   └── index.html           # Generated dashboard (GitHub Pages root)
└── gerar_dashboard.R        # Main orchestrator script
```

## Disclaimer & License
For informational and educational purposes only. This does not constitute investment advice.  
Code is licensed under the **MIT License**. Data are subject to the terms of their respective providers.