// Фикс эмуляции access()/chown() в proot для сборки initramfs.
// access(): запрещаем только если файл НЕ существует (реальный stat),
// иначе эмуляция proot ложно отвечает EACCES на существующие файлы.
// chown(): всегда успех (виртуальный root, файлы реально принадлежат z).
#define _GNU_SOURCE
#include <unistd.h>
#include <errno.h>
#include <fcntl.h>
#include <sys/stat.h>

static int path_exists(int dirfd, const char *path, int flags) {
    struct stat st;
    if (!path) return 0;
    if (dirfd == AT_FDCWD || dirfd < 0) {
        if (flags & AT_SYMLINK_NOFOLLOW) return lstat(path, &st) == 0;
        return stat(path, &st) == 0;
    }
    return fstatat(dirfd, path, &st, flags) == 0;
}

int access(const char *path, int mode) {
    if (!path_exists(AT_FDCWD, path, 0)) { errno = ENOENT; return -1; }
    return 0;
}
int faccessat(int dirfd, const char *path, int mode, int flags) {
    if (!path_exists(dirfd, path, flags)) { errno = ENOENT; return -1; }
    return 0;
}
int faccessat2(int dirfd, const char *path, int mode, int flags) {
    if (!path_exists(dirfd, path, flags)) { errno = ENOENT; return -1; }
    return 0;
}
int euidaccess(const char *path, int mode) {
    if (!path_exists(AT_FDCWD, path, 0)) { errno = ENOENT; return -1; }
    return 0;
}

int chown(const char *path, uid_t owner, gid_t group) {
    (void)path; (void)owner; (void)group; return 0;
}
int fchown(int fd, uid_t owner, gid_t group) {
    (void)fd; (void)owner; (void)group; return 0;
}
int lchown(const char *path, uid_t owner, gid_t group) {
    (void)path; (void)owner; (void)group; return 0;
}
int fchownat(int dirfd, const char *path, uid_t owner, gid_t group, int flags) {
    (void)dirfd; (void)path; (void)owner; (void)group; (void)flags; return 0;
}
