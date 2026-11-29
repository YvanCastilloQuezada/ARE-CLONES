#!/usr/bin/env bash
# ARE F1.6 — Read-only thematic path extractor
# No source mutation, no checkout, no pruning.
ROOTS=(
"/home/arki/ARKI/HISTORICAL_PUBLICACION/sicl-web-0-Historical"
"/home/arki/ARKI/0-Copia/MiLukita/sicl-core"
"/home/arki/ARKI/0-Copia/Arki/sicl-web"
"/home/arki/ARKI/respaldo-arki-20261108-181826/canonical/sicl-web"
"/home/arki/ARKI/respaldo-arki-20261108-181826/canonical/sicl-core"
"/home/arki/ARKI/_BASURA_2026-10-27/RESCATE_NODE_MODULES/MiLukita/sicl-core"
"/home/arki/ARKI/_BASURA_2026-10-27/RESCATE_NODE_MODULES/Arki/sicl-web"
"/home/arki/ARKI/canonical/sicl-web"
"/home/arki/ARKI/canonical/sicl-core"
)
OUT_BASE="$HOME/ARE-INGEST-REPORTS"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
OUT="$OUT_BASE/ARE-F1.6-THEMATIC-$STAMP"
mkdir -p "$OUT"
CSV="$OUT/thematic-candidates.csv"
SUMMARY="$OUT/summary.txt"
printf 'category,source_id,source_root,repo_type,path,matched_terms,git_status,blob_sha,source_health,review_status\n' > "$CSV"
: > "$SUMMARY"
printf 'ARE F1.6 — READ-ONLY THEMATIC PATH EXTRACTION\nUTC: %s\nOutput: %s\n\n' "$STAMP" "$OUT" >> "$SUMMARY"

classify() {
  local p="$1" cats="" terms=""
  add(){ if [[ -n "$cats" ]]; then cats+=";"; terms+=";"; fi; cats+="$1"; terms+="$2"; }
  [[ "$p" =~ (geometry|geometric|kernel|agk|topolog|shape|solid|mesh|manifold|opencascade|openvdb|occ) ]] && add "GEOMETRY_KERNEL" "geometry/kernel/topology/shape/mesh"
  [[ "$p" =~ (architect|design|building|typolog|facade|space|room|project) ]] && add "ARCHITECTURE_DESIGN" "architecture/design/building/typology"
  [[ "$p" =~ (copilot|assistant|\bai\b|\bllm\b|agent|prompt|generat|funnel|proposal|intent) ]] && add "AI_COPILOT_GENERATION" "copilot/ai/agent/generation"
  [[ "$p" =~ (bim|ifc|gltf|glb|digital.?twin|coordination|3d|4d|5d|6d|7d) ]] && add "BIM_DIGITAL_TWIN" "bim/ifc/twin/3d-7d"
  [[ "$p" =~ (urban|city|planning|district|region|macroregion|watershed|interbasin|country|landscape|public.?space) ]] && add "URBAN_MULTISCALE" "urban/city/region/landscape"
  [[ "$p" =~ (energy|simulation|climate|carbon|sustain|thermal|daylight|energy.?plus) ]] && add "ENERGY_SIMULATION" "energy/climate/simulation"
  [[ "$p" =~ (engine|motor|adapter|integration|plugin|external|occt|manifold|openvdb|solver) ]] && add "ENGINES_INTEGRATIONS" "engine/adapter/plugin/solver"
  [[ "$p" =~ (webar|geospatial|location|leaflet|map|renderer|visualiz|scene|viewer|\bar\b) ]] && add "WEBAR_GEO_VISUALIZATION" "webar/geospatial/map/viewer"
  [[ "$p" =~ (standard|norm|regulat|sisne|evidence|audit|test|validat|freeze) ]] && add "STANDARDS_EVIDENCE" "standards/audit/test/evidence"
  [[ "$p" =~ (are|clone|recover|rescue|backup|git|branch|ref|manifest|ingest|inventor) ]] && add "ARE_RECOVERY_GIT" "are/clone/recovery/git/inventory"
  printf '%s|%s' "$cats" "$terms"
}
csvq(){ local x="$1"; x="${x//\"/\"\"}"; printf '"%s"' "$x"; }

for i in "${!ROOTS[@]}"; do
  root="${ROOTS[$i]}"; id=$(printf 'SRC-%02d' "$((i+1))")
  if [[ ! -d "$root" ]]; then printf '%s — MISSING: %s\n' "$id" "$root" >> "$SUMMARY"; continue; fi
  repo_type="unknown"; [[ "$root" =~ sicl-core ]] && repo_type="core"; [[ "$root" =~ sicl-web ]] && repo_type="web"
  health="directory_only"; [[ -d "$root/.git" || -f "$root/.git" ]] && health="git_present"
  count=0
  if git -C "$root" rev-parse --show-toplevel >/dev/null 2>&1; then
    while IFS= read -r -d '' rel; do
      count=$((count+1)); path="$root/$rel"; info="$(classify "$rel")"; cats="${info%%|*}"; matched="${info#*|}"
      [[ -z "$cats" ]] && continue
      sha="$(git -C "$root" rev-parse "HEAD:$rel" 2>/dev/null || true)"
      status="tracked"
      if [[ ! -e "$path" ]]; then status="deleted"; fi
      IFS=';' read -ra category_list <<< "$cats"
      for category in "${category_list[@]}"; do
        csvq "$category"; printf ','; csvq "$id"; printf ','; csvq "$root"; printf ','; csvq "$repo_type"; printf ','; csvq "$rel"; printf ','; csvq "$matched"; printf ','; csvq "$status"; printf ','; csvq "$sha"; printf ','; csvq "$health"; printf ','; csvq "candidate"; printf '\n' >> "$CSV"
      done
    done < <(git -C "$root" ls-files -z)
  else
    while IFS= read -r -d '' path; do
      rel="${path#"$root"/}"; count=$((count+1)); info="$(classify "$rel")"; cats="${info%%|*}"; matched="${info#*|}"
      [[ -z "$cats" ]] && continue
      IFS=';' read -ra category_list <<< "$cats"
      for category in "${category_list[@]}"; do
        csvq "$category"; printf ','; csvq "$id"; printf ','; csvq "$root"; printf ','; csvq "$repo_type"; printf ','; csvq "$rel"; printf ','; csvq "$matched"; printf ','; csvq "filesystem"; printf ','; csvq ""; printf ','; csvq "$health"; printf ','; csvq "candidate"; printf '\n' >> "$CSV"
      done
    done < <(find "$root" -type f -not -path '*/node_modules/*' -not -path '*/.git/*' -print0 2>/dev/null)
  fi
  printf '%s — %s — files enumerated: %s — health: %s\n' "$id" "$root" "$count" "$health" >> "$SUMMARY"
done
printf '\nCSV candidate rows: %s\n' "$(( $(wc -l < "$CSV") - 1 )) >> "$SUMMARY"
printf '\nNo files were modified in source roots. This is a filename/path classifier only; semantic review is still required.\n' >> "$SUMMARY"
echo "ARE F1.6 complete. Reports: $OUT"
cat "$SUMMARY"
