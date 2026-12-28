# =========================================================================
# CONFIGURAÇÃO DO PAÍS: BRASIL (BRL)
# =========================================================================

library(tibble)

config_pais <- list(
  id_pais          = "BR",
  nome_pt          = "Conjuntura Brasileira",
  nome_en          = "Brazil Economic Monitor",
  autor            = "Bruno Hassan Duarte de Campos",
  registro         = "Economista (CORECON/PR 9421)",
  registro_en      = "Economist (CORECON/PR 9421)",
  repo_url         = "https://github.com/hassanbru/conjuntura-brasil",
  moeda            = "BRL",
  meta_ipca_centro = 3.0,
  meta_ipca_banda  = 1.5,
  anos_historico   = 5,
  cache_ttl_horas  = 24
)

# Colunas da tabela_mestre:
# grupo, code, fonte_primaria, cod_primario, cod_ipea, freq, tipo, sazonal,
# classificacao, regra_cor, limiar_tendencia, indicador_pt, indicador_en,
# descricao_pt, descricao_en

tabela_mestre <- tibble::tribble(
  ~grupo, ~code, ~fonte_primaria, ~cod_primario, ~cod_ipea, ~freq, ~tipo, ~sazonal, ~classificacao, ~regra_cor, ~limiar_tendencia, ~indicador_pt, ~indicador_en, ~descricao_pt, ~descricao_en,

  # -----------------------------------------------------------------------
  # ATIVIDADE ECONÔMICA E CICLOS
  # -----------------------------------------------------------------------
  "atividade", "PIB_REAL_TRIM", "IBGE_SIDRA", "A VERIFICAR", "BM12_PIB12", "trimestral", "nivel", TRUE, "coincidente", "maior_melhor", 0.5,
    "PIB Real (Volume, Trim. Dessaz.)", "Real GDP (Volume, Quarterly SA)",
    "Produto Interno Bruto em volume (encadeado, dessazonalizado, IBGE). Exibido integralmente em nível.",
    "Chained volume Gross Domestic Product (seasonally adjusted, IBGE). Shown strictly in levels.",

  "atividade", "BM12_PIB12", "BCB_SGS", "4380", "BM12_PIB12", "mensal", "nivel", FALSE, "coincidente", "maior_melhor", 1.0,
    "PIB Nominal Mensal (R$ mi)", "Monthly Nominal GDP (BRL mn)",
    "Estimativa mensal do PIB a preços correntes (BCB). Exibido integralmente em nível.",
    "Monthly estimate of nominal GDP at current prices (BCB). Shown strictly in levels.",

  "atividade", "IBCBR_SA", "BCB_SGS", "24364", "SGS12_IBCBRDESSAZ12", "mensal", "indice_sa", TRUE, "coincidente", "maior_melhor", 0.5,
    "IBC-Br (Dessaz.)", "IBC-Br Economic Activity (SA)",
    "Índice de Atividade Econômica do Banco Central com ajuste sazonal, convertido integralmente em taxas (%).",
    "Central Bank Economic Activity Index, seasonally adjusted, converted strictly into growth rates (%).",

  "atividade", "PIM_PF_SA", "IPEADATA", NA_character_, "PIMPFN12_QIIGSNNAS12", "mensal", "indice_sa", TRUE, "coincidente", "maior_melhor", 0.5,
    "Indústria Geral (PIM-PF Dessaz.)", "Industrial Production (PIM-PF SA)",
    "Pesquisa Industrial Mensal - Produção Física (IBGE), ajustada sazonalmente e exibida em taxas (%).",
    "Monthly Industrial Survey - Physical Production (IBGE), seasonally adjusted, shown in growth rates (%).",

  "atividade", "PIM_PF_NSA", "IPEADATA", NA_character_, "PIMPFN12_QIIGNN12", "mensal", "indice", FALSE, "coincidente", "maior_melhor", 0.5,
    "Indústria Geral (PIM-PF s/ ajuste)", "Industrial Production (PIM-PF NSA)",
    "Produção física da indústria brasileira sem ajuste sazonal (IBGE), exibida em taxas (%).",
    "Brazilian industrial physical production without seasonal adjustment (IBGE), shown in growth rates (%).",

  "atividade", "PMC_RESTRITO_SA", "IPEADATA", NA_character_, "PMC12_IVVRNSA12", "mensal", "indice_sa", TRUE, "coincidente", "maior_melhor", 0.5,
    "Varejo Restrito (PMC Dessaz.)", "Core Retail Sales (PMC SA)",
    "Volume de vendas do comércio varejista restrito (IBGE), dessazonalizado, exibido em taxas (%).",
    "Core retail sales volume (IBGE), seasonally adjusted, shown in growth rates (%).",

  "atividade", "PMC_AMPLIADO_SA", "IPEADATA", NA_character_, "PMC12_IVVRNSAAMP12", "mensal", "indice_sa", TRUE, "coincidente", "maior_melhor", 0.5,
    "Varejo Ampliado (PMC Dessaz.)", "Broad Retail Sales (PMC SA)",
    "Volume de vendas do comércio varejista ampliado (IBGE), dessazonalizado, exibido em taxas (%).",
    "Broad retail sales volume (IBGE), seasonally adjusted, shown in growth rates (%).",

  "atividade", "PMS_SA", "IPEADATA", NA_character_, "PMS12_RRSSA12", "mensal", "indice_sa", TRUE, "coincidente", "maior_melhor", 0.5,
    "Serviços (PMS Dessaz.)", "Services Volume (PMS SA)",
    "Pesquisa Mensal de Serviços (IBGE), dessazonalizada, exibida em taxas (%).",
    "Monthly Services Survey (IBGE), seasonally adjusted, shown in growth rates (%).",

  "atividade", "CNI_NUCI", "IPEADATA", NA_character_, "CNI12_NUCAPD12", "mensal", "taxa_pp", TRUE, "coincidente", "maior_melhor", 0.5,
    "NUCI - Capacidade Instalada (%)", "Capacity Utilization - NUCI (%)",
    "Nível de Utilização da Capacidade Instalada na indústria de transformação (CNI), dessazonalizado.",
    "Manufacturing capacity utilization rate (CNI), seasonally adjusted.",

  "atividade", "FGV_ICC", "IPEADATA", NA_character_, "A VERIFICAR", "mensal", "indice_sa", TRUE, "antecedente", "maior_melhor", 1.0,
    "Confiança do Consumidor (FGV ICC)", "Consumer Confidence Index (FGV)",
    "Indicador antecedente do consumo das famílias medido pela FGV.",
    "Leading indicator of household consumption published by FGV.",

  "atividade", "FGV_ICI", "IPEADATA", NA_character_, "A VERIFICAR", "mensal", "indice_sa", TRUE, "antecedente", "maior_melhor", 1.0,
    "Confiança da Indústria (FGV ICI)", "Industrial Confidence Index (FGV)",
    "Indicador antecedente da atividade industrial e investimentos medido pela FGV.",
    "Leading indicator of industrial activity and investment published by FGV.",

  # -----------------------------------------------------------------------
  # MERCADO DE TRABALHO
  # -----------------------------------------------------------------------
  "trabalho", "PNADC_DESOC", "BCB_SGS", "24369", "PNADC12_TDESOC12", "mensal", "taxa_pp", FALSE, "defasado", "menor_melhor", 0.2,
    "Taxa de Desocupação (Oficial %)", "Unemployment Rate (Official %)",
    "Percentual de pessoas desocupadas na força de trabalho (PNAD Contínua/IBGE).",
    "Share of unemployed persons in the labor force (PNAD Contínua/IBGE).",

  "trabalho", "PNADC_DESOC_SA", "IPEADATA", NA_character_, "PNADC12_TDESOCMD12", "mensal", "taxa_pp", TRUE, "defasado", "menor_melhor", 0.2,
    "Desocupação (Mensal. Dessaz. %)", "Unemployment Rate (Monthly SA %)",
    "Estimativa mensalizada e dessazonalizada da taxa de desocupação.",
    "Monthly seasonally adjusted estimate of the unemployment rate.",

  "trabalho", "PNADC_SUBUTIL", "IPEADATA", NA_character_, "PNADC12_TSUBOCFT12", "mensal", "taxa_pp", FALSE, "defasado", "menor_melhor", 0.3,
    "Taxa Composta de Subutilização (%)", "Composite Underutilization Rate (%)",
    "Medida ampla de ociosidade da mão de obra (IBGE).",
    "Broad measure of labor slack (IBGE).",

  "trabalho", "PNADCT_REND", "IPEADATA", NA_character_, "PNADCT_RRETUF", "trimestral", "nivel", FALSE, "coincidente", "maior_melhor", 1.0,
    "Rendimento Médio Real (Trim., R$)", "Average Real Earnings (Quarterly, BRL)",
    "Rendimento médio mensal real efetivo (PNAD Contínua Trimestral/IBGE).",
    "Average real monthly earnings (Quarterly PNAD Contínua/IBGE).",

  "trabalho", "PNADC_MASSA", "IPEADATA", NA_character_, "PNADC12_MRRTE12", "mensal", "indice", FALSE, "coincidente", "maior_melhor", 1.0,
    "Massa de Rendimento Real", "Real Wage Bill",
    "Soma total dos rendimentos reais efetivos de todos os ocupados (IBGE), exibida em taxas (%).",
    "Total sum of real earnings of all employed workers (IBGE), shown in growth rates (%).",

  "trabalho", "CAGED_SALDO", "BCB_SGS", "28763", "A VERIFICAR", "mensal", "nivel", FALSE, "coincidente", "maior_melhor", 10.0,
    "Estoque de Emprego Formal (CAGED)", "Formal Employment Stock (CAGED)",
    "Vínculos formais ativos (CAGED/MTE). Exibido integralmente em nível.",
    "Active formal employment contracts (CAGED/Ministry of Labor). Shown strictly in levels.",

  # -----------------------------------------------------------------------
  # PREÇOS E INFLAÇÃO
  # -----------------------------------------------------------------------
  "inflacao", "IPCA_MOM", "BCB_SGS", "433", "PRECOS12_IPCAG12", "mensal", "var_mensal", FALSE, "coincidente", "menor_melhor", 0.1,
    "IPCA Geral (%)", "Headline CPI - IPCA (%)",
    "Variação mensal do Índice Nacional de Preços ao Consumidor Amplo (IBGE). A coluna 12M mostra o acumulado em 12 meses comparado à meta do CMN.",
    "Monthly change in the Broad National Consumer Price Index (IBGE). The 12M column displays the 12-month cumulative rate vs. the CMN target band.",

  "inflacao", "IPCA_EX0", "BCB_SGS", "11427", "A VERIFICAR", "mensal", "var_mensal", FALSE, "coincidente", "menor_melhor", 0.1,
    "Núcleo IPCA EX0 (%)", "Core CPI - IPCA EX0 (%)",
    "Núcleo por exclusão de alimentação no domicílio e administrados (BCB).",
    "Exclusion core CPI removing food-at-home and regulated prices (BCB).",

  "inflacao", "IPCA_MA", "BCB_SGS", "11426", "A VERIFICAR", "mensal", "var_mensal", FALSE, "coincidente", "menor_melhor", 0.1,
    "Núcleo IPCA Médias Aparadas (%)", "Core CPI - Trimmed Means (%)",
    "Núcleo por médias aparadas com suavização (BCB).",
    "Smoothed trimmed-means core CPI (BCB).",

  "inflacao", "IPCA_LIVRES", "BCB_SGS", "11428", "A VERIFICAR", "mensal", "var_mensal", FALSE, "coincidente", "menor_melhor", 0.1,
    "IPCA Preços Livres (%)", "CPI - Market Prices (%)",
    "Componente de preços livres do IPCA.",
    "Market-determined prices component of IPCA.",

  "inflacao", "IPCA_ADMIN", "BCB_SGS", "4449", "A VERIFICAR", "mensal", "var_mensal", FALSE, "coincidente", "menor_melhor", 0.1,
    "IPCA Administrados (%)", "CPI - Regulated Prices (%)",
    "Preços monitorados por contrato ou governo.",
    "Government-regulated or contract-indexed prices.",

  "inflacao", "IPCA_SERVICOS", "BCB_SGS", "10844", "A VERIFICAR", "mensal", "var_mensal", FALSE, "defasado", "menor_melhor", 0.1,
    "IPCA Serviços (%)", "CPI - Services (%)",
    "Inflação de serviços, mais inercial e ligada ao mercado de trabalho.",
    "Services inflation, stickier and closely linked to labor market slack.",

  "inflacao", "IPCA_INDUSTR", "BCB_SGS", "27863", "A VERIFICAR", "mensal", "var_mensal", FALSE, "coincidente", "menor_melhor", 0.1,
    "IPCA Bens Industriais (%)", "CPI - Industrial Goods (%)",
    "Inflação de bens industriais.",
    "Industrial goods inflation.",

  "inflacao", "IPCA_ALIMENT", "BCB_SGS", "1635", "A VERIFICAR", "mensal", "var_mensal", FALSE, "coincidente", "menor_melhor", 0.2,
    "IPCA Alimentação e Bebidas (%)", "CPI - Food & Beverages (%)",
    "Grupo de alimentação e bebidas do IPCA.",
    "Food and beverages component of IPCA.",

  "inflacao", "INPC_MOM", "BCB_SGS", "188", "PRECOS12_INPCBR12", "mensal", "var_mensal", FALSE, "coincidente", "menor_melhor", 0.1,
    "INPC Geral (%)", "INPC - Lower-Income CPI (%)",
    "Índice Nacional de Preços ao Consumidor (IBGE).",
    "National Consumer Price Index (IBGE).",

  "inflacao", "IGPM_MOM", "BCB_SGS", "189", "IGP12_IGPMG12", "mensal", "var_mensal", FALSE, "antecedente", "menor_melhor", 0.2,
    "IGP-M (%)", "IGP-M General Price Index (%)",
    "Índice Geral de Preços - Mercado (FGV).",
    "General Price Index - Market (FGV).",

  "inflacao", "IPADI_MOM", "IPEADATA", NA_character_, "IGP12_IPADIG12", "mensal", "var_mensal", FALSE, "antecedente", "menor_melhor", 0.2,
    "IPA-DI (%)", "Producer Price Index - IPA-DI (%)",
    "Índice de Preços ao Produtor Amplo (FGV).",
    "Broad Producer Price Index (FGV).",

  # -----------------------------------------------------------------------
  # SETOR EXTERNO & CÂMBIO — todos exibidos em nível (PTAX com 2 decimais)
  # -----------------------------------------------------------------------
  "externo", "FX_PTAX", "BCB_SGS", "3698", "BM12_ERV12", "mensal", "nivel_dec", FALSE, "antecedente", "neutro", 0.05,
    "Câmbio Nominal PTAX (R$/US$)", "Nominal FX Rate PTAX (BRL/USD)",
    "Taxa de câmbio média mensal de venda (PTAX/BCB). Exibida em nível com 2 casas decimais.",
    "Monthly average selling exchange rate (PTAX/BCB). Shown in levels with 2 decimal places.",

  "externo", "FX_REER", "BCB_SGS", "11752", "A VERIFICAR", "mensal", "nivel", FALSE, "coincidente", "neutro", 1.0,
    "Câmbio Real Efetivo (IPCA)", "Real Effective Exchange Rate (REER)",
    "Índice de taxa de câmbio real efetiva ponderada pelo comércio exterior (BCB). Exibido em nível.",
    "Trade-weighted real effective exchange rate index (BCB). Shown in levels.",

  "externo", "RESERVAS_INT", "BCB_SGS", "3546", "A VERIFICAR", "mensal", "nivel", FALSE, "coincidente", "maior_melhor", 1000,
    "Reservas Internacionais (US$ mi)", "International Reserves (USD mn)",
    "Estoque total de reservas internacionais no conceito liquidez (BCB).",
    "Total international reserves, liquidity concept (BCB).",

  "externo", "BP_BC", "IPEADATA", NA_character_, "BPAG12_BC12", "mensal", "nivel", FALSE, "coincidente", "maior_melhor", 500,
    "Balança Comercial (US$ mi)", "Trade Balance (USD mn)",
    "Saldo mensal entre exportações e importações de bens (BPM6/BCB). Exibido em nível.",
    "Monthly goods trade balance (BPM6/BCB). Shown in levels.",

  "externo", "BP_TC", "IPEADATA", NA_character_, "BPAG12_TC12", "mensal", "nivel", FALSE, "coincidente", "maior_melhor", 500,
    "Transações Correntes (US$ mi)", "Current Account Balance (USD mn)",
    "Saldo líquido de bens, serviços e rendas com o exterior (BPM6/BCB). Exibido em nível.",
    "Net current account balance (BPM6/BCB). Shown in levels.",

  "externo", "BP_IDP", "IPEADATA", NA_character_, "BPAG12_IDP12", "mensal", "nivel", FALSE, "coincidente", "maior_melhor", 500,
    "IDP - Inv. Direto no País (US$ mi)", "Foreign Direct Investment (USD mn)",
    "Saldo líquido de Investimento Direto no País (BPM6/BCB). Exibido em nível.",
    "Net Foreign Direct Investment inflows (BPM6/BCB). Shown in levels.",

  "externo", "RISCO_EMBI", "IPEADATA", NA_character_, "A VERIFICAR", "mensal", "nivel", FALSE, "antecedente", "menor_melhor", 10,
    "Risco-País (EMBI+ Brasil, pts)", "Country Risk (EMBI+ Brazil, bps)",
    "Prêmio de risco soberano em pontos-base.",
    "Sovereign risk spread in basis points.",

  # -----------------------------------------------------------------------
  # MONETÁRIO, JUROS & CRÉDITO
  # -----------------------------------------------------------------------
  "monetario", "SELIC_OVER", "BCB_SGS", "4189", "PAN12_TJOVER12", "mensal", "taxa_anual", FALSE, "antecedente", "neutro", 0.25,
    "Taxa Selic Over (% a.a.)", "Selic Policy Rate (% y/y)",
    "Taxa anualizada: MoM/Ult = atual; QoQ/Ant = trimestre passado; YoY = ano passado; MM 3M = média 3M.",
    "Annualized rate: MoM/Latest = current; QoQ/Prev = last quarter; YoY = last year; 3M MA = 3-month average.",

  "monetario", "CRED_TOTAL_NOM", "BCB_SGS", "20539", "BM12_CS12", "mensal", "nivel", FALSE, "coincidente", "neutro", 1.0,
    "Crédito Total Nominal (R$ mi)", "Total Credit Nominal (BRL mn)",
    "Estoque total da carteira de crédito do SFN em termos nominais.",
    "Total financial system credit stock in nominal terms.",

  "monetario", "CRED_LIVRES", "IPEADATA", NA_character_, "BM12_CRLS12", "mensal", "nivel", FALSE, "coincidente", "neutro", 1.0,
    "Crédito Rec. Livres Nominal (R$ mi)", "Non-Earmarked Credit Nominal (BRL mn)",
    "Saldo da carteira de crédito com recursos livres.",
    "Non-earmarked market-rate credit portfolio stock.",

  "monetario", "CRED_PF", "IPEADATA", NA_character_, "BM12_CSPF12", "mensal", "nivel", FALSE, "coincidente", "neutro", 1.0,
    "Crédito PF Nominal (R$ mi)", "Household Credit Nominal (BRL mn)",
    "Estoque nominal de crédito concedido a Pessoas Físicas.",
    "Nominal credit stock extended to households.",

  "monetario", "CRED_PJ", "IPEADATA", NA_character_, "BM12_CSPJ12", "mensal", "nivel", FALSE, "coincidente", "neutro", 1.0,
    "Crédito PJ Nominal (R$ mi)", "Corporate Credit Nominal (BRL mn)",
    "Estoque nominal de crédito concedido a Pessoas Jurídicas.",
    "Nominal credit stock extended to corporations.",

  "monetario", "CRED_CONC", "IPEADATA", NA_character_, "BM12_CCA12", "mensal", "fluxo", FALSE, "antecedente", "maior_melhor", 1.0,
    "Concessões de Crédito Nominal (R$ mi)", "New Credit Originations Nominal (BRL mn)",
    "Volume mensal de novas operações de crédito contratadas no SFN.",
    "Monthly volume of new credit originations in the financial system.",

  "monetario", "INAD_TOTAL", "BCB_SGS", "21082", "BM12_CIN12", "mensal", "taxa_pp", FALSE, "defasado", "menor_melhor", 0.1,
    "Inadimplência Total (%)", "Total Delinquency Rate (%)",
    "Percentual da carteira total do SFN com atraso superior a 90 dias.",
    "Share of total credit portfolio overdue by more than 90 days.",

  "monetario", "INAD_PF", "IPEADATA", NA_character_, "BM12_CINPF12", "mensal", "taxa_pp", FALSE, "defasado", "menor_melhor", 0.1,
    "Inadimplência PF (%)", "Household Delinquency Rate (%)",
    "Atrasos superiores a 90 dias na carteira de Pessoas Físicas.",
    "Delinquency rate (>90 days) on household loans.",

  "monetario", "INAD_PJ", "IPEADATA", NA_character_, "BM12_CINPJ12", "mensal", "taxa_pp", FALSE, "defasado", "menor_melhor", 0.1,
    "Inadimplência PJ (%)", "Corporate Delinquency Rate (%)",
    "Atrasos superiores a 90 dias na carteira de Pessoas Jurídicas.",
    "Delinquency rate (>90 days) on corporate loans.",

  "monetario", "JUROS_TOTAL", "IPEADATA", NA_character_, "BM12_CTJ12", "mensal", "taxa_anual", FALSE, "coincidente", "menor_melhor", 0.3,
    "Taxa Média de Juros Total (% a.a.)", "Avg. Lending Rate Total (% y/y)",
    "Taxa anualizada: MoM/Ult = atual; QoQ/Ant = trimestre passado; YoY = ano passado; MM 3M = média 3M.",
    "Annualized rate: MoM/Latest = current; QoQ/Prev = last quarter; YoY = last year; 3M MA = 3-month average.",

  "monetario", "JUROS_LIVRES", "IPEADATA", NA_character_, "BM12_CRLTJ12", "mensal", "taxa_anual", FALSE, "coincidente", "menor_melhor", 0.3,
    "Taxa Média Rec. Livres (% a.a.)", "Avg. Lending Rate Non-Earmarked (% y/y)",
    "Taxa anualizada: MoM/Ult = atual; QoQ/Ant = trimestre passado; YoY = ano passado; MM 3M = média 3M.",
    "Annualized rate: MoM/Latest = current; QoQ/Prev = last quarter; YoY = last year; 3M MA = 3-month average.",

  "monetario", "SPREAD_TOTAL", "IPEADATA", NA_character_, "BM12_CSD12", "mensal", "taxa_anual", FALSE, "coincidente", "menor_melhor", 0.2,
    "Spread Bancário Médio (%)", "Average Banking Spread (%)",
    "Taxa anualizada: MoM/Ult = atual; QoQ/Ant = trimestre passado; YoY = ano passado; MM 3M = média 3M.",
    "Annualized rate: MoM/Latest = current; QoQ/Prev = last quarter; YoY = last year; 3M MA = 3-month average.",

  "monetario", "PRAZO_MEDIO", "IPEADATA", NA_character_, "BM12_CPCA12", "mensal", "nivel", FALSE, "coincidente", "maior_melhor", 0.5,
    "Prazo Médio da Carteira (Meses)", "Avg. Loan Maturity (Months)",
    "Prazo médio em meses da carteira total de crédito do SFN.",
    "Average maturity in months of the total credit portfolio.",

  "monetario", "DI_CURTO", "BCB_SGS", "A VERIFICAR", "A VERIFICAR", "mensal", "taxa_anual", FALSE, "antecedente", "neutro", 0.2,
    "Curva de Juros - DI Curto (1A)", "Yield Curve - Short DI (1Y)",
    "Taxa prefixada anualizada de 1 ano.",
    "1-year annualized fixed interest rate.",

  "monetario", "DI_LONGO", "BCB_SGS", "A VERIFICAR", "A VERIFICAR", "mensal", "taxa_anual", FALSE, "antecedente", "neutro", 0.2,
    "Curva de Juros - DI Longo (5A)", "Yield Curve - Long DI (5Y)",
    "Taxa prefixada anualizada de 5 anos.",
    "5-year annualized fixed interest rate.",

  # -----------------------------------------------------------------------
  # SETOR PÚBLICO (FISCAL)
  # -----------------------------------------------------------------------
  "fiscal", "NFSP_PRIM_PIB", "BCB_SGS", "5793", "BM12_NFSPPYS12", "mensal", "taxa_pp", FALSE, "coincidente", "menor_melhor", 0.2,
    "NFSP Primário 12M (% PIB)", "Primary Balance 12M (% GDP)",
    "Convenção BCB: valor POSITIVO = DÉFICIT; valor NEGATIVO = SUPERÁVIT.",
    "BCB convention: POSITIVE = DEFICIT; NEGATIVE = SURPLUS.",

  "fiscal", "NFSP_PRIM_BRL", "IPEADATA", NA_character_, "BM12_NFSPPNAS12", "mensal", "nivel", FALSE, "coincidente", "menor_melhor", 1000,
    "NFSP Primário 12M (R$ mi)", "Primary Balance 12M (BRL mn)",
    "Convenção BCB: valor POSITIVO = DÉFICIT; valor NEGATIVO = SUPERÁVIT.",
    "BCB convention: POSITIVE = DEFICIT; NEGATIVE = SURPLUS.",

  "fiscal", "NFSP_NOM_PIB", "BCB_SGS", "5727", "BM12_NFSPNYS12", "mensal", "taxa_pp", FALSE, "coincidente", "menor_melhor", 0.3,
    "NFSP Nominal 12M (% PIB)", "Nominal Balance 12M (% GDP)",
    "Inclui juros nominais. Convenção BCB: POSITIVO = DÉFICIT; NEGATIVO = SUPERÁVIT.",
    "Includes nominal interest. BCB convention: POSITIVE = DEFICIT; NEGATIVE = SURPLUS.",

  "fiscal", "NFSP_NOM_BRL", "IPEADATA", NA_character_, "BM12_NFSPNNAS12", "mensal", "nivel", FALSE, "coincidente", "menor_melhor", 1000,
    "NFSP Nominal 12M (R$ mi)", "Nominal Balance 12M (BRL mn)",
    "Convenção BCB: valor POSITIVO = DÉFICIT; valor NEGATIVO = SUPERÁVIT.",
    "BCB convention: POSITIVE = DEFICIT; NEGATIVE = SURPLUS.",

  "fiscal", "JUROS_FED_PIB", "IPEADATA", NA_character_, "BM12_NFGFJNYS12", "mensal", "taxa_pp", FALSE, "coincidente", "menor_melhor", 0.2,
    "Juros Gov. Fed/BC 12M (% PIB)", "Fed/CB Interest 12M (% GDP)",
    "Despesa líquida de juros nominais acumulada em 12 meses (% PIB).",
    "12-month net nominal interest expense (% of GDP).",

  "fiscal", "JUROS_FED_BRL", "IPEADATA", NA_character_, "BM12_NFGFJNNAS12", "mensal", "nivel", FALSE, "coincidente", "menor_melhor", 1000,
    "Juros Gov. Fed/BC 12M (R$ mi)", "Fed/CB Interest 12M (BRL mn)",
    "Despesa líquida de juros nominais acumulada em 12 meses (R$ milhões).",
    "12-month net nominal interest expense (BRL millions).",

  "fiscal", "DBGG_PIB", "BCB_SGS", "13762", "A VERIFICAR", "mensal", "taxa_pp", FALSE, "defasado", "menor_melhor", 0.5,
    "Dívida Bruta - DBGG (% PIB)", "Gross Public Debt - DBGG (% GDP)",
    "Dívida Bruta do Governo Geral (metodologia BCB) em % do PIB.",
    "General Government Gross Debt (BCB methodology) as % of GDP.",

  "fiscal", "DLSP_PIB", "BCB_SGS", "4513", "BM12_DTSPY12", "mensal", "taxa_pp", FALSE, "defasado", "menor_melhor", 0.5,
    "Dívida Líquida - DLSP (% PIB)", "Net Public Debt - DLSP (% GDP)",
    "Dívida Líquida do Setor Público em % do PIB.",
    "Public Sector Net Debt as % of GDP.",

  "fiscal", "DLSP_BRL", "IPEADATA", NA_character_, "BM12_DTSPN12", "mensal", "nivel", FALSE, "defasado", "menor_melhor", 1000,
    "Dívida Líquida - DLSP (R$ mi)", "Net Public Debt - DLSP (BRL mn)",
    "Estoque da Dívida Líquida do Setor Público em R$ milhões.",
    "Public Sector Net Debt stock in BRL millions.",

  "fiscal", "ARREC_FED", "IPEADATA", NA_character_, "SRF12_TOTGER12", "mensal", "nivel", FALSE, "coincidente", "maior_melhor", 1.0,
    "Arrecadação Federal Nominal (R$ mi)", "Federal Tax Revenue Nominal (BRL mn)",
    "Arrecadação mensal bruta administrada pela Receita Federal. Exibida em nível.",
    "Gross monthly tax revenue collected by the Federal Revenue Service. Shown in levels.",

  # -----------------------------------------------------------------------
  # CENÁRIOS & EXPECTATIVAS (FOCUS)
  # -----------------------------------------------------------------------
  "focus", "FOCUS_IPCA_12M", "IPEADATA", NA_character_, "BM12_IPCAEXP1212", "mensal", "taxa_pp", FALSE, "antecedente", "meta_ipca", 0.1,
    "Focus: IPCA 12M (Mediana % a.a.)", "Focus: CPI 12M Ahead (Median % y/y)",
    "Mediana das expectativas de mercado (Relatório Focus/BCB) para o IPCA nos próximos 12 meses.",
    "Market consensus median (BCB Focus Survey) for CPI inflation over the next 12 months.",

  "focus", "FOCUS_IPCA_6M", "IPEADATA", NA_character_, "BM12_IPCAEXP612", "mensal", "taxa_pp", FALSE, "antecedente", "meta_ipca", 0.1,
    "Focus: IPCA 6M (Mediana % a.a.)", "Focus: CPI 6M Ahead (Median % y/y)",
    "Mediana das expectativas de mercado (Focus/BCB) para a inflação anualizada nos próximos 6 meses.",
    "Market consensus median (BCB Focus Survey) for annualized inflation over the next 6 months.",

  # -----------------------------------------------------------------------
  # INTERNACIONAL (ordem definida: Ouro, Brent, WTI, S&P 500, VIX,
  # Spread Treasury 10Y-2Y, Treasury 10Y, Treasury 2Y)
  # -----------------------------------------------------------------------
  "internacional", "OURO_USD", "YAHOO", "GC=F", "A VERIFICAR", "mensal", "nivel_dec", FALSE, "antecedente", "neutro", 1.0,
    "Ouro (US$/onça)", "Gold (USD/oz)",
    "Cotação de referência do ouro em USD por onça.",
    "Benchmark gold price in USD per ounce.",

  "internacional", "PETROLEO_USD", "YAHOO", "BZ=F", "A VERIFICAR", "mensal", "nivel_dec", FALSE, "antecedente", "neutro", 1.0,
    "Petróleo Brent (US$/barril)", "Brent Crude Oil (USD/bbl)",
    "Preço de referência do petróleo bruto Brent em USD por barril.",
    "Benchmark Brent crude oil price in USD per barrel.",

  "internacional", "WTI_USD", "YAHOO", "CL=F", "A VERIFICAR", "mensal", "nivel_dec", FALSE, "antecedente", "neutro", 1.0,
    "Petróleo WTI (US$/barril)", "WTI Crude Oil (USD/bbl)",
    "Preço de referência do petróleo bruto WTI em USD por barril.",
    "Benchmark WTI crude oil price in USD per barrel.",

  "internacional", "SP500_IDX", "YAHOO", "^GSPC", "A VERIFICAR", "mensal", "nivel_dec", FALSE, "antecedente", "maior_melhor", 1.0,
    "S&P 500", "S&P 500 Index",
    "Índice acionário S&P 500, exibido em taxas (%) na matriz.",
    "S&P 500 equity index, shown as growth rates (%) in the matrix.",

  "internacional", "VIX_IDX", "FRED", "VIXCLS", "A VERIFICAR", "mensal", "taxa_anual", FALSE, "antecedente", "menor_melhor", 1.0,
    "Índice de Volatilidade VIX (% a.a.)", "VIX Volatility Index (% y/y)",
    "Taxa anualizada de volatilidade implícita: MoM/Ult = atual; QoQ/Ant = trimestre passado; YoY = ano passado; MM 3M = média 3M.",
    "Annualized implied volatility rate: MoM/Latest = current; QoQ/Prev = last quarter; YoY = last year; 3M MA = 3-month average.",

  "internacional", "SPREAD_2S10S", "DERIVADA", NA_character_, NA_character_, "mensal", "taxa_anual", FALSE, "antecedente", "neutro", 0.1,
    "Spread Treasury 10Y - 2Y (% a.a.)", "US Treasury 10Y - 2Y Spread (% y/y)",
    "Diferença entre a taxa anualizada do Treasury de 10 anos e a do Treasury de 2 anos (% a.a.).",
    "Difference between the 10-year and 2-year US Treasury yields (% y/y).",

  "internacional", "US10Y", "FRED", "GS10", "A VERIFICAR", "mensal", "taxa_anual", FALSE, "antecedente", "neutro", 0.1,
    "Treasury EUA 10 Anos (% a.a.)", "US 10-Year Treasury Yield (%)",
    "Taxa anualizada: MoM/Ult = atual; QoQ/Ant = trimestre passado; YoY = ano passado; MM 3M = média 3M.",
    "Annualized rate: MoM/Latest = current; QoQ/Prev = last quarter; YoY = last year; 3M MA = 3-month average.",

  "internacional", "US2Y", "FRED", "GS2", "A VERIFICAR", "mensal", "taxa_anual", FALSE, "antecedente", "neutro", 0.1,
    "Treasury EUA 2 Anos (% a.a.)", "US 2-Year Treasury Yield (%)",
    "Taxa anualizada do título de 2 anos dos EUA (FRED).",
    "Annualized US 2-year Treasury yield (FRED).",

  "internacional", "COMM_IDX", "IPEADATA", NA_character_, "A VERIFICAR", "mensal", "indice", FALSE, "antecedente", "maior_melhor", 1.0,
    "Índice de Commodities (IC-Br)", "Commodities Index (IC-Br)",
    "Índice de commodities em BRL, exibido em taxas (%).",
    "Commodities index in BRL, shown in growth rates (%).",

  "internacional", "TERMOS_TROCA", "IPEADATA", NA_character_, "A VERIFICAR", "mensal", "indice", FALSE, "coincidente", "maior_melhor", 1.0,
    "Termos de Troca", "Terms of Trade",
    "Razão entre preços de exportação e importação, exibida em taxas (%).",
    "Ratio of export prices to import prices, shown in growth rates (%)."
)