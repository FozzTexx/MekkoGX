# A project which has nothing to do with FujiNet: FUJINET_LIB is left
# undefined on purpose. Built for every platform by check.sh
PRODUCT = plain
PLATFORMS = $(basename $(notdir $(wildcard mekkogx/platforms/*.mk)))

ifneq ($(filter %-pas,$(PLATFORM)),)
SRC_DIRS = tests/no-fujinet/src-pas
else
SRC_DIRS = tests/no-fujinet/src
endif

include mekkogx/toplevel-rules.mk
