#!/usr/bin/env bash
#
# download_pdfs.sh — baixa os PDFs de acesso aberto da base
# "Base_Dados_Termoquimica_Recente_DCM_NextFuel.xlsx".
#
# Uso:
#   bash download_pdfs.sh
#
# Os PDFs são salvos na subpasta ./pdf_out/. Artigos pagos (Elsevier,
# Springer, ACS, RSC) NÃO podem ser baixados anonimamente — use o acesso
# institucional/CAPES pelo DOI (ver LINKS.md). Estes estão listados no
# final do script apenas como referência (comentados).
#
set -u
OUT="pdf_out"
mkdir -p "$OUT"
UA="Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/122.0 Safari/537.36"

# get <arquivo_de_saida> <url> [url_alternativa...]
get() {
  local out="$1"; shift
  if [[ -s "$OUT/$out" ]]; then
    echo "  [skip] $out (já existe)"; return 0
  fi
  local url
  for url in "$@"; do
    echo "  -> $url"
    if curl -fsSL -A "$UA" --retry 3 --retry-delay 2 --max-time 180 \
            "$url" -o "$OUT/$out"; then
      # valida que é mesmo um PDF
      if head -c 4 "$OUT/$out" | grep -q '%PDF'; then
        echo "  [ok]   $out ($(du -h "$OUT/$out" | cut -f1))"
        return 0
      else
        echo "  [warn] resposta não é PDF, tentando próxima fonte..."
        rm -f "$OUT/$out"
      fi
    fi
  done
  echo "  [FAIL] $out — nenhuma fonte funcionou"
  return 1
}

echo "== Acesso aberto (baixáveis) =="

echo "[01] Molecules 29(18):4325 — HDO de bio-óleo (revisão)"
get "01_Molecules-2024-HDO-review.pdf" \
    "https://www.mdpi.com/1420-3049/29/18/4325/pdf" \
    "https://hal.science/hal-04824839v1/file/molecules-29-04325.pdf"

echo "[04] Energy & Fuels 37(24) — Biomassa a blendstocks via CFP+hidrotratamento"
get "04_EnergyFuels-2023-CFP-blendstocks.pdf" \
    "https://pmc.ncbi.nlm.nih.gov/articles/PMC10749445/pdf/" \
    "https://docs.nrel.gov/docs/fy24osti/87360.pdf"

echo "[06] DOE BETO 2023 — Gaseificação+FT (SDI/EST peer review)"
get "06_DOE-BETO-2023-SDI-EST.pdf" \
    "https://www.energy.gov/sites/default/files/2023-05/beto-10-project-peer-review-sdi-est-apr-2023-summers.pdf"

echo "[07] Frontiers in Chemistry 11:1067488 — Feedstocks renováveis em FCC"
get "07_FrontChem-2023-FCC-renewable.pdf" \
    "https://www.frontiersin.org/articles/10.3389/fchem.2023.1067488/pdf" \
    "https://www.frontiersin.org/journals/chemistry/articles/10.3389/fchem.2023.1067488/pdf"

echo "[16] Energy & Fuels 2025 — Opportunity Assessment SAF via CFP ex situ"
get "16_EnergyFuels-2025-SAF-opportunity.pdf" \
    "https://pmc.ncbi.nlm.nih.gov/articles/PMC12621182/pdf/"

echo "[17] Biotechnology for Biofuels 11 (2018) — LCA HTL resíduos florestais BC"
get "17_BiotechBiofuels-2018-HTL-LCA.pdf" \
    "https://biotechnologyforbiofuels.biomedcentral.com/counter/pdf/10.1186/s13068-018-1019-x.pdf"

echo
echo "== Possivelmente com PDF livre em repositório (tentar) =="

echo "[14] Green Chemistry 26:9768 — Woody biomass a SAF via CFP (DOI 10.1039/D4GC03333G)"
echo "     PDF do editor é pago; procurar cópia livre em NREL research-hub / OSTI:"
echo "     https://research-hub.nrel.gov/en/publications/opening-pathways-for-the-conversion-of-woody-biomass-into-sustain"

echo
echo "== Pagos (NÃO baixáveis anonimamente — usar DOI via CAPES) =="
cat <<'EOF'
  [02] Energy Conversion & Management 268:115956  https://doi.org/10.1016/j.enconman.2022.115956   (Elsevier)
  [03] Frontiers in Energy 18:550                  https://doi.org/10.1007/s11708-024-0943-7        (Springer)
  [05] Energy & Fuels (chemical looping FT)        https://doi.org/10.1021/acs.energyfuels.2c01184  (ACS)
  [08] Renewable Energy 224:120182                 https://doi.org/10.1016/j.renene.2024.120182     (Elsevier)
  [09] Fuel 2025 (HTL biomassa lenhosa, revisão)   https://www.sciencedirect.com/science/article/abs/pii/S0016236125007872  (Elsevier)
  [10] Chemical Engineering Journal 498:155559     https://doi.org/10.1016/j.cej.2024.155559        (Elsevier)
  [11] Chemical Engineering Journal 498:155114     https://doi.org/10.1016/j.cej.2024.155114        (Elsevier)
  [12] Renew. & Sustain. Energy Reviews 189:113976 https://doi.org/10.1016/j.rser.2023.113976       (Elsevier)
  [13] Sustainable Production & Consumption 2024   https://www.sciencedirect.com/science/article/pii/S2352550924001131  (Elsevier)
  [15] Sustainable Energy & Fuels 8(23):5504       https://doi.org/10.1039/D4SE01151A                (RSC)
EOF

echo
echo "Concluído. PDFs em ./$OUT/"
