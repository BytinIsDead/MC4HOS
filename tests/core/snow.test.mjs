/**
 * Copyright (C) 2026 MC4HOS Contributors
 * SPDX-License-Identifier: MPL-2.0-no-copyleft-exception
 *
 * This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this
 * file, You can obtain one at https://mozilla.org/MPL/2.0/.
 */
import test from 'node:test';
import assert from 'node:assert/strict';

import { isSnowDay } from '../.build/core/snow/SnowDay.ts';

test('isSnowDay matches December 25 only', () => {
  assert.equal(isSnowDay(new Date(2026, 11, 25)), true);
  assert.equal(isSnowDay(new Date(2026, 11, 25, 23, 59, 59)), true);
  assert.equal(isSnowDay(new Date(2026, 11, 24, 23, 59, 59)), false);
  assert.equal(isSnowDay(new Date(2026, 11, 26, 0, 0, 0)), false);
  assert.equal(isSnowDay(new Date(2026, 10, 25)), false);
  assert.equal(isSnowDay(new Date(2026, 0, 25)), false);
});
