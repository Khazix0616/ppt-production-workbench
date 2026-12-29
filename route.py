"""PPT production selection using the public asset contract. MIT."""
from pathlib import Path
import argparse
import json
import re
from adapter import bind

def route(brief, engine=None):
    lower = brief.lower()
    primary = engine or ("build-deck" if re.search(r"\.deck\.md|brand spec|品牌规范驱动",lower)
                         else "ppt-master" if re.search("svg|复杂矢量|图像重建|母版填充",lower)
                         else "officecli-pptx")
    if re.search("物理布|布料形变|cloth dynamics|deformation",lower):
        raise ValueError("FABRIC_CAPABILITY_UNAVAILABLE")
    return {"primary_engine":primary,"builder_installation":"external",
            "native_validation":"Test-Background.ps1","asset_adapter":"adapter.py",
            "fabric_selector":"fabric_selection.py","target_playback":"requires actual viewer"}

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--brief",required=True)
    parser.add_argument("--engine",choices=["officecli-pptx","officecli","ppt-master","build-deck"])
    parser.add_argument("--asset")
    args = parser.parse_args()
    result = route(args.brief,args.engine)
    if args.asset:
        core = Path(__file__).resolve().parents[1] / "core"
        result["asset"] = bind(core,core / "assets",args.asset)
    print(json.dumps(result,ensure_ascii=False))
