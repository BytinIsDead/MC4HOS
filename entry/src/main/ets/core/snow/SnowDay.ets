/**
 * Copyright (C) 2026 MC4HOS Contributors
 * SPDX-License-Identifier: MPL-2.0-no-copyleft-exception
 *
 * This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this
 * file, You can obtain one at https://mozilla.org/MPL/2.0/.
 *
 * Pure date helper for the snowfall event. No HarmonyOS imports, so this
 * file is exercised by the Node tests.
 */

/** True only on December 25 (local device time). */
export function isSnowDay(now: Date): boolean {
  return now.getMonth() === 11 && now.getDate() === 25;
}
