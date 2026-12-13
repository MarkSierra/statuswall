#pragma once
// SW_VERSION is set at build time (environment variable SW_VERSION, see platformio.ini)
#ifndef SW_VERSION
#define SW_VERSION ""
#endif
#define SW_VERSION_STRING (sizeof(SW_VERSION) > 1 ? SW_VERSION : "dev")
