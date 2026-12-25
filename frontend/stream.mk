# rsos-stream: games streamed from Steam on a PC (Remote Play). Included by the
# Makefile; not part of "all": it needs ihslib as a shared library (LGPLv3, so
# it stays a file of its own that can be replaced: IHSLIB = the folder with its
# include/ and lib/libihslib.so), FFmpeg and Opus.
#
#   make rsos-stream IHSLIB=...
STREAM      = $(BUILDDIR)/rsos-stream
STREAM_SRCS = src/stream/stream.c src/stream/steam.c src/stream/picture.c src/stream/sound.c src/stream/pads.c
STREAM_OBJS = $(STREAM_SRCS:src/%.c=$(BUILDDIR)/%.o)
STREAM_PKGS = libavcodec libavutil opus
STREAM_LIBS = -L$(IHSLIB)/lib -lihslib $(shell $(PKG_CONFIG) --libs $(STREAM_PKGS))

$(STREAM_OBJS): RSOS_CFLAGS += -isystem $(IHSLIB)/include $(shell $(PKG_CONFIG) --cflags $(STREAM_PKGS)) $(ALSA_CFLAGS)

$(STREAM): $(STREAM_OBJS) $(BUILDDIR)/audio/audio.o $(BUILDDIR)/host/hutil.o $(BUILDDIR)/board.o $(HOST_INPUT_EXTRA_OBJS) \
		$(HOST_DISPLAY_OBJS)
	$(CC) $(LDFLAGS) -o $@ $^ $(STREAM_LIBS) $(DRM_LIBS) $(HOST_LIBS)

rsos-stream: $(STREAM)

.PHONY: rsos-stream

-include $(STREAM_OBJS:.o=.d)
