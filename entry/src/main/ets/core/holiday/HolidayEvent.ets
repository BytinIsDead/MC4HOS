/**
 * Copyright (C) 2026 MC4HOS Contributors
 * SPDX-License-Identifier: MPL-2.0-no-copyleft-exception
 *
 * This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this
 * file, You can obtain one at https://mozilla.org/MPL/2.0/.
 *
 * Pure date helpers for the small holiday event. No HarmonyOS imports, so
 * this file is exercised by the Node tests.
 */

/** True only on December 25 (local device time). */
export function isChristmasDay(now: Date): boolean {
  return now.getMonth() === 11 && now.getDate() === 25;
}

/** Greeting shown in the launcher on December 25; empty on every other day. */
export function christmasBannerText(now: Date): string {
  return isChristmasDay(now) ? '🎄 Merry Christmas! MC4HOS wishes you happy holidays.' : '';
}

/** Wishes revealed by the December 25 gift button, in rotation. */
export function christmasWishes(): Array<string> {
  return [
    'A fresh world is the best gift. Happy holidays!',
    'May your builds be bright and your creepers stay far away.',
    'Warm cocoa, good friends and Minecraft. Merry Christmas!',
    'Santa hid a stack of diamonds in your inventory.',
    'Peace, quiet and a cave with no mobs. Enjoy the day!'
  ];
}

/** Next wish index for a press of the gift button (wraps around). */
export function nextWishIndex(current: number, wishCount: number): number {
  if (wishCount <= 0) {
    return -1;
  }
  return (current + 1) % wishCount;
}
