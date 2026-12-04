#!/usr/bin/env bash
# Get an updated config.sub and config.guess
cp $BUILD_PREFIX/share/gnuconfig/config.* ./build-aux

./configure --disable-dependency-tracking --disable-silent-rules --prefix=${PREFIX}

# DIAGNOSTIC (temporary): why does configure report "working iconv... no"?
echo "=== DIAG: config.log iconv section ==="
grep -n -A60 'checking for working iconv' config.log | head -120 || true
echo "=== DIAG: config.h iconv defines ==="
grep -nE 'HAVE_ICONV|ICONV_CONST' config.h || true
if [[ "${target_platform}" == linux-* ]]; then
  echo "=== DIAG: runtime glibc gconv modules ==="
  ldd --version | head -1 || true
  ls -d /usr/lib64/gconv /usr/lib/gconv /usr/lib/*/gconv 2>/dev/null || true
  ls /usr/lib64/gconv/ 2>/dev/null | grep -iE 'EUC-JP|ISO8859-1\.so|gconv-modules' || true
  iconv -l 2>/dev/null | grep -ciE 'EUC-?JP' || true
fi

make

# DIAGNOSTIC (temporary): run the test suite on every native build, macOS
# included, and dump the full log instead of discarding failures.
if [[ "${CONDA_BUILD_CROSS_COMPILATION}" != "1" ]]; then
  make check || { echo "=== DIAG: tests/test-suite.log ==="; cat tests/test-suite.log; }
fi
make install

# delete static library
rm $PREFIX/lib/libunistring.a
