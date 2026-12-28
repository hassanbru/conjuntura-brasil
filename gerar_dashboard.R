# =========================================================================
# GERAR_DASHBOARD.R — Script principal
# Para forçar novo download ignorando o cache de 24h:
#   Sys.setenv(FORCAR_ATUALIZACAO = "true")
# =========================================================================

suppressPackageStartupMessages({
  library(tidyverse)
  library(lubridate)
  library(zoo)
  library(jsonlite)
  library(httr)
  library(readr)
  library(ipeadatar)
  library(quantmod)
})

source("config/config_pais_br.R", encoding = "UTF-8")
source("R/01_coleta.R",           encoding = "UTF-8")
source("R/02_transformacoes.R",   encoding = "UTF-8")
source("R/03_gerar_html.R",       encoding = "UTF-8")

forcar <- tolower(Sys.getenv("FORCAR_ATUALIZACAO", "false")) == "true"

coleta <- executar_coleta(
  tabela_mestre = tabela_mestre,
  config_pais   = config_pais,
  dir_cache     = "cache",
  forcar        = forcar
)

proc <- processar_dados(
  dados_brutos  = coleta$dados,
  tabela_mestre = tabela_mestre,
  config_pais   = config_pais
)

payload <- montar_payload_json(
  dados_proc    = proc$dados,
  tabela_mestre = proc$tabela_mestre,
  focus_anual   = coleta$focus,
  config_pais   = config_pais
)

gerar_html_dashboard(payload, caminho_saida = "docs/index.html")
if (interactive()) browseURL("docs/index.html")