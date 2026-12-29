"""Select approved S12 static cloth or a separate particle plane. MIT."""
from pathlib import Path
import argparse
import json
from adapter import bind

def select(core, variant, mode):
    if mode not in ("static_cloth", "particle_animation"):
        raise ValueError("FABRIC_CAPABILITY_UNAVAILABLE")
    tag = "s12-" + variant
    if mode == "particle_animation" and not tag.endswith("-particles"):
        tag += "-particles"
    catalog = json.loads((core / "catalog.json").read_text("utf8"))
    item = catalog["examples"].get(tag)
    if not item or (mode == "static_cloth" and tag.endswith("-particles")):
        raise ValueError("Unregistered variant for this mode")
    receipt = bind(core, core / "assets", tag)
    return {**receipt, "mode": mode, "capability": item["capability"],
            "members": item["files"], "asset_id": item["asset_id"]}

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--variant", default="black")
    parser.add_argument("--mode", default="static_cloth")
    args = parser.parse_args()
    print(json.dumps(select(Path(__file__).resolve().parents[1] / "core", args.variant, args.mode)))
