#!/usr/bin/env bash
# Get an updated config.sub and config.guess
cp $BUILD_PREFIX/share/gnuconfig/config.* ./build-aux

./configure --disable-dependency-tracking --disable-silent-rules --prefix=${PREFIX}
make
if [[ "${CONDA_BUILD_CROSS_COMPILATION}" != "1" ]]; then
  xfail=""
  if [[ "${target_platform}" == linux-* ]]; then
    # without sys/single_threaded.h (2.17 sysroot), gnulib's gl_multithreaded()
    # misses threads on glibc >= 2.34 where pthread is in libc
    xfail="test-thread-optim2"
  fi
  make check XFAIL_TESTS="${xfail}" || { cat tests/test-suite.log; exit 1; }
fi

# DIAGNOSTIC (temporary): which relocation type references pthread_create?
if [[ "${target_platform}" == linux-* && "${CONDA_BUILD_CROSS_COMPILATION}" != "1" ]]; then
  re=${READELF:-readelf}
  for f in tests/test-thread-optim2 tests/.libs/test-thread-optim2 lib/.libs/libunistring.so; do
    [[ -f "$f" ]] || continue
    echo "=== DIAG: $f ==="
    file "$f" 2>/dev/null || true
    "$re" -rW "$f" | grep -E 'Relocation section|pthread_create|thrd_create' || true
  done
fi
make install

# delete static library
rm $PREFIX/lib/libunistring.a
