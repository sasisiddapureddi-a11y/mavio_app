# Makefile for Mavio App

# Variables
FLUTTER := flutter
BUILD_DIR := build
APK_OUTPUT := $(BUILD_DIR)/app/outputs/flutter-apk/app-release.apk

# Targets
.PHONY: all clean build-apk

all: build-apk

clean:
	$(FLUTTER) clean

build-apk:
	$(FLUTTER) build apk --release
	@echo "APK built successfully: $(APK_OUTPUT)"