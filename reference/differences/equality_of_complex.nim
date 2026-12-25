## nim 2: prints true
## nimony: prints true
when defined(nimony): import std/syncio
import std/complex
echo @[complex(1.0, 2.0)] == @[complex(1.0, 2.0)]
