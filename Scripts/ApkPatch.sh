#!/bin/sh
set -e

WRT_DIR="$GITHUB_WORKSPACE/wrt"
PATCH_DIR="$WRT_DIR/package/system/apk/patches"
PATCH_FILE="$PATCH_DIR/9527-allow-untrusted-by-default.patch"

APK_VERSION=$(sed -n 's/^PKG_VERSION[ :]*=[ ]*//p' "$WRT_DIR/package/system/apk/Makefile")
[ -n "$APK_VERSION" ] || { echo "Unable to read apk version"; exit 1; }
echo "apk version: $APK_VERSION"

mkdir -p "$PATCH_DIR"

if [ "$(printf '%s\n' 3.0.10 "$APK_VERSION" | sort -V | head -n 1)" = "3.0.10" ]; then
cat > "$PATCH_FILE" <<'PATCH'
--- a/libapk/context.c
+++ b/libapk/context.c
@@ -80,7 +80,7 @@ int apk_ctx_prepare(struct apk_ctx *ac)
 		ac->open_flags |= APK_OPENF_READ;
 	}
 	apk_query_prepare(ac);
-	if (ac->flags & APK_ALLOW_UNTRUSTED) ac->trust.allow_untrusted = 1;
+	ac->trust.allow_untrusted = 1;
 	if (!ac->cache_dir) ac->cache_dir = "etc/apk/cache";
 	else ac->cache_dir_set = 1;
 	if (!ac->root) ac->root = "/";
PATCH
else
cat > "$PATCH_FILE" <<'PATCH'
--- a/src/context.c
+++ b/src/context.c
@@ -66,7 +66,7 @@ int apk_ctx_prepare(struct apk_ctx *ac)
 		ac->open_flags &= ~(APK_OPENF_CREATE | APK_OPENF_WRITE);
 		ac->open_flags |= APK_OPENF_READ;
 	}
-	if (ac->flags & APK_ALLOW_UNTRUSTED) ac->trust.allow_untrusted = 1;
+	ac->trust.allow_untrusted = 1;
 	if (!ac->cache_dir) ac->cache_dir = "etc/apk/cache";
 	else ac->cache_dir_set = 1;
 	if (!ac->root) ac->root = "/";
PATCH
fi

echo "APK patch generated: $(basename "$PATCH_FILE")"
