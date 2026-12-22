// Sets the built-in display to its largest sharp (HiDPI) resolution, the same as "More Space" in System Settings
#include <CoreGraphics/CoreGraphics.h>
#include <stdbool.h>
#include <stdio.h>

static bool better(CGDisplayModeRef a, CGDisplayModeRef b) {
  size_t aw = CGDisplayModeGetWidth(a), bw = CGDisplayModeGetWidth(b);
  if (aw != bw) return aw > bw;
  size_t ah = CGDisplayModeGetHeight(a), bh = CGDisplayModeGetHeight(b);
  if (ah != bh) return ah > bh;
  return CGDisplayModeGetRefreshRate(a) > CGDisplayModeGetRefreshRate(b);
}

int main(void) {
  CGDirectDisplayID displays[16];
  uint32_t count = 0;
  if (CGGetOnlineDisplayList(16, displays, &count) != kCGErrorSuccess) return 1;

  for (uint32_t i = 0; i < count; i++) {
    CGDirectDisplayID display = displays[i];
    if (!CGDisplayIsBuiltin(display)) continue;

    // Without this option macOS leaves out most HiDPI modes
    const void *keys[] = {kCGDisplayShowDuplicateLowResolutionModes};
    const void *values[] = {kCFBooleanTrue};
    CFDictionaryRef options = CFDictionaryCreate(NULL, keys, values, 1, &kCFTypeDictionaryKeyCallBacks,
                                                 &kCFTypeDictionaryValueCallBacks);
    CFArrayRef modes = CGDisplayCopyAllDisplayModes(display, options);
    CGDisplayModeRef current = CGDisplayCopyDisplayMode(display);
    if (!modes || !current) return 1;

    CGDisplayModeRef best = NULL;
    for (CFIndex j = 0; j < CFArrayGetCount(modes); j++) {
      CGDisplayModeRef mode = (CGDisplayModeRef)CFArrayGetValueAtIndex(modes, j);
      if (!CGDisplayModeIsUsableForDesktopGUI(mode)) continue;
      if (CGDisplayModeGetPixelWidth(mode) <= CGDisplayModeGetWidth(mode)) continue;
      if (!best || better(mode, best)) best = mode;
    }
    if (!best || !better(best, current)) continue;

    CGDisplayConfigRef config;
    if (CGBeginDisplayConfiguration(&config) != kCGErrorSuccess) return 1;
    CGConfigureDisplayWithDisplayMode(config, display, best, NULL);
    if (CGCompleteDisplayConfiguration(config, kCGConfigurePermanently) != kCGErrorSuccess) return 1;
    printf("built-in display: %zux%zu\n", CGDisplayModeGetWidth(best), CGDisplayModeGetHeight(best));
  }
  return 0;
}
