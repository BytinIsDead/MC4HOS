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

import {
  isChristmasDay,
  christmasBannerText,
  christmasWishes,
  nextWishIndex
} from '../.build/core/holiday/HolidayEvent.ts';

test('isChristmasDay matches December 25 only', () => {
  assert.equal(isChristmasDay(new Date(2026, 11, 25)), true);
  assert.equal(isChristmasDay(new Date(2026, 11, 25, 23, 59, 59)), true);
  assert.equal(isChristmasDay(new Date(2026, 11, 24, 23, 59, 59)), false);
  assert.equal(isChristmasDay(new Date(2026, 11, 26, 0, 0, 0)), false);
  assert.equal(isChristmasDay(new Date(2026, 10, 25)), false);
  assert.equal(isChristmasDay(new Date(2026, 0, 25)), false);
});

test('christmasBannerText shows a greeting only on December 25', () => {
  const banner = christmasBannerText(new Date(2026, 11, 25, 12, 0, 0));
  assert.match(banner, /Merry Christmas/);
  assert.equal(christmasBannerText(new Date(2026, 11, 24, 12, 0, 0)), '');
  assert.equal(christmasBannerText(new Date(2026, 11, 26, 12, 0, 0)), '');
});

test('christmasWishes returns a non-empty list of distinct messages', () => {
  const wishes = christmasWishes();
  assert.ok(wishes.length >= 3);
  assert.equal(new Set(wishes).size, wishes.length);
  for (const wish of wishes) {
    assert.ok(wish.length > 0);
  }
});

test('nextWishIndex rotates through wishes and handles an empty list', () => {
  assert.equal(nextWishIndex(-1, 3), 0);
  assert.equal(nextWishIndex(0, 3), 1);
  assert.equal(nextWishIndex(2, 3), 0);
  assert.equal(nextWishIndex(0, 0), -1);
});
