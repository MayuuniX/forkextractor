cd ~/mayuunix/universal-forge
set -euo pipefail

HARVEST=$(find engine -type f -name 'harvest*.c' -print -quit)
[ -n "${HARVEST:-}" ] || { echo "ERROR: no harvest*.c under engine/"; exit 1; }
echo "harvest target: $HARVEST"
cp -n "$HARVEST" "$HARVEST.bak.$(date +%Y%m%d%H%M%S)"

cat > "$HARVEST" <<'EOF'
/* harvest.c — walk a tree, classify each regular file with magic bytes,
 * hash it, and emit one ForgeRecord JSON line per file.
 *
 * Assumed lib APIs (adjust here if record.h/hash.h disagree):
 *   int  forge_hash_file(const char *path, char out_hex[65]);
 *   int  forge_record_init(ForgeRecord *, const char *path, uint64_t size,
 *                          const char *hash_hex,
 *                          const ForgeClassification *cls);
 *   void forge_record_print_json(FILE *, const ForgeRecord *);
 *   void forge_record_free(ForgeRecord *);
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <errno.h>
#include <stdint.h>
#include <unistd.h>
#include <dirent.h>
#include <sys/stat.h>
#include <sys/types.h>

#include "../lib/hash.h"
#include "../lib/record.h"
#include "../lib/classify.h"

#ifndef PATH_MAX
#define PATH_MAX 4096
#endif

#define SNIFF_BYTES 4096

static int read_sniff(const char *path, unsigned char *buf,
                      size_t cap, size_t *out_len) {
    FILE *f = fopen(path, "rb");
    if (!f) return -1;
    size_t n = fread(buf, 1, cap, f);
    int err = ferror(f);
    fclose(f);
    if (err) return -1;
    *out_len = n;
    return 0;
}

static int process_file(const char *path) {
    struct stat st;
    if (stat(path, &st) != 0) return -1;
    if (!S_ISREG(st.st_mode)) return 0;

    unsigned char sniff[SNIFF_BYTES];
    size_t sniff_len = 0;
    (void)read_sniff(path, sniff, sizeof sniff, &sniff_len);

    ForgeClassification cls = forge_classify(path, sniff, sniff_len);

    char hash_hex[65];
    if (forge_hash_file(path, hash_hex) != 0) {
        fprintf(stderr, "hash failed: %s: %s\n", path, strerror(errno));
        return -1;
    }

    ForgeRecord rec;
    if (forge_record_init(&rec, path, (uint64_t)st.st_size,
                          hash_hex, &cls) != 0) {
        fprintf(stderr, "record init failed: %s\n", path);
        return -1;
    }

    forge_record_print_json(stdout, &rec);
    fputc('\n', stdout);

    forge_record_free(&rec);
    return 0;
}

static int walk(const char *dir) {
    DIR *d = opendir(dir);
    if (!d) { fprintf(stderr, "%s: %s\n", dir, strerror(errno)); return -1; }
    struct dirent *de;
    int rc = 0;
    while ((de = readdir(d)) != NULL) {
        if (strcmp(de->d_name, ".") == 0 || strcmp(de->d_name, "..") == 0)
            continue;
        char path[PATH_MAX];
        snprintf(path, sizeof path, "%s/%s", dir, de->d_name);
        struct stat st;
        if (lstat(path, &st) != 0) continue;
        if (S_ISDIR(st.st_mode)) {
            if (walk(path) != 0) rc = -1;
        } else if (S_ISREG(st.st_mode)) {
            if (process_file(path) != 0) rc = -1;
        }
    }
    closedir(d);
    return rc;
}

int action_main_harvest(int argc, char **argv) {
    const char *root = ".";
    for (int i = 1; i < argc; i++) {
        if (strcmp(argv[i], "--root") == 0 && i + 1 < argc) {
            root = argv[++i];
        } else if (argv[i][0] != '-') {
            root = argv[i];
        }
    }
    return walk(root);
}
EOF

wc -l "$HARVEST"
echo "chunk 9: harvest rewritten on ForgeRecord"