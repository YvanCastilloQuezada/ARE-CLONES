#!/usr/bin/env bash
# ARE F1.6 — Read-only thematic path extractor
# Does not modify source trees, branches, files, or Git metadata.
python3 - <<'PY'
import csv, os, re, subprocess, datetime
from pathlib import Path

roots = [
("/home/arki/ARKI/HISTORICAL_PUBLICACION/sicl-web-0-Historical","SRC-01"),
("/home/arki/ARKI/0-Copia/MiLukita/sicl-core","SRC-02"),
("/home/arki/ARKI/0-Copia/Arki/sicl-web","SRC-03"),
("/home/arki/ARKI/respaldo-arki-20261108-181826/canonical/sicl-web","SRC-04"),
("/home/arki/ARKI/respaldo-arki-20261108-181826/canonical/sicl-core","SRC-05"),
("/home/arki/ARKI/_BASURA_2026-10-27/RESCATE_NODE_MODULES/MiLukita/sicl-core","SRC-06"),
("/home/arki/ARKI/_BASURA_2026-10-27/RESCATE_NODE_MODULES/Arki/sicl-web","SRC-07"),
("/home/arki/ARKI/canonical/sicl-web","SRC-08"),
("/home/arki/ARKI/canonical/sicl-core","SRC-09"),
]
rules = [
("GEOMETRY_KERNEL",r"geometry|geometric|kernel|agk|topolog|shape|solid|mesh|manifold|opencascade|openvdb|\bocc\b","geometry/kernel/topology/shape/mesh"),
("ARCHITECTURE_DESIGN",r"architect|design|building|typolog|facade|space|room|project","architecture/design/building/typology"),
("AI_COPILOT_GENERATION",r"copilot|assistant|\bai\b|\bllm\b|agent|prompt|generat|funnel|proposal|intent","copilot/ai/agent/generation"),
("BIM_DIGITAL_TWIN",r"bim|ifc|gltf|glb|digital.?twin|coordination|\b3d\b|\b4d\b|\b5d\b|\b6d\b|\b7d\b","bim/ifc/twin/3d-7d"),
("URBAN_MULTISCALE",r"urban|city|planning|district|region|macroregion|watershed|interbasin|country|landscape|public.?space","urban/city/region/landscape"),
("ENERGY_SIMULATION",r"energy|simulation|climate|carbon|sustain|thermal|daylight|energy.?plus","energy/climate/simulation"),
("ENGINES_INTEGRATIONS",r"engine|motor|adapter|integration|plugin|external|occt|manifold|openvdb|solver","engine/adapter/plugin/solver"),
("WEBAR_GEO_VISUALIZATION",r"webar|geospatial|location|leaflet|map|renderer|visualiz|scene|viewer|\bar\b","webar/geospatial/map/viewer"),
("STANDARDS_EVIDENCE",r"standard|norm|regulat|sisne|evidence|audit|test|validat|freeze","standards/audit/test/evidence"),
("ARE_RECOVERY_GIT",r"(?:^|[/_.-])are(?:$|[/_.-])|clone|recover|rescue|backup|git|branch|ref|manifest|ingest|inventor","are/clone/recovery/git/inventory"),
]
outbase=Path.home()/"ARE-INGEST-REPORTS"
stamp=datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%dT%H%M%SZ")
out=outbase/f"ARE-F1.6-THEMATIC-{stamp}"
out.mkdir(parents=True,exist_ok=True)
csvpath=out/"thematic-candidates.csv"
summary=out/"summary.txt"
counts=[]
rows=0
with csvpath.open("w",newline="",encoding="utf-8") as f:
    w=csv.writer(f)
    w.writerow(["category","source_id","source_root","repo_type","path","matched_terms","git_status","blob_sha","source_health","review_status"])
    for root,source_id in roots:
        p=Path(root)
        if not p.is_dir():
            counts.append(f"{source_id} — MISSING — {root}")
            continue
        repo_type="core" if "sicl-core" in root else ("web" if "sicl-web" in root else "unknown")
        git_ok=subprocess.run(["git","-C",root,"rev-parse","--show-toplevel"],capture_output=True,text=True).returncode==0
        health="git_present" if git_ok else "directory_only"
        if git_ok:
            proc=subprocess.run(["git","-C",root,"ls-files","-z"],capture_output=True)
            paths=[x.decode("utf-8","replace") for x in proc.stdout.split(b"\0") if x]
        else:
            paths=[str(x.relative_to(p)) for x in p.rglob("*") if x.is_file() and ".git" not in x.parts and "node_modules" not in x.parts]
        # Include untracked files separately so local work is not omitted.
        untracked=[]
        if git_ok:
            up=subprocess.run(["git","-C",root,"ls-files","--others","--exclude-standard","-z"],capture_output=True)
            untracked=[x.decode("utf-8","replace") for x in up.stdout.split(b"\0") if x]
        candidates=[(rel,"tracked" if git_ok else "filesystem") for rel in paths]
        candidates.extend((rel,"untracked") for rel in untracked)
        for rel,initial_status in candidates:
            matched=[(cat,term) for cat,pattern,term in rules if re.search(pattern,rel,re.I)]
            if not matched: continue
            status=initial_status
            sha=""
            if git_ok and status=="tracked":
                if not (p/rel).exists(): status="deleted"
                try:
                    sha=subprocess.run(["git","-C",root,"rev-parse","--verify",f"HEAD:{rel}"],capture_output=True,text=True,timeout=3).stdout.strip()
                except Exception: sha=""
            for cat,term in matched:
                w.writerow([cat,source_id,root,repo_type,rel,term,status,sha,health,"candidate"])
                rows+=1
        counts.append(f"{source_id} — {root} — enumerated paths: {len(paths)} — health: {health}")
summary.write_text("ARE F1.6 — READ-ONLY THEMATIC PATH EXTRACTION\nUTC: "+stamp+"\nOutput: "+str(out)+"\n\n"+"\n".join(counts)+f"\n\nCSV candidate rows: {rows}\n\nNo source files or Git metadata were modified. Filename/path classification only; semantic review remains required.\n",encoding="utf-8")
print(summary.read_text())
print(f"CSV: {csvpath}")
PY
