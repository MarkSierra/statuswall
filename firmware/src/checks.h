#pragma once
#include "config.h"
#include "status.h"

struct CheckResult {
  Health health = Health::Unknown;
  String detail;
};

namespace Checks {
// starts the background task that checks all modules regularly
void begin();
// runs a single check (blocking; used by the check task and the "test" button)
CheckResult run(const ModuleConfig &m, const AppConfig &cfg);
}  // namespace Checks
