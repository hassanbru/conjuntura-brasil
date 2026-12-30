# =========================================================================
# 01_COLETA.R — Coleta incremental por série em fontes primárias
# (BCB/SGS, Focus OData, FRED, Yahoo Finance via quantmod) com fallback
# automático para Ipeadata e preservação do cache em caso de falha/403/503.
# =========================================================================

UA_BROWSER <- "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"

coletar_bcb_sgs <- function(codigo, data_inicio) {
  if (is.na(codigo) || grepl("VERIFICAR", codigo)) return(NULL)
  url <- sprintf(
    "https://api.bcb.gov.br/dados/serie/bcdata.sgs.%s/dados?formato=json&dataInicial=%s",
    codigo, format(data_inicio, "%d/%m/%Y")
  )
  resp <- tryCatch(
    httr::RETRY(
      "GET",
      url,
      httr::user_agent(UA_BROWSER),
      httr::add_headers(
        "Accept"          = "application/json, text/plain, */*",
        "Accept-Language" = "pt-BR,pt;q=0.9,en-US;q=0.8,en;q=0.7"
      ),
      httr::timeout(20),
      times        = 2,
      pause_base   = 1,
      terminate_on = c(400, 403, 404)
    ),
    error = function(e) NULL
  )
  if (is.null(resp) || httr::status_code(resp) != 200) return(NULL)
  txt <- httr::content(resp, as = "text", encoding = "UTF-8")
  df <- tryCatch(jsonlite::fromJSON(txt), error = function(e) NULL)
  if (!is.data.frame(df) || nrow(df) == 0) return(NULL)
  tibble(
    date  = as.Date(df$data, format = "%d/%m/%Y"),
    value = as.numeric(gsub(",", ".", df$valor))
  ) %>%
    filter(!is.na(date), !is.na(value)) %>%
    group_by(date) %>%
    summarise(value = last(value), .groups = "drop")
}

coletar_fred_csv <- function(codigo, data_inicio) {
  if (is.na(codigo) || grepl("VERIFICAR", codigo)) return(NULL)
  url <- sprintf("https://fred.stlouisfed.org/graph/fredgraph.csv?id=%s&cosd=%s", codigo, format(data_inicio, "%Y-%m-%d"))
  df <- tryCatch(readr::read_csv(url, show_col_types = FALSE), error = function(e) NULL)
  if (is.null(df) || ncol(df) < 2) return(NULL)
  names(df) <- c("date", "value")
  df %>%
    mutate(date = as.Date(date), value = suppressWarnings(as.numeric(value))) %>%
    filter(!is.na(date), !is.na(value)) %>%
    mutate(date = floor_date(date, "month")) %>%
    group_by(date) %>%
    summarise(value = mean(value, na.rm = TRUE), .groups = "drop")
}

coletar_yahoo <- function(codigo, data_inicio) {
  if (is.na(codigo) || grepl("VERIFICAR", codigo)) return(NULL)
  if (!requireNamespace("quantmod", quietly = TRUE)) {
    message("  [AVISO] Pacote 'quantmod' não instalado. Rode: install.packages('quantmod')")
    return(NULL)
  }
  x <- tryCatch(
    quantmod::getSymbols(
      Symbols     = codigo,
      src         = "yahoo",
      from        = data_inicio,
      auto.assign = FALSE,
      warnings    = FALSE
    ),
    error = function(e) NULL
  )
  if (is.null(x) || nrow(x) == 0) return(NULL)
  serie_col <- if (ncol(x) >= 6) x[, 6] else quantmod::Cl(x)
  tibble(
    date  = as.Date(zoo::index(serie_col)),
    value = suppressWarnings(as.numeric(serie_col))
  ) %>%
    filter(!is.na(date), !is.na(value)) %>%
    mutate(date = floor_date(date, "month")) %>%
    group_by(date) %>%
    summarise(value = mean(value, na.rm = TRUE), .groups = "drop")
}

coletar_ipea <- function(codigo, data_inicio) {
  if (is.na(codigo) || grepl("VERIFICAR", codigo)) return(NULL)
  df <- tryCatch(ipeadatar::ipeadata(code = codigo), error = function(e) NULL)
  if (is.null(df) || nrow(df) == 0) return(NULL)
  if ("tcode" %in% names(df) && n_distinct(df$tcode) > 1 && any(df$tcode == 0)) {
    df <- df %>% filter(tcode == 0)
  }
  df %>%
    transmute(date = as.Date(date), value = as.numeric(value)) %>%
    filter(!is.na(date), !is.na(value), date >= data_inicio) %>%
    arrange(date)
}

coletar_focus_anual <- function() {
  ano_atual <- year(Sys.Date())
  indicadores <- c("IPCA", "PIB Total", "Selic", "Câmbio", "Resultado primário", "Dívida bruta do governo geral")
  url <- paste0(
    "https://olinda.bcb.gov.br/olinda/servico/Expectativas/versao/v1/odata/",
    "ExpectativasMercadoAnuais?",
    "%24filter=DataReferencia%20eq%20%27", ano_atual, "%27%20or%20DataReferencia%20eq%20%27", ano_atual + 1, "%27",
    "&%24orderby=Data%20desc&%24top=300&%24format=json"
  )
  resp <- tryCatch(
    httr::RETRY(
      "GET",
      url,
      httr::user_agent(UA_BROWSER),
      httr::add_headers(
        "Accept"          = "application/json, text/plain, */*",
        "Accept-Language" = "pt-BR,pt;q=0.9,en-US;q=0.8,en;q=0.7"
      ),
      httr::timeout(20),
      times        = 2,
      pause_base   = 1,
      terminate_on = c(400, 403, 404)
    ),
    error = function(e) NULL
  )
  if (is.null(resp) || httr::status_code(resp) != 200) return(tibble())
  parsed <- tryCatch(jsonlite::fromJSON(httr::content(resp, as = "text", encoding = "UTF-8")), error = function(e) NULL)
  if (is.null(parsed$value) || nrow(parsed$value) == 0) return(tibble())
  parsed$value %>%
    as_tibble() %>%
    filter(Indicador %in% indicadores) %>%
    mutate(Data = as.Date(Data)) %>%
    group_by(Indicador, DataReferencia) %>%
    slice_max(Data, n = 1, with_ties = FALSE) %>%
    ungroup() %>%
    transmute(
      indicador      = Indicador,
      ano_ref        = DataReferencia,
      data_pesquisa  = format(Data, "%Y-%m-%d"),
      mediana        = round(as.numeric(Mediana), 2),
      media          = round(as.numeric(Media), 2),
      minimo         = round(as.numeric(Minimo), 2),
      maximo         = round(as.numeric(Maximo), 2)
    ) %>%
    arrange(indicador, ano_ref)
}

executar_coleta <- function(tabela_mestre, config_pais, dir_cache = "cache", forcar = FALSE) {
  if (!dir.exists(dir_cache)) dir.create(dir_cache, recursive = TRUE)
  arq_cache  <- file.path(dir_cache, paste0("dados_", config_pais$id_pais, ".rds"))
  arq_focus  <- file.path(dir_cache, paste0("focus_", config_pais$id_pais, ".rds"))
  ttl_horas  <- config_pais$cache_ttl_horas
  data_corte <- Sys.Date() - years(config_pais$anos_historico + 1)

  # Carrega cache existente (se houver) para reaproveitar séries já baixadas
  dados_cache <- if (file.exists(arq_cache)) {
    tryCatch(readRDS(arq_cache), error = function(e) tibble())
  } else {
    tibble()
  }

  focus_cache <- if (file.exists(arq_focus)) {
    tryCatch(readRDS(arq_focus), error = function(e) tibble())
  } else {
    tibble()
  }

  cache_recente <- file.exists(arq_cache) && !forcar &&
    (as.numeric(difftime(Sys.time(), file.info(arq_cache)$mtime, units = "hours")) < ttl_horas)

  codigos_no_cache <- if (nrow(dados_cache) > 0 && "code" %in% names(dados_cache)) {
    unique(dados_cache$code)
  } else {
    character(0)
  }

  # Séries baixáveis que ainda não estão no cache
  baixaveis <- tabela_mestre %>%
    filter(
      !(fonte_primaria == "DERIVADA"),
      !(is.na(cod_primario) | grepl("VERIFICAR", cod_primario)) |
        !(is.na(cod_ipea) | grepl("VERIFICAR", cod_ipea))
    ) %>%
    pull(code)

  faltantes <- setdiff(baixaveis, codigos_no_cache)

  # Se o cache está dentro do TTL e não falta nenhuma série nova, retorna direto
  if (cache_recente && length(faltantes) == 0) {
    message(sprintf("[CACHE] %s atualizado (idade < %dh, 0 séries faltantes).", arq_cache, ttl_horas))
    return(list(dados = dados_cache, focus = focus_cache))
  }

  if (cache_recente && length(faltantes) > 0) {
    message(sprintf("[CACHE INCREMENTAL] Reaproveitando %d séries. Baixando apenas %d nova(s): %s",
                    length(codigos_no_cache), length(faltantes), paste(faltantes, collapse = ", ")))
    linhas_alvo <- tabela_mestre %>% filter(code %in% faltantes)
  } else {
    message("[COLETA] Atualizando séries nas fontes primárias (com fallback Ipeadata e proteção de cache)...")
    linhas_alvo <- tabela_mestre
  }

  resultados_novos <- list()
  codigos_atualizados <- character(0)

  for (i in seq_len(nrow(linhas_alvo))) {
    r <- linhas_alvo[i, ]
    if (r$fonte_primaria == "DERIVADA") next

    df <- NULL
    fonte_usada <- NA_character_

    if (r$fonte_primaria == "BCB_SGS") {
      df <- tryCatch(coletar_bcb_sgs(r$cod_primario, data_corte), error = function(e) NULL)
      if (!is.null(df) && nrow(df) > 0) fonte_usada <- paste0("BCB/SGS ", r$cod_primario)
    } else if (r$fonte_primaria == "FRED") {
      df <- tryCatch(coletar_fred_csv(r$cod_primario, data_corte), error = function(e) NULL)
      if (!is.null(df) && nrow(df) > 0) fonte_usada <- paste0("FRED ", r$cod_primario)
    } else if (r$fonte_primaria == "YAHOO") {
      df <- tryCatch(coletar_yahoo(r$cod_primario, data_corte), error = function(e) NULL)
      if (!is.null(df) && nrow(df) > 0) fonte_usada <- paste0("Yahoo ", r$cod_primario)
    }

    # Fallback para Ipeadata se primária falhou ou não existe
    if ((is.null(df) || nrow(df) == 0) && !is.na(r$cod_ipea) && !grepl("VERIFICAR", r$cod_ipea)) {
      df <- tryCatch(coletar_ipea(r$cod_ipea, data_corte), error = function(e) NULL)
      if (!is.null(df) && nrow(df) > 0) fonte_usada <- paste0("Ipeadata ", r$cod_ipea)
    }

    if (!is.null(df) && nrow(df) > 0) {
      resultados_novos[[r$code]] <- df %>%
        mutate(code = r$code, fonte_efetiva = fonte_usada)
      codigos_atualizados <- c(codigos_atualizados, r$code)
      message(sprintf("  [OK] %-20s -> %s (%d obs)", r$code, fonte_usada, nrow(df)))
    } else if (r$code %in% codigos_no_cache) {
      message(sprintf("  [CACHE] %-17s (falha na API; mantendo última versão salva)", r$code))
    } else {
      message(sprintf("  [PULADA] %-16s (sem dado / A VERIFICAR)", r$code))
    }

    Sys.sleep(0.4)
  }

  # Mescla: mantém tudo do cache que NÃO foi atualizado com sucesso agora
  dados_mantidos <- if (nrow(dados_cache) > 0) {
    dados_cache %>% filter(!(code %in% codigos_atualizados))
  } else {
    tibble()
  }

  dados_brutos <- bind_rows(dados_mantidos, bind_rows(resultados_novos))

  # Só atualiza Focus se não for apenas download incremental de série faltante
  focus_anual <- if (!cache_recente || nrow(focus_cache) == 0) {
    f_novo <- tryCatch(coletar_focus_anual(), error = function(e) tibble())
    if (nrow(f_novo) > 0) f_novo else focus_cache
  } else {
    focus_cache
  }

  saveRDS(dados_brutos, arq_cache)
  saveRDS(focus_anual, arq_focus)
  list(dados = dados_brutos, focus = focus_anual)
}