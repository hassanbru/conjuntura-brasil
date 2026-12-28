# =========================================================================
# 02_TRANSFORMACOES.R — Regra definitiva:
# - tipo == "nivel" / "nivel_dec": TODAS as 6 colunas em NÍVEL (sem %).
# - tipo == "taxa_pp": TODAS as 6 colunas mostram a própria TAXA (sem var %).
# - tipo == "taxa_anual": MoM = t, QoQ = t-3, YoY = t-12, YTD/12M = NA, MM 3M = média 3M.
# - tipo == "fluxo": MoM/QoQ/YoY em %; YTD e 12M em soma; MM 3M média.
# - tipo == "indice" / "indice_sa": TUDO em taxa % (inclusive MM 3M).
# - tipo == "var_mensal": TUDO em % (YTD e 12M compostos).
# - Ordem da matriz em cada aba respeita exatamente a tabela_mestre.
# - Categoria "focus" (Expectativas): unifica séries mensais + focus_anual
#   em uma única matriz selecionável com gráfico e CSV.
# =========================================================================

processar_dados <- function(dados_brutos, tabela_mestre, config_pais) {
  data_corte_final <- Sys.Date() - years(config_pais$anos_historico)

  # 1. Série derivada: Crédito Total Real (deflacionado pelo IPCA)
  if (all(c("CRED_TOTAL_NOM", "IPCA_MOM") %in% unique(dados_brutos$code))) {
    ipca_idx <- dados_brutos %>%
      filter(code == "IPCA_MOM") %>%
      arrange(date) %>%
      mutate(idx_ipca = cumprod(1 + value / 100)) %>%
      mutate(deflator = idx_ipca / last(idx_ipca)) %>%
      select(date, deflator)

    cred_real <- dados_brutos %>%
      filter(code == "CRED_TOTAL_NOM") %>%
      inner_join(ipca_idx, by = "date") %>%
      transmute(
        date          = date,
        value         = value / deflator,
        code          = "CRED_TOTAL_REAL",
        fonte_efetiva = "BCB/SGS 20539 defl. IPCA"
      )

    dados_brutos <- bind_rows(dados_brutos, cred_real)

    nova_linha_mestre <- tibble::tibble(
      grupo            = "monetario",
      code             = "CRED_TOTAL_REAL",
      fonte_primaria   = "DERIVADA",
      cod_primario     = NA_character_,
      cod_ipea         = NA_character_,
      freq             = "mensal",
      tipo             = "nivel",
      sazonal          = FALSE,
      classificacao    = "coincidente",
      regra_cor        = "maior_melhor",
      limiar_tendencia = 1.0,
      indicador_pt     = "Crédito Total Real (defl. IPCA)",
      indicador_en     = "Total Credit Real (CPI-deflated)",
      descricao_pt     = "Estoque total de crédito do SFN deflacionado pelo IPCA a preços do último mês disponível.",
      descricao_en     = "Total financial system credit stock deflated by IPCA to latest-month prices."
    )
    if (!"CRED_TOTAL_REAL" %in% tabela_mestre$code) {
      tabela_mestre <- bind_rows(tabela_mestre, nova_linha_mestre)
    }
  }

  # 1b. Série derivada: Spread Treasury 10Y - 2Y (% a.a.)
  if (all(c("US10Y", "US2Y") %in% unique(dados_brutos$code))) {
    us10 <- dados_brutos %>% filter(code == "US10Y") %>% select(date, val_10 = value)
    us2  <- dados_brutos %>% filter(code == "US2Y")  %>% select(date, val_2  = value)

    spread_2s10s <- inner_join(us10, us2, by = "date") %>%
      transmute(
        date          = date,
        value         = val_10 - val_2,
        code          = "SPREAD_2S10S",
        fonte_efetiva = "Derivada (US10Y - US2Y)"
      )

    if (nrow(spread_2s10s) > 0) {
      dados_brutos <- bind_rows(dados_brutos, spread_2s10s)
    }
  }

  # 2. Cálculo das 6 colunas
  dados_proc <- dados_brutos %>%
    inner_join(tabela_mestre, by = "code") %>%
    arrange(code, date) %>%
    group_by(code) %>%
    mutate(
      mom_pct_raw = case_when(
        freq == "trimestral" ~ NA_real_,
        tipo == "var_mensal" ~ value,
        TRUE                 ~ (value / lag(value, 1) - 1) * 100
      ),
      yoy_pct_trend = case_when(
        freq == "trimestral" ~ (value / lag(value, 4) - 1) * 100,
        tipo == "var_mensal" ~ (rollapply(1 + value / 100, 12, prod, fill = NA, align = "right") - 1) * 100,
        TRUE                 ~ (value / lag(value, 12) - 1) * 100
      ),
      mm3_val = case_when(
        freq == "trimestral" ~ NA_real_,
        TRUE                 ~ rollmean(value, 3, fill = NA, align = "right")
      ),
      mm3_pct = case_when(
        freq == "trimestral" ~ NA_real_,
        TRUE                 ~ rollmean(mom_pct_raw, 3, fill = NA, align = "right")
      ),
      mom = case_when(
        tipo %in% c("nivel", "nivel_dec", "taxa_pp", "taxa_anual") ~ value,
        freq == "trimestral"                                       ~ NA_real_,
        TRUE                                                       ~ mom_pct_raw
      ),
      qoq = case_when(
        tipo %in% c("nivel", "nivel_dec", "taxa_pp", "taxa_anual") & freq == "trimestral" ~ lag(value, 1),
        tipo %in% c("nivel", "nivel_dec", "taxa_pp", "taxa_anual")                        ~ lag(value, 3),
        freq == "trimestral"                                                              ~ (value / lag(value, 1) - 1) * 100,
        tipo == "var_mensal"                                                              ~ (rollapply(1 + value / 100, 3, prod, fill = NA, align = "right") - 1) * 100,
        TRUE                                                                              ~ (mm3_val / lag(mm3_val, 3) - 1) * 100
      ),
      yoy = case_when(
        tipo %in% c("nivel", "nivel_dec", "taxa_pp", "taxa_anual") & freq == "trimestral" ~ lag(value, 4),
        tipo %in% c("nivel", "nivel_dec", "taxa_pp", "taxa_anual")                        ~ lag(value, 12),
        freq == "trimestral"                                                              ~ (value / lag(value, 4) - 1) * 100,
        tipo == "var_mensal"                                                              ~ (rollapply(1 + value / 100, 12, prod, fill = NA, align = "right") - 1) * 100,
        TRUE                                                                              ~ (value / lag(value, 12) - 1) * 100
      ),
      mm3m = case_when(
        tipo %in% c("indice", "indice_sa") ~ mm3_pct,
        TRUE                               ~ mm3_val
      ),
      mm12_val = case_when(
        freq == "trimestral" ~ rollmean(value, 4, fill = NA, align = "right"),
        TRUE                 ~ rollmean(value, 12, fill = NA, align = "right")
      ),
      acum_12m = case_when(
        tipo == "taxa_anual"                                      ~ NA_real_,
        tipo %in% c("nivel", "nivel_dec", "taxa_pp")              ~ value,
        freq == "trimestral" & tipo %in% c("indice", "indice_sa") ~ (mm12_val / lag(mm12_val, 4) - 1) * 100,
        freq == "trimestral" & tipo == "fluxo"                    ~ rollsum(value, 4, fill = NA, align = "right"),
        freq == "trimestral"                                      ~ value,
        tipo == "var_mensal"                                      ~ (rollapply(1 + value / 100, 12, prod, fill = NA, align = "right") - 1) * 100,
        tipo == "fluxo"                                           ~ rollsum(value, 12, fill = NA, align = "right"),
        tipo %in% c("indice", "indice_sa")                        ~ (mm12_val / lag(mm12_val, 12) - 1) * 100,
        TRUE                                                      ~ value
      ),
      ano = year(date),
      mes = month(date)
    ) %>%
    group_by(code, ano) %>%
    mutate(
      ytd_media_idx = cummean(value),
      ytd_fluxo     = cumsum(value),
      ytd_comp      = (cumprod(1 + value / 100) - 1) * 100
    ) %>%
    ungroup() %>%
    group_by(code) %>%
    mutate(
      base_dez_ant = ifelse(
        freq == "trimestral",
        value[match(paste0(ano - 1, "-4"), paste0(ano, "-", quarter(date)))],
        value[match(paste0(ano - 1, "-12"), paste0(ano, "-", mes))]
      ),
      base_ytd_idx = ytd_media_idx[match(paste0(ano - 1, "-", mes), paste0(ano, "-", mes))],
      ytd = case_when(
        tipo == "taxa_anual"                         ~ NA_real_,
        tipo %in% c("nivel", "nivel_dec", "taxa_pp") ~ value,
        tipo == "var_mensal"                         ~ ytd_comp,
        tipo == "fluxo"                              ~ ytd_fluxo,
        tipo %in% c("indice", "indice_sa")           ~ (ytd_media_idx / base_ytd_idx - 1) * 100,
        TRUE                                         ~ (value / base_dez_ant - 1) * 100
      )
    ) %>%
    select(-mom_pct_raw, -mm3_val, -mm3_pct, -mm12_val, -ytd_media_idx, -ytd_fluxo, -ytd_comp, -base_dez_ant, -base_ytd_idx, -mes) %>%
    ungroup() %>%
    filter(date >= data_corte_final)

  list(dados = dados_proc, tabela_mestre = tabela_mestre)
}

avaliar_cor_kpi <- function(valor, regra, config_pais) {
  if (is.na(valor) || regra == "neutro") return("neu")
  if (regra == "meta_ipca") {
    teto <- config_pais$meta_ipca_centro + config_pais$meta_ipca_banda
    piso <- config_pais$meta_ipca_centro - config_pais$meta_ipca_banda
    if (valor >= piso && valor <= teto) return("pos")
    return("neg")
  }
  if (regra == "maior_melhor") return(ifelse(valor >= 0, "pos", "neg"))
  if (regra == "menor_melhor") return(ifelse(valor <= 0, "pos", "neg"))
  "neu"
}

avaliar_tendencia <- function(yoy_pct, tipo_ind) {
  if (is.na(yoy_pct)) return("estavel")
  limiar <- dplyr::case_when(
    tipo_ind == "var_mensal" ~ 0.25,
    tipo_ind == "fluxo"      ~ 2.00,
    TRUE                     ~ 0.50
  )
  if (yoy_pct > limiar) return("alta")
  if (yoy_pct < -limiar) return("queda")
  "estavel"
}

montar_payload_json <- function(dados_proc, tabela_mestre, focus_anual, config_pais) {
  limpar_num <- function(x) {
    x <- round(x, 2)
    x[!is.finite(x)] <- NA_real_
    x
  }

  limpar_escalar <- function(x) {
    if (length(x) == 0 || is.na(x) || !is.finite(x)) return(NULL)
    round(x, 2)
  }

  lista_series <- function(cod, tipo_ind) {
    df <- dados_proc %>% filter(code == cod) %>% arrange(date)
    list(
      dates = format(df$date, "%Y-%m-%d"),
      level = limpar_num(df$value),
      mom   = limpar_num(df$mom),
      qoq   = limpar_num(df$qoq),
      yoy   = limpar_num(df$yoy),
      ytd   = limpar_num(df$ytd),
      acc12 = limpar_num(df$acum_12m),
      mm3   = limpar_num(df$mm3m)
    )
  }

  montar_matriz <- function(g) {
    ordem_grupo <- tabela_mestre %>% filter(grupo == g) %>% pull(code)
    df <- dados_proc %>%
      filter(grupo == g) %>%
      group_by(code) %>%
      filter(date == max(date, na.rm = TRUE)) %>%
      slice_tail(n = 1) %>%
      ungroup() %>%
      arrange(match(code, ordem_grupo))

    map(seq_len(nrow(df)), function(i) {
      r <- df[i, ]
      list(
        code          = r$code,
        name_pt       = r$indicador_pt,
        name_en       = r$indicador_en,
        desc_pt       = r$descricao_pt,
        desc_en       = r$descricao_en,
        fonte         = r$fonte_efetiva,
        freq          = r$freq,
        tipo          = r$tipo,
        sazonal       = r$sazonal,
        classificacao = r$classificacao,
        regra_cor     = r$regra_cor,
        ref_date      = format(r$date, "%Y-%m-%d"),
        value         = limpar_escalar(r$value),
        mom           = limpar_escalar(r$mom),
        qoq           = limpar_escalar(r$qoq),
        yoy           = limpar_escalar(r$yoy),
        ytd           = limpar_escalar(r$ytd),
        acc12         = limpar_escalar(r$acum_12m),
        mm3           = limpar_escalar(r$mm3m),
        trend_dir     = avaliar_tendencia(r$yoy_pct_trend, r$tipo),
        series        = lista_series(r$code, r$tipo)
      )
    })
  }

  montar_matriz_expectativas <- function() {
    base_mat <- montar_matriz("focus")

    if (is.null(focus_anual)) return(base_mat)

    df_f <- if (is.data.frame(focus_anual)) {
      tibble::as_tibble(focus_anual)
    } else if (is.list(focus_anual) && length(focus_anual) > 0) {
      dplyr::bind_rows(lapply(focus_anual, function(x) {
        if (!is.list(x)) return(NULL)
        tibble::tibble(
          indicador     = as.character(x$indicador),
          ano_ref       = as.character(x$ano_ref),
          mediana       = as.numeric(x$mediana),
          media         = as.numeric(x$media),
          minimo        = as.numeric(x$minimo),
          maximo        = as.numeric(x$maximo),
          data_pesquisa = as.character(x$data_pesquisa)
        )
      }))
    } else {
      tibble::tibble()
    }

    if (nrow(df_f) == 0 || !"indicador" %in% names(df_f)) return(base_mat)

    focus_map <- list(
      "IPCA" = list(
        code = "FOCUS_IPCA_ANO", tipo = "taxa_pp", regra = "meta_ipca",
        pt = "Focus: IPCA (Mediana %)", en = "Focus: CPI (Median %)",
        desc_pt = "Mediana das expectativas anuais do Boletim Focus (BCB) para o IPCA.",
        desc_en = "Annual median market expectations from the BCB Focus Survey for CPI (IPCA)."
      ),
      "PIB Total" = list(
        code = "FOCUS_PIB_ANO", tipo = "taxa_pp", regra = "maior_melhor",
        pt = "Focus: PIB Real (Mediana %)", en = "Focus: Real GDP (Median %)",
        desc_pt = "Mediana das expectativas anuais do Boletim Focus (BCB) para o crescimento do PIB real.",
        desc_en = "Annual median market expectations from the BCB Focus Survey for real GDP growth."
      ),
      "Selic" = list(
        code = "FOCUS_SELIC_ANO", tipo = "taxa_pp", regra = "neutro",
        pt = "Focus: Selic (Mediana %)", en = "Focus: Selic (Median %)",
        desc_pt = "Mediana das expectativas anuais do Boletim Focus (BCB) para a taxa Selic.",
        desc_en = "Annual median market expectations from the BCB Focus Survey for the Selic rate."
      ),
      "Câmbio" = list(
        code = "FOCUS_FX_ANO", tipo = "nivel_dec", regra = "neutro",
        pt = "Focus: Câmbio (R$/US$)", en = "Focus: FX Rate (BRL/USD)",
        desc_pt = "Mediana das expectativas anuais do Boletim Focus (BCB) para o câmbio nominal (R$/US$).",
        desc_en = "Annual median market expectations from the BCB Focus Survey for nominal FX (BRL/USD)."
      ),
      "Resultado primário" = list(
        code = "FOCUS_PRIM_ANO", tipo = "taxa_pp", regra = "menor_melhor",
        pt = "Focus: Primário (% PIB)", en = "Focus: Primary Bal. (% PIB)",
        desc_pt = "Mediana das expectativas anuais do Boletim Focus (BCB) para o resultado primário (% do PIB).",
        desc_en = "Annual median market expectations from the BCB Focus Survey for primary balance (% of GDP)."
      ),
      "Dívida bruta do governo geral" = list(
        code = "FOCUS_DBGG_ANO", tipo = "taxa_pp", regra = "menor_melhor",
        pt = "Focus: DBGG (% PIB)", en = "Focus: Gross Debt (% PIB)",
        desc_pt = "Mediana das expectativas anuais do Boletim Focus (BCB) para a Dívida Bruta (% do PIB).",
        desc_en = "Annual median market expectations from the BCB Focus Survey for Gross Debt (% of GDP)."
      )
    )

    df_f <- df_f %>%
      dplyr::mutate(
        indicador     = as.character(indicador),
        ano_ref       = as.character(ano_ref),
        mediana       = suppressWarnings(as.numeric(mediana)),
        media         = suppressWarnings(as.numeric(media)),
        minimo        = suppressWarnings(as.numeric(minimo)),
        maximo        = suppressWarnings(as.numeric(maximo)),
        data_pesquisa = as.character(data_pesquisa)
      )

    itens_anuais <- lapply(unique(df_f$indicador), function(ind) {
      cfg <- focus_map[[ind]]
      if (is.null(cfg)) return(NULL)
      sub <- df_f %>% dplyr::filter(indicador == ind) %>% dplyr::arrange(ano_ref)
      ult <- dplyr::slice_tail(sub, n = 1)
      ant <- if (nrow(sub) >= 2) sub[nrow(sub) - 1, ] else ult
      vals <- limpar_num(sub$mediana)
      dates_iso <- paste0(sub$ano_ref, "-12-01")
      ref_iso <- if (grepl("^\\d{4}-\\d{2}-\\d{2}$", ult$data_pesquisa)) ult$data_pesquisa else paste0(ult$ano_ref, "-12-01")

      med_num <- limpar_escalar(ult$mediana)
      ant_num <- limpar_escalar(ant$mediana)
      trend_dir <- if (!is.null(med_num) && !is.null(ant_num)) {
        if (med_num - ant_num > 0.10) "alta" else if (med_num - ant_num < -0.10) "queda" else "estavel"
      } else "estavel"

      list(
        code          = paste0(cfg$code, "_", ult$ano_ref),
        name_pt       = paste0(cfg$pt, " — ", ult$ano_ref),
        name_en       = paste0(cfg$en, " — ", ult$ano_ref),
        desc_pt       = paste0(cfg$desc_pt, " Última pesquisa: ", ult$data_pesquisa, " (mín: ", ult$minimo, ", máx: ", ult$maximo, ")."),
        desc_en       = paste0(cfg$desc_en, " Latest survey: ", ult$data_pesquisa, " (min: ", ult$minimo, ", max: ", ult$maximo, ")."),
        fonte         = "BCB Focus (OData)",
        freq          = "anual",
        tipo          = cfg$tipo,
        sazonal       = FALSE,
        classificacao = "antecedente",
        regra_cor     = cfg$regra,
        ref_date      = ref_iso,
        value         = med_num,
        mom           = med_num,
        qoq           = ant_num,
        yoy           = limpar_escalar(ult$media),
        ytd           = limpar_escalar(ult$minimo),
        acc12         = limpar_escalar(ult$maximo),
        mm3           = med_num,
        trend_dir     = trend_dir,
        series        = list(
          dates = dates_iso,
          level = vals,
          mom   = vals,
          qoq   = vals,
          yoy   = vals,
          ytd   = vals,
          acc12 = vals,
          mm3   = vals
        )
      )
    })

    c(base_mat, Filter(Negate(is.null), itens_anuais))
  }

  get_kpi_obj <- function(cod, col = "value", label_pt, label_en, sub_pt, sub_en, regra_override = NULL) {
    df <- dados_proc %>% filter(code == cod, !is.na(.data[[col]])) %>% arrange(date)
    if (nrow(df) == 0) return(NULL)
    r <- slice_tail(df, n = 1)
    regra <- if (!is.null(regra_override)) regra_override else r$regra_cor
    list(
      label_pt = label_pt,
      label_en = label_en,
      val      = limpar_escalar(r[[col]]),
      tipo     = r$tipo,
      col      = col,
      ref_date = format(r$date, "%Y-%m-%d"),
      sub_pt   = sub_pt,
      sub_en   = sub_en,
      trend    = avaliar_cor_kpi(r[[col]], regra, config_pais)
    )
  }

  selic_ult <- dados_proc %>% filter(code == "SELIC_OVER") %>% arrange(date) %>% slice_tail(n = 1) %>% pull(value)
  ipca_ult  <- dados_proc %>% filter(code == "IPCA_MOM", !is.na(acum_12m)) %>% arrange(date) %>% slice_tail(n = 1) %>% pull(acum_12m)
  exp_ult   <- dados_proc %>% filter(code == "FOCUS_IPCA_12M") %>% arrange(date) %>% slice_tail(n = 1) %>% pull(value)

  juro_ex_post <- if (length(selic_ult) > 0 && length(ipca_ult) > 0) round(((1 + selic_ult / 100) / (1 + ipca_ult / 100) - 1) * 100, 2) else NULL
  juro_ex_ante <- if (length(selic_ult) > 0 && length(exp_ult) > 0) round(((1 + selic_ult / 100) / (1 + exp_ult / 100) - 1) * 100, 2) else NULL

  abas <- list(
    resumo = list(
      title_pt = "Resumo da Conjuntura",
      title_en = "Economic Overview",
      subtitle_pt = "Diagnóstico atual seguido pelo cenário prospectivo",
      subtitle_en = "Current diagnosis followed by the forward-looking scenario",
      kpis = compact(list(
        get_kpi_obj("IBCBR_SA", "yoy", "IBC-Br (YoY)", "IBC-Br (YoY)", "Coincidente (não é projeção)", "Coincident (not a forecast)", "maior_melhor"),
        get_kpi_obj("IPCA_MOM", "acum_12m", "IPCA 12M", "CPI (IPCA) 12M", "Meta: 3,0% ± 1,5 p.p.", "Target: 3.0% ± 1.5 p.p.", "meta_ipca"),
        get_kpi_obj("PNADC_DESOC", "value", "Desocupação", "Unemployment Rate", "PNAD Contínua", "PNAD Contínua", "menor_melhor"),
        get_kpi_obj("SELIC_OVER", "value", "Selic Over", "Selic Policy Rate", "Política monetária", "Monetary policy", "neutro"),
        get_kpi_obj("FX_PTAX", "value", "Câmbio PTAX", "PTAX FX Rate", "R$ / US$", "BRL / USD", "neutro"),
        get_kpi_obj("DBGG_PIB", "value", "DBGG (% PIB)", "Gross Debt (% GDP)", "Solvência fiscal", "Fiscal solvency", "menor_melhor"),
        get_kpi_obj("NFSP_PRIM_PIB", "value", "Primário 12M (% PIB)", "Primary Bal. 12M (% GDP)", "BCB: (+) = déficit", "BCB: (+) = deficit", "menor_melhor"),
        if (!is.null(juro_ex_ante)) list(label_pt = "Juro Real Ex-Ante", label_en = "Ex-Ante Real Rate", val = juro_ex_ante, tipo = "taxa_pp", col = "value", ref_date = format(Sys.Date(), "%Y-%m-%d"), sub_pt = "Selic vs. Focus 12M", sub_en = "Selic vs. Focus 12M", trend = "neu") else NULL
      )),
      matrix = list()
    ),
    atividade = list(
      title_pt = "Atividade Econômica e Ciclos", title_en = "Economic Activity & Cycles",
      subtitle_pt = "PIB real, IBC-Br, indústria, comércio, serviços e confiança",
      subtitle_en = "Real GDP, IBC-Br, industry, retail, services, and confidence",
      kpis = compact(list(
        get_kpi_obj("IBCBR_SA", "mom", "IBC-Br (MoM Dessaz.)", "IBC-Br (m/m SA)", "Coincidente", "Coincident", "maior_melhor"),
        get_kpi_obj("PIM_PF_SA", "mom", "Indústria (MoM Dessaz.)", "Industry (m/m SA)", "PIM-PF / IBGE", "PIM-PF / IBGE", "maior_melhor"),
        get_kpi_obj("PMC_RESTRITO_SA", "mom", "Varejo Restrito (MoM)", "Core Retail (m/m SA)", "PMC / IBGE", "PMC / IBGE", "maior_melhor"),
        get_kpi_obj("PMS_SA", "mom", "Serviços (MoM Dessaz.)", "Services (m/m SA)", "PMS / IBGE", "PMS / IBGE", "maior_melhor")
      )),
      matrix = montar_matriz("atividade")
    ),
    trabalho = list(
      title_pt = "Mercado de Trabalho", title_en = "Labor Market",
      subtitle_pt = "PNAD Contínua (IBGE) e Novo CAGED",
      subtitle_en = "PNAD Contínua (IBGE) and Novo CAGED",
      kpis = compact(list(
        get_kpi_obj("PNADC_DESOC", "value", "Desocupação Oficial", "Official Unemployment", "Queda é favorável", "Lower is better", "menor_melhor"),
        get_kpi_obj("CAGED_SALDO", "value", "Estoque Formal (CAGED)", "Formal Jobs Stock", "Atenção: série de estoque", "Note: stock series", "maior_melhor"),
        get_kpi_obj("PNADC_SUBUTIL", "value", "Subutilização", "Underutilization", "Ociosidade ampla", "Broad labor slack", "menor_melhor"),
        get_kpi_obj("PNADC_MASSA", "yoy", "Massa Salarial Real", "Real Wage Bill", "Var. YoY", "YoY change", "maior_melhor")
      )),
      matrix = montar_matriz("trabalho")
    ),
    inflacao = list(
      title_pt = "Preços e Inflação", title_en = "Prices & Inflation",
      subtitle_pt = "IPCA cheio, núcleos, componentes e meta de inflação",
      subtitle_en = "Headline CPI, cores, components, and inflation target band",
      kpis = compact(list(
        get_kpi_obj("IPCA_MOM", "value", "IPCA Mensal", "CPI (IPCA) m/m", "% a.m.", "% m/m", "menor_melhor"),
        get_kpi_obj("IPCA_MOM", "acum_12m", "IPCA Acum. 12M", "CPI (IPCA) 12M", "Meta: 3,0% ± 1,5 p.p.", "Target: 3.0% ± 1.5 p.p.", "meta_ipca"),
        get_kpi_obj("IPCA_SERVICOS", "value", "IPCA Serviços", "Services CPI", "% a.m.", "% m/m", "menor_melhor"),
        get_kpi_obj("IGPM_MOM", "value", "IGP-M (FGV)", "IGP-M (FGV)", "% a.m.", "% m/m", "menor_melhor")
      )),
      matrix = montar_matriz("inflacao")
    ),
    externo = list(
      title_pt = "Setor Externo & Câmbio", title_en = "External Sector & FX",
      subtitle_pt = "PTAX, câmbio real efetivo, reservas e balanço de pagamentos",
      subtitle_en = "PTAX, REER, reserves, and balance of payments",
      kpis = compact(list(
        get_kpi_obj("FX_PTAX", "value", "Dólar PTAX", "USD/BRL PTAX", "R$ / US$", "BRL / USD", "neutro"),
        get_kpi_obj("RESERVAS_INT", "value", "Reservas Intern.", "Int. Reserves", "US$ milhões", "USD millions", "maior_melhor"),
        get_kpi_obj("BP_BC", "value", "Balança Comercial", "Trade Balance", "US$ milhões", "USD millions", "maior_melhor"),
        get_kpi_obj("BP_TC", "value", "Trans. Correntes", "Current Account", "US$ milhões", "USD millions", "maior_melhor")
      )),
      matrix = montar_matriz("externo")
    ),
    monetario = list(
      title_pt = "Monetário, Juros & Crédito", title_en = "Monetary Policy & Credit",
      subtitle_pt = "Selic, juro real, crédito nominal/real e inadimplência",
      subtitle_en = "Selic, real rates, nominal/real credit, and delinquency",
      kpis = compact(list(
        get_kpi_obj("SELIC_OVER", "value", "Selic Over", "Selic Rate", "% a.a.", "% y/y", "neutro"),
        if (!is.null(juro_ex_ante)) list(label_pt = "Juro Real Ex-Ante", label_en = "Ex-Ante Real Rate", val = juro_ex_ante, tipo = "taxa_pp", col = "value", ref_date = format(Sys.Date(), "%Y-%m-%d"), sub_pt = "Selic vs. Focus 12M", sub_en = "Selic vs. Focus 12M", trend = "neu") else NULL,
        if (!is.null(juro_ex_post)) list(label_pt = "Juro Real Ex-Post", label_en = "Ex-Post Real Rate", val = juro_ex_post, tipo = "taxa_pp", col = "value", ref_date = format(Sys.Date(), "%Y-%m-%d"), sub_pt = "Selic vs. IPCA 12M", sub_en = "Selic vs. CPI 12M", trend = "neu") else NULL,
        get_kpi_obj("INAD_TOTAL", "value", "Inadimplência Total", "Total Delinquency", "> 90 dias", "> 90 days", "menor_melhor")
      )),
      matrix = montar_matriz("monetario")
    ),
    fiscal = list(
      title_pt = "Setor Público (Fiscal)", title_en = "Public Sector (Fiscal)",
      subtitle_pt = "Convenção BCB: valor positivo (+) = déficit; negativo (-) = superávit",
      subtitle_en = "BCB convention: positive (+) = deficit; negative (-) = surplus",
      kpis = compact(list(
        get_kpi_obj("NFSP_PRIM_PIB", "value", "Primário 12M (% PIB)", "Primary 12M (% GDP)", "BCB: (+) = déficit", "BCB: (+) = deficit", "menor_melhor"),
        get_kpi_obj("NFSP_NOM_PIB", "value", "Nominal 12M (% PIB)", "Nominal 12M (% GDP)", "BCB: (+) = déficit", "BCB: (+) = deficit", "menor_melhor"),
        get_kpi_obj("DBGG_PIB", "value", "DBGG (% PIB)", "Gross Debt (% GDP)", "Dívida Bruta", "Gross Debt", "menor_melhor"),
        get_kpi_obj("DLSP_PIB", "value", "DLSP (% PIB)", "Net Debt (% GDP)", "Dívida Líquida", "Net Debt", "menor_melhor")
      )),
      matrix = montar_matriz("fiscal")
    ),
    focus = list(
      title_pt = "Expectativas de Mercado", title_en = "Market Expectations",
      subtitle_pt = "Séries mensais e projeções anuais (Boletim Focus / BCB / Ipeadata)",
      subtitle_en = "Monthly series and annual projections (BCB Focus / Ipeadata)",
      kpis = compact(list(
        get_kpi_obj("FOCUS_IPCA_12M", "value", "IPCA 12M (Mediana)", "CPI 12M (Median)", "% a.a.", "% y/y", "meta_ipca"),
        get_kpi_obj("FOCUS_IPCA_6M", "value", "IPCA 6M (Mediana)", "CPI 6M (Median)", "% a.a. anualiz.", "% y/y ann.", "meta_ipca")
      )),
      matrix = montar_matriz_expectativas()
    ),
    internacional = list(
      title_pt = "Cenário Internacional", title_en = "Global Environment",
      subtitle_pt = "Condições financeiras globais, curva dos EUA, risco e commodities",
      subtitle_en = "Global financial conditions, US curve, risk, and commodities",
      kpis = compact(list(
        get_kpi_obj("US10Y", "value", "US 10Y Treasury", "US 10Y Treasury", "% a.a. (FRED)", "% y/y (FRED)", "neutro"),
        get_kpi_obj("SPREAD_2S10S", "value", "Spread 10Y - 2Y EUA", "US 10Y - 2Y Spread", "% a.a.", "% y/y", "neutro"),
        get_kpi_obj("SP500_IDX", "yoy", "S&P 500 (YoY)", "S&P 500 (YoY)", "Renda variável EUA", "US equities", "maior_melhor"),
        get_kpi_obj("VIX_IDX", "value", "VIX", "VIX Index", "Volatilidade global", "Global volatility", "menor_melhor")
      )),
      matrix = montar_matriz("internacional")
    )
  )

  list(
    meta = list(
      id_pais          = config_pais$id_pais,
      nome_pt          = config_pais$nome_pt,
      nome_en          = config_pais$nome_en,
      autor            = config_pais$autor,
      registro         = config_pais$registro,
      registro_en      = config_pais$registro_en,
      repo_url         = config_pais$repo_url,
      gerado_em        = format(Sys.time(), "%Y-%m-%d %H:%M %Z"),
      meta_ipca_centro = config_pais$meta_ipca_centro,
      meta_ipca_banda  = config_pais$meta_ipca_banda
    ),
    focus_anual = focus_anual,
    tabs        = abas
  )
}