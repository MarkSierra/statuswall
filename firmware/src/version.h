#pragma once
// SW_VERSION wird beim Build gesetzt (Umgebungsvariable SW_VERSION, siehe platformio.ini)
#ifndef SW_VERSION
#define SW_VERSION ""
#endif
#define SW_VERSION_STRING (sizeof(SW_VERSION) > 1 ? SW_VERSION : "dev")
