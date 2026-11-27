/* Single compilation unit for the header-only audio decoders used by the spectrum analyser.
 * minimp3 (CC0, github.com/lieff/minimp3) and dr_flac (public domain / MIT-0, github.com/mackron/dr_libs).
 * Both are used from memory buffers only (QFile::map), so their stdio code is compiled out. */
#define MINIMP3_IMPLEMENTATION
#define MINIMP3_NO_SIMD
#define MINIMP3_NO_STDIO
#include "third_party/minimp3_ex.h"

#define DR_FLAC_IMPLEMENTATION
#define DR_FLAC_NO_STDIO
#define DR_FLAC_NO_OGG
#define DR_FLAC_NO_SIMD
#include "third_party/dr_flac.h"
