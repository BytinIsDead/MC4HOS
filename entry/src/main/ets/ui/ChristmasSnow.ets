/**
 * Copyright (C) 2026 MC4HOS Contributors
 * SPDX-License-Identifier: MPL-2.0-no-copyleft-exception
 *
 * This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this
 * file, You can obtain one at https://mozilla.org/MPL/2.0/.
 */

/**
 * Light snow layer drawn over the Home tab only on December 25. It takes no
 * touch input, so scrolling and buttons underneath keep working.
 */

interface SnowFlake {
  id: number;
  x: string;
  y: number;
  speed: number;
  size: number;
  glyph: string;
}

const SNOW_GLYPHS: Array<string> = ['❄', '❄', '✻', '·'];
const FLAKE_COUNT: number = 18;
const TICK_MS: number = 80;

@Component
export struct ChristmasSnow {
  @State flakes: Array<SnowFlake> = [];
  private timer: number = -1;

  aboutToAppear(): void {
    const built: Array<SnowFlake> = [];
    for (let i = 0; i < FLAKE_COUNT; i++) {
      built.push({
        id: i,
        x: `${(i * 37 + 11) % 100}%`,
        y: (i * 53 + 7) % 100,
        speed: 0.35 + (i % 5) * 0.15,
        size: 12 + (i % 4) * 5,
        glyph: SNOW_GLYPHS[i % SNOW_GLYPHS.length]
      });
    }
    this.flakes = built;
    this.timer = setInterval(() => {
      this.tick();
    }, TICK_MS);
  }

  aboutToDisappear(): void {
    if (this.timer >= 0) {
      clearInterval(this.timer);
      this.timer = -1;
    }
  }

  private tick(): void {
    this.flakes = this.flakes.map((flake: SnowFlake) => {
      let nextY: number = flake.y + flake.speed;
      if (nextY > 100) {
        nextY = -5;
      }
      const moved: SnowFlake = {
        id: flake.id,
        x: flake.x,
        y: nextY,
        speed: flake.speed,
        size: flake.size,
        glyph: flake.glyph
      };
      return moved;
    });
  }

  build() {
    Stack() {
      ForEach(this.flakes, (flake: SnowFlake) => {
        Text(flake.glyph)
          .fontSize(flake.size)
          .fontColor('#FFFFFF')
          .opacity(0.7)
          .position({ x: flake.x, y: `${flake.y}%` })
      }, (flake: SnowFlake) => `${flake.id}`)
    }
    .width('100%')
    .height('100%')
    .hitTestBehavior(HitTestMode.None)
  }
}
