#!/usr/bin/env bash
# 制作并上传 OCR 模型包到本仓库 Release v1.0.0
# 用法：在网上速正常的机器上，装好 Ollama，然后 bash build-and-upload.sh
set -euo pipefail

MODEL="qwen3.5:0.8b"          # 官方带视觉塔的版本（含 projector）
NAME="tyfy-ocr:qwen35-0.8b"   # 模组里识图用的模型名
ASSET="tongyongfanyi-model-ocr-qwen35-0.8b.zip"
RELEASE_ID="479569353"

echo "== 1/5 拉取官方视觉模型 =="
ollama pull "$MODEL"

echo "== 2/5 复制成 tyfy-ocr 名字 =="
ollama cp "$MODEL" "$NAME"

echo "== 3/5 定位模型目录 =="
MDIR="${OLLAMA_MODELS:-$HOME/.ollama/models}"
MAN="$MDIR/manifests/registry.ollama.ai/library/tyfy-ocr/qwen35-0.8b"
test -f "$MAN" || { echo "找不到 manifest: $MAN"; exit 1; }

echo "== 4/5 打包 manifest + blobs（STORED，不压缩）=="
STAGE="$(mktemp -d)"
mkdir -p "$STAGE/models/manifests/registry.ollama.ai/library/tyfy-ocr"
cp "$MAN" "$STAGE/models/manifests/registry.ollama.ai/library/tyfy-ocr/qwen35-0.8b"
python3 - "$MAN" "$MDIR/blobs" "$STAGE/models/blobs" <<'PY'
import json,sys,shutil,os
man, blobs, out = sys.argv[1], sys.argv[2], sys.argv[3]
os.makedirs(out, exist_ok=True)
d=json.load(open(man))
refs=[d['config']]+d['layers']
for r in refs:
    h=r['digest'].split(':')[1]
    src=os.path.join(blobs,'sha256-'+h)
    shutil.copy2(src, os.path.join(out,'sha256-'+h))
    print('blob', h[:12], r.get('size',''))
PY
# 模组读的模型名/显示名
mkdir -p "$STAGE/tongyongfanyi"
cat > "$STAGE/tongyongfanyi/model.properties" <<EOF
name=$NAME
label=OCR / Vision Qwen3.5 0.8B
EOF
cat > "$STAGE/model-pack.json" <<EOF
{"schemaVersion":1,"engine":"ollama","id":"tongyongfanyi-model-ocr-qwen35-0.8b","name":"$NAME","label":"OCR / Vision Qwen3.5 0.8B","files":{"props":"tongyongfanyi/model.properties","models":"tongyongfanyi/models.zip"}}
EOF
# models.zip
(cd "$STAGE" && zip -0 -qr models.tmp.zip models && mv models.tmp.zip tongyongfanyi/models.zip)
(cd "$STAGE" && zip -0 -q "$ASSET" model-pack.json tongyongfanyi)
echo "产物: $PWD/$ASSET ($(du -h "$ASSET" | cut -f1))"

echo "== 5/5 上传到 Release（需要 gh 已登录，或用 GITHUB_TOKEN）=="
if command -v gh >/dev/null 2>&1; then
  gh release upload v1.0.0 "$ASSET" --repo bgzt/tongyongfanyi-ocr --clobber
else
  TOKEN="${GITHUB_TOKEN:?请设置 GITHUB_TOKEN 或安装 gh}"
  curl -sS --fail -X POST \
    -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/octet-stream" \
    --data-binary "@$ASSET" \
    "https://uploads.github.com/repos/bgzt/tongyongfanyi-ocr/releases/$RELEASE_ID/assets?name=$ASSET"
fi
echo "完成。模组开启视觉功能后会自动下载并解包。"
