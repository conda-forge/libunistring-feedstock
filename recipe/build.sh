#!/usr/bin/env bash
# Get an updated config.sub and config.guess
cp $BUILD_PREFIX/share/gnuconfig/config.* ./build-aux

if [[ "${target_platform}" == linux-* ]]; then
  export ac_cv_func_dl_iterate_phdr=no
fi

./configure --disable-dependency-tracking --disable-silent-rules --prefix=${PREFIX}
make
if [[ "${CONDA_BUILD_CROSS_COMPILATION}" != "1" ]]; then
  make check || { cat tests/test-suite.log; exit 1; }
fi
make install

# delete static library
rm $PREFIX/lib/libunistring.a
