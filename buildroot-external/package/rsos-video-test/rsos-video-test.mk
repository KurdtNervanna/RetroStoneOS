################################################################################
#
# rsos-video-test
#
################################################################################

# No download: the script is here, the clips are generated (docs/video-test.md)
RSOS_VIDEO_TEST_VERSION = 1
RSOS_VIDEO_TEST_SOURCE =
RSOS_VIDEO_TEST_LICENSE = GPL-3.0+
RSOS_VIDEO_TEST_ADD_TOOLCHAIN_DEPENDENCY = NO
RSOS_VIDEO_TEST_CLIPS = $(call qstrip,$(BR2_PACKAGE_RSOS_VIDEO_TEST_CLIPS))
RSOS_VIDEO_TEST_DST = $(TARGET_DIR)/usr/share/rsos/homebrew/native

define RSOS_VIDEO_TEST_INSTALL_TARGET_CMDS
	mkdir -p $(RSOS_VIDEO_TEST_DST)/video-test
	$(INSTALL) -m 0644 "$(RSOS_VIDEO_TEST_PKGDIR)/Video Test.sh" $(RSOS_VIDEO_TEST_DST)/
	$(INSTALL) -m 0644 $(RSOS_VIDEO_TEST_CLIPS)/*.mkv $(RSOS_VIDEO_TEST_DST)/video-test/
endef

$(eval $(generic-package))
